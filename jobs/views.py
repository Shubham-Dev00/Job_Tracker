from django.shortcuts import render
from django.db.models import Count
from django.utils import timezone

from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response

from .models import Job, Interview
from .serializers import JobSerializer, JobListSerializer, InterviewSerializer
from .scraper import scrape_remoteok, scrape_timesjobs

import requests


def normalize_url(url: str) -> str:
    if not url:
        return ""
    url = url.strip()
    if url.endswith("/"):
        url = url[:-1]
    return url


def is_job_link_alive(url: str) -> bool:
    if not url:
        return False
    try:
        response = requests.head(url, allow_redirects=True, timeout=2)
        return response.status_code < 400
    except requests.RequestException:
        return False


class JobViewSet(viewsets.ModelViewSet):
    queryset = Job.objects.all()
    search_fields = ["title", "company", "location", "tags", "notes"]
    ordering_fields = ["date_found", "date_applied", "status", "company"]
    ordering = ["-date_found"]

    def get_serializer_class(self):
        if self.action in ("list", "create"):
            return JobListSerializer
        return JobSerializer

    def get_queryset(self):
        qs = Job.objects.all()
        status_f = self.request.query_params.get("status")
        source_f = self.request.query_params.get("source")

        if status_f:
            qs = qs.filter(status=status_f)
        if source_f:
            qs = qs.filter(source=source_f)

        return qs

    @action(detail=False, methods=["post"], url_path="scrape")
    def scrape(self, request):
        keyword = request.data.get("keyword", "python")
        source = request.data.get("source", "remoteok")

        try:
            scraped = scrape_timesjobs(keyword=keyword) if source == "timesjobs" else scrape_remoteok(keyword=keyword)
        except Exception as exc:
            return Response({"error": str(exc)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

        created_count = 0
        skipped_count = 0
        updated_count = 0
        created_jobs = []

        for item in scraped:
            title = (item.get("title") or "").strip()
            company = (item.get("company") or "").strip()
            location = (item.get("location") or "Remote").strip()
            job_url = normalize_url(item.get("url", ""))
            salary = (item.get("salary") or "").strip()
            description = (item.get("description") or "").strip()
            tags = item.get("tags", "")

            if isinstance(tags, list):
                tags = ", ".join([str(t).strip() for t in tags if str(t).strip()])
            else:
                tags = str(tags).strip()

            if not title or not company:
                skipped_count += 1
                continue

            existing = None

            if job_url:
                existing = Job.objects.filter(url=job_url).first()

            if not existing:
                existing = Job.objects.filter(
                    title__iexact=title,
                    company__iexact=company,
                    source=source
                ).first()

            if existing:
                existing.location = location or existing.location
                existing.salary = salary or existing.salary
                existing.description = description or existing.description
                existing.tags = tags or existing.tags
                existing.url = job_url or existing.url
                existing.last_checked_at = timezone.now()
                existing.scraped_at = existing.scraped_at or timezone.now()
                existing.is_active = True
                existing.save()
                updated_count += 1
                continue

            job = Job.objects.create(
                title=title,
                company=company,
                location=location,
                url=job_url,
                salary=salary,
                description=description,
                tags=tags,
                source=source,
                status="saved",
                scraped_at=timezone.now(),
                last_checked_at=timezone.now(),
                is_active=True,
            )

            created_jobs.append(JobListSerializer(job).data)
            created_count += 1

        return Response(
            {
                "created": created_count,
                "updated": updated_count,
                "skipped": skipped_count,
                "jobs": created_jobs,
            },
            status=status.HTTP_201_CREATED,
        )

    @action(detail=False, methods=["get"], url_path="stats")
    def stats(self, request):
        qs = Job.objects.all()

        total = qs.count()

        by_status = {
            item["status"]: item["count"]
            for item in qs.values("status").annotate(count=Count("id"))
        }

        by_source = {
            item["source"]: item["count"]
            for item in qs.values("source").annotate(count=Count("id"))
        }

        week_ago = timezone.now() - timezone.timedelta(days=7)
        recent = qs.filter(date_found__gte=week_ago).count()

        active_links = qs.filter(is_active=True).count()
        inactive_links = qs.filter(is_active=False).count()

        return Response({
            "total": total,
            "by_status": by_status,
            "by_source": by_source,
            "added_this_week": recent,
            "active_links": active_links,
            "inactive_links": inactive_links,
            "status_choices": dict(Job.STATUS_CHOICES),
        })

    @action(detail=False, methods=["post"], url_path="validate-links")
    def validate_links(self, request):
        checked = 0
        active = 0
        inactive = 0

        jobs = Job.objects.exclude(url="")[:10]

        for job in jobs:
                job.last_checked_at = timezone.now()
                job.is_active = is_job_link_alive(job.url)
                job.save(update_fields=["last_checked_at", "is_active"])

                checked += 1
                if job.is_active:
                    active += 1
                else:
                    inactive += 1

        return Response({
            "checked": checked,
            "active": active,
            "inactive": inactive,
        }, 
status=status.HTTP_200_OK)


class InterviewViewSet(viewsets.ModelViewSet):
    queryset = Interview.objects.all()
    serializer_class = InterviewSerializer

    def get_queryset(self):
        qs = Interview.objects.all()
        job_id = self.request.query_params.get("job")
        if job_id:
            qs = qs.filter(job_id=job_id)
        return qs


def dashboard_view(request):
    jobs = Job.objects.all()
    by_status = {s: jobs.filter(status=s).count() for s, _ in Job.STATUS_CHOICES}

    return render(request, "dashboard.html", {
        "total": jobs.count(),
        "by_status": by_status,
        "recent_jobs": jobs[:10],
        "status_choices": Job.STATUS_CHOICES,
    })