# ============================================================
#  Job Tracker — Full Project Setup Script (Windows PowerShell)
#  Run this from inside your JOB_TRAC... folder in VS Code terminal
# ============================================================

Write-Host "Creating project structure..." -ForegroundColor Cyan

# ── Folders ──────────────────────────────────────────────────
New-Item -ItemType Directory -Force -Path "job_tracker" | Out-Null
New-Item -ItemType Directory -Force -Path "jobs" | Out-Null
New-Item -ItemType Directory -Force -Path "templates" | Out-Null
New-Item -ItemType Directory -Force -Path "static" | Out-Null

# ── requirements.txt ─────────────────────────────────────────
@"
Django==4.2.9
djangorestframework==3.14.0
django-cors-headers==4.3.1
selenium==4.18.1
webdriver-manager==4.0.1
requests==2.31.0
beautifulsoup4==4.12.3
python-decouple==3.8
Pillow==10.2.0
"@ | Set-Content -Path "requirements.txt" -Encoding UTF8
Write-Host "  [OK] requirements.txt" -ForegroundColor Green

# ── .env.example ─────────────────────────────────────────────
@"
SECRET_KEY=your-secret-key-here
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1
"@ | Set-Content -Path ".env.example" -Encoding UTF8

# Copy .env.example to .env
Copy-Item ".env.example" ".env" -Force
Write-Host "  [OK] .env" -ForegroundColor Green

# ── manage.py ────────────────────────────────────────────────
@"
#!/usr/bin/env python
import os
import sys

def main():
    os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'job_tracker.settings')
    try:
        from django.core.management import execute_from_command_line
    except ImportError as exc:
        raise ImportError('Could not import Django.') from exc
    execute_from_command_line(sys.argv)

if __name__ == '__main__':
    main()
"@ | Set-Content -Path "manage.py" -Encoding UTF8
Write-Host "  [OK] manage.py" -ForegroundColor Green

# ── job_tracker/__init__.py ───────────────────────────────────
"" | Set-Content -Path "job_tracker\__init__.py" -Encoding UTF8

# ── job_tracker/settings.py ──────────────────────────────────
@"
import os
from pathlib import Path
from decouple import config

BASE_DIR = Path(__file__).resolve().parent.parent

SECRET_KEY = config('SECRET_KEY', default='django-insecure-change-this-in-production-xyz123')
DEBUG = config('DEBUG', default=True, cast=bool)
ALLOWED_HOSTS = config('ALLOWED_HOSTS', default='localhost,127.0.0.1').split(',')

INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'rest_framework',
    'corsheaders',
    'jobs',
]

MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'corsheaders.middleware.CorsMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
]

ROOT_URLCONF = 'job_tracker.urls'

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [BASE_DIR / 'templates'],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
            ],
        },
    },
]

WSGI_APPLICATION = 'job_tracker.wsgi.application'

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

AUTH_PASSWORD_VALIDATORS = [
    {'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator'},
    {'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator'},
    {'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator'},
    {'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator'},
]

LANGUAGE_CODE = 'en-us'
TIME_ZONE = 'Asia/Kolkata'
USE_I18N = True
USE_TZ = True

STATIC_URL = '/static/'
STATICFILES_DIRS = [BASE_DIR / 'static']
STATIC_ROOT = BASE_DIR / 'staticfiles'

DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'

REST_FRAMEWORK = {
    'DEFAULT_RENDERER_CLASSES': [
        'rest_framework.renderers.JSONRenderer',
        'rest_framework.renderers.BrowsableAPIRenderer',
    ],
    'DEFAULT_FILTER_BACKENDS': [
        'rest_framework.filters.SearchFilter',
        'rest_framework.filters.OrderingFilter',
    ],
    'DEFAULT_PAGINATION_CLASS': 'rest_framework.pagination.PageNumberPagination',
    'PAGE_SIZE': 20,
}

CORS_ALLOW_ALL_ORIGINS = DEBUG
"@ | Set-Content -Path "job_tracker\settings.py" -Encoding UTF8
Write-Host "  [OK] job_tracker/settings.py" -ForegroundColor Green

# ── job_tracker/urls.py ──────────────────────────────────────
@"
from django.contrib import admin
from django.urls import path, include
from django.views.generic import RedirectView

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include('jobs.urls')),
    path('', RedirectView.as_view(url='/api/dashboard/', permanent=False)),
]
"@ | Set-Content -Path "job_tracker\urls.py" -Encoding UTF8
Write-Host "  [OK] job_tracker/urls.py" -ForegroundColor Green

# ── job_tracker/wsgi.py ──────────────────────────────────────
@"
import os
from django.core.wsgi import get_wsgi_application
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'job_tracker.settings')
application = get_wsgi_application()
"@ | Set-Content -Path "job_tracker\wsgi.py" -Encoding UTF8

# ── jobs/__init__.py ─────────────────────────────────────────
"" | Set-Content -Path "jobs\__init__.py" -Encoding UTF8

# ── jobs/apps.py ─────────────────────────────────────────────
@"
from django.apps import AppConfig

class JobsConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'jobs'
"@ | Set-Content -Path "jobs\apps.py" -Encoding UTF8

# ── jobs/models.py ───────────────────────────────────────────
@"
from django.db import models
from django.utils import timezone


class Job(models.Model):
    STATUS_CHOICES = [
        ('saved', 'Saved'),
        ('applied', 'Applied'),
        ('interview', 'Interview Scheduled'),
        ('offer', 'Offer Received'),
        ('rejected', 'Rejected'),
        ('withdrawn', 'Withdrawn'),
    ]
    SOURCE_CHOICES = [
        ('manual', 'Manual'),
        ('remoteok', 'RemoteOK'),
        ('timesjobs', 'TimesJobs'),
        ('referral', 'Referral'),
        ('other', 'Other'),
    ]

    title       = models.CharField(max_length=255)
    company     = models.CharField(max_length=255)
    location    = models.CharField(max_length=255, blank=True, default='Remote')
    url         = models.URLField(blank=True, default='')
    salary      = models.CharField(max_length=150, blank=True, default='')
    description = models.TextField(blank=True, default='')
    tags        = models.CharField(max_length=500, blank=True, default='')
    status      = models.CharField(max_length=20, choices=STATUS_CHOICES, default='saved')
    source      = models.CharField(max_length=20, choices=SOURCE_CHOICES, default='manual')
    date_found  = models.DateTimeField(default=timezone.now)
    date_applied = models.DateField(null=True, blank=True)
    notes       = models.TextField(blank=True, default='')

    class Meta:
        ordering = ['-date_found']

    def __str__(self):
        return f'{self.title} @ {self.company} [{self.get_status_display()}]'

    def get_tags_list(self):
        return [t.strip() for t in self.tags.split(',') if t.strip()]


class Interview(models.Model):
    TYPE_CHOICES = [
        ('phone', 'Phone Screen'),
        ('video', 'Video Call'),
        ('technical', 'Technical Round'),
        ('hr', 'HR Round'),
        ('onsite', 'Onsite'),
        ('assignment', 'Assignment'),
        ('other', 'Other'),
    ]
    OUTCOME_CHOICES = [
        ('pending', 'Pending'),
        ('passed', 'Passed'),
        ('failed', 'Failed'),
        ('ghosted', 'Ghosted'),
    ]

    job            = models.ForeignKey(Job, on_delete=models.CASCADE, related_name='interviews')
    round_number   = models.PositiveSmallIntegerField(default=1)
    interview_type = models.CharField(max_length=20, choices=TYPE_CHOICES, default='video')
    scheduled_at   = models.DateTimeField()
    interviewer    = models.CharField(max_length=255, blank=True, default='')
    notes          = models.TextField(blank=True, default='')
    outcome        = models.CharField(max_length=20, choices=OUTCOME_CHOICES, default='pending')

    class Meta:
        ordering = ['scheduled_at']

    def __str__(self):
        return f'Round {self.round_number} for {self.job}'
"@ | Set-Content -Path "jobs\models.py" -Encoding UTF8
Write-Host "  [OK] jobs/models.py" -ForegroundColor Green

# ── jobs/serializers.py ──────────────────────────────────────
@"
from rest_framework import serializers
from .models import Job, Interview


class InterviewSerializer(serializers.ModelSerializer):
    interview_type_display = serializers.CharField(source='get_interview_type_display', read_only=True)
    outcome_display = serializers.CharField(source='get_outcome_display', read_only=True)

    class Meta:
        model = Interview
        fields = ['id','job','round_number','interview_type','interview_type_display',
                  'scheduled_at','interviewer','notes','outcome','outcome_display']


class JobSerializer(serializers.ModelSerializer):
    interviews     = InterviewSerializer(many=True, read_only=True)
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    source_display = serializers.CharField(source='get_source_display', read_only=True)
    tags_list      = serializers.SerializerMethodField()

    class Meta:
        model = Job
        fields = ['id','title','company','location','url','salary','description','tags',
                  'tags_list','status','status_display','source','source_display',
                  'date_found','date_applied','notes','interviews']

    def get_tags_list(self, obj):
        return obj.get_tags_list()


class JobListSerializer(serializers.ModelSerializer):
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    tags_list      = serializers.SerializerMethodField()

    class Meta:
        model = Job
        fields = ['id','title','company','location','salary','status','status_display',
                  'source','date_found','tags_list']

    def get_tags_list(self, obj):
        return obj.get_tags_list()
"@ | Set-Content -Path "jobs\serializers.py" -Encoding UTF8
Write-Host "  [OK] jobs/serializers.py" -ForegroundColor Green

# ── jobs/scraper.py ──────────────────────────────────────────
@"
import time
import logging
import requests
import re

logger = logging.getLogger(__name__)

REMOTEOK_API = 'https://remoteok.com/api'

def scrape_remoteok(keyword='python', max_jobs=30):
    headers = {
        'User-Agent': 'Mozilla/5.0 (compatible; JobTracker/1.0)',
        'Accept': 'application/json',
    }
    try:
        response = requests.get(f'{REMOTEOK_API}?tag={keyword}', headers=headers, timeout=15)
        response.raise_for_status()
    except requests.RequestException as exc:
        logger.error('RemoteOK request failed: %s', exc)
        raise

    data = response.json()
    jobs_raw = [item for item in data if isinstance(item, dict) and 'position' in item]
    results = []
    for item in jobs_raw[:max_jobs]:
        tags = item.get('tags', [])
        tags_str = ', '.join(tags) if isinstance(tags, list) else str(tags)
        results.append({
            'title':       item.get('position', '').strip(),
            'company':     item.get('company', '').strip(),
            'location':    item.get('location', 'Remote').strip() or 'Remote',
            'url':         item.get('url', '').strip(),
            'salary':      _format_salary(item.get('salary_min'), item.get('salary_max')),
            'description': _strip_html(item.get('description', '')),
            'tags':        tags_str,
        })
    logger.info('RemoteOK: fetched %d jobs for "%s"', len(results), keyword)
    return results


def _format_salary(salary_min, salary_max):
    if salary_min and salary_max:
        return f'`$`{int(salary_min):,} - `$`{int(salary_max):,} / year'
    if salary_min:
        return f'From `$`{int(salary_min):,} / year'
    if salary_max:
        return f'Up to `$`{int(salary_max):,} / year'
    return ''


def _strip_html(text):
    clean = re.compile(r'<[^>]+>')
    return clean.sub('', text).strip()[:2000]


def scrape_timesjobs(keyword='python', location='', max_jobs=20):
    from selenium import webdriver
    from selenium.webdriver.common.by import By
    from selenium.webdriver.chrome.options import Options
    from selenium.webdriver.chrome.service import Service
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    from webdriver_manager.chrome import ChromeDriverManager

    options = Options()
    options.add_argument('--headless')
    options.add_argument('--no-sandbox')
    options.add_argument('--disable-dev-shm-usage')
    options.add_argument('--disable-gpu')
    options.add_argument('--window-size=1920,1080')
    options.add_argument('user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36')
    options.add_experimental_option('excludeSwitches', ['enable-automation'])
    options.add_experimental_option('useAutomationExtension', False)

    service = Service(ChromeDriverManager().install())
    driver  = webdriver.Chrome(service=service, options=options)
    results = []

    try:
        url = (
            'https://www.timesjobs.com/candidate/job-search.html'
            '?searchType=personalizedSearch&from=submit'
            f'&txtKeywords={keyword}&txtLocation={location}'
        )
        driver.get(url)
        WebDriverWait(driver, 15).until(
            EC.presence_of_element_located((By.CSS_SELECTOR, 'li.clearfix.job-bx'))
        )
        time.sleep(2)

        for card in driver.find_elements(By.CSS_SELECTOR, 'li.clearfix.job-bx')[:max_jobs]:
            try:
                results.append({
                    'title':       _safe_text(card, By.CSS_SELECTOR, 'h2 a'),
                    'company':     _safe_text(card, By.CLASS_NAME, 'joblist-comp-name').replace('\n', ' ').strip(),
                    'location':    _safe_text(card, By.CSS_SELECTOR, 'ul.top-jd-dtl li:nth-child(2)') or location or 'India',
                    'url':         card.find_element(By.CSS_SELECTOR, 'h2 a').get_attribute('href') or '',
                    'salary':      _safe_text(card, By.CSS_SELECTOR, 'ul.top-jd-dtl li:nth-child(1)'),
                    'description': _safe_text(card, By.CLASS_NAME, 'list-job-dtl'),
                    'tags':        _safe_text(card, By.CSS_SELECTOR, 'ul.tags li'),
                })
            except Exception:
                continue
    finally:
        driver.quit()

    return results


def _safe_text(parent, by, selector):
    try:
        return parent.find_element(by, selector).text.strip()
    except Exception:
        return ''
"@ | Set-Content -Path "jobs\scraper.py" -Encoding UTF8
Write-Host "  [OK] jobs/scraper.py" -ForegroundColor Green

# ── jobs/views.py ────────────────────────────────────────────
@"
from django.shortcuts import render
from django.db.models import Count
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Job, Interview
from .serializers import JobSerializer, JobListSerializer, InterviewSerializer
from .scraper import scrape_remoteok, scrape_timesjobs


class JobViewSet(viewsets.ModelViewSet):
    queryset        = Job.objects.all()
    search_fields   = ['title', 'company', 'location', 'tags', 'notes']
    ordering_fields = ['date_found', 'date_applied', 'status', 'company']
    ordering        = ['-date_found']

    def get_serializer_class(self):
        if self.action in ('list', 'create'):
            return JobListSerializer
        return JobSerializer

    def get_queryset(self):
        qs = Job.objects.all()
        status_f = self.request.query_params.get('status')
        source_f = self.request.query_params.get('source')
        if status_f:
            qs = qs.filter(status=status_f)
        if source_f:
            qs = qs.filter(source=source_f)
        return qs

    @action(detail=False, methods=['post'], url_path='scrape')
    def scrape(self, request):
        keyword = request.data.get('keyword', 'python')
        source  = request.data.get('source', 'remoteok')
        try:
            scraped = scrape_timesjobs(keyword=keyword) if source == 'timesjobs' else scrape_remoteok(keyword=keyword)
        except Exception as exc:
            return Response({'error': str(exc)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

        created, skipped, jobs_out = 0, 0, []
        for item in scraped:
            if Job.objects.filter(title__iexact=item['title'], company__iexact=item['company']).exists():
                skipped += 1
                continue
            job = Job.objects.create(**{k: item.get(k, '') for k in ['title','company','location','url','salary','description','tags']}, source=source)
            jobs_out.append(JobListSerializer(job).data)
            created += 1
        return Response({'created': created, 'skipped': skipped, 'jobs': jobs_out}, status=status.HTTP_201_CREATED)

    @action(detail=False, methods=['get'], url_path='stats')
    def stats(self, request):
        from django.utils import timezone
        from datetime import timedelta
        qs       = Job.objects.all()
        by_status = {i['status']: i['count'] for i in qs.values('status').annotate(count=Count('id'))}
        by_source = {i['source']: i['count'] for i in qs.values('source').annotate(count=Count('id'))}
        recent    = qs.filter(date_found__gte=timezone.now() - timedelta(days=7)).count()
        return Response({'total': qs.count(), 'by_status': by_status, 'by_source': by_source, 'added_this_week': recent})


class InterviewViewSet(viewsets.ModelViewSet):
    queryset         = Interview.objects.all()
    serializer_class = InterviewSerializer

    def get_queryset(self):
        qs     = Interview.objects.all()
        job_id = self.request.query_params.get('job')
        if job_id:
            qs = qs.filter(job_id=job_id)
        return qs


def dashboard_view(request):
    jobs      = Job.objects.all()
    by_status = {s: jobs.filter(status=s).count() for s, _ in Job.STATUS_CHOICES}
    return render(request, 'dashboard.html', {
        'total': jobs.count(),
        'by_status': by_status,
        'recent_jobs': jobs[:10],
        'status_choices': Job.STATUS_CHOICES,
    })
"@ | Set-Content -Path "jobs\views.py" -Encoding UTF8
Write-Host "  [OK] jobs/views.py" -ForegroundColor Green

# ── jobs/urls.py ─────────────────────────────────────────────
@"
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r'jobs',       views.JobViewSet,       basename='job')
router.register(r'interviews', views.InterviewViewSet, basename='interview')

urlpatterns = [
    path('', include(router.urls)),
    path('dashboard/', views.dashboard_view, name='dashboard'),
]
"@ | Set-Content -Path "jobs\urls.py" -Encoding UTF8
Write-Host "  [OK] jobs/urls.py" -ForegroundColor Green

# ── jobs/admin.py ────────────────────────────────────────────
@"
from django.contrib import admin
from .models import Job, Interview

class InterviewInline(admin.TabularInline):
    model  = Interview
    extra  = 0
    fields = ('round_number', 'interview_type', 'scheduled_at', 'outcome')

@admin.register(Job)
class JobAdmin(admin.ModelAdmin):
    list_display  = ('title', 'company', 'location', 'status', 'source', 'date_found')
    list_filter   = ('status', 'source')
    search_fields = ('title', 'company', 'location', 'tags')
    inlines       = [InterviewInline]

@admin.register(Interview)
class InterviewAdmin(admin.ModelAdmin):
    list_display  = ('job', 'round_number', 'interview_type', 'scheduled_at', 'outcome')
    list_filter   = ('interview_type', 'outcome')
"@ | Set-Content -Path "jobs\admin.py" -Encoding UTF8
Write-Host "  [OK] jobs/admin.py" -ForegroundColor Green

# ── templates/dashboard.html ─────────────────────────────────
@"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Job Application Tracker</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet" />
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet" />
  <style>
    body { background: #f8f9ff; font-family: 'Segoe UI', sans-serif; }
    .navbar { background: #4f46e5 !important; }
    .stat-card { border: none; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,.08); }
    .status-badge { font-size:.75rem; padding:4px 10px; border-radius:20px; font-weight:600; }
    .badge-saved     { background:#e0e7ff; color:#3730a3; }
    .badge-applied   { background:#fef3c7; color:#92400e; }
    .badge-interview { background:#d1fae5; color:#065f46; }
    .badge-offer     { background:#dcfce7; color:#14532d; }
    .badge-rejected  { background:#fee2e2; color:#991b1b; }
    .badge-withdrawn { background:#f3f4f6; color:#374151; }
    .job-row:hover   { background:#f0f0ff; }
    .spinner-overlay { display:none; position:fixed; top:0;left:0;right:0;bottom:0; background:rgba(255,255,255,.7); z-index:9999; align-items:center; justify-content:center; }
    .spinner-overlay.active { display:flex; }
  </style>
</head>
<body>
<div class="spinner-overlay" id="spinnerOverlay">
  <div class="text-center">
    <div class="spinner-border text-primary" style="width:3rem;height:3rem;"></div>
    <p class="mt-3 fw-semibold text-primary" id="spinnerMsg">Working...</p>
  </div>
</div>
<nav class="navbar navbar-dark px-4">
  <span class="navbar-brand fw-bold"><i class="bi bi-briefcase-fill me-2"></i>Job Tracker</span>
  <div class="d-flex gap-2">
    <button class="btn btn-light btn-sm" onclick="openScrape()"><i class="bi bi-robot me-1"></i>Scrape Jobs</button>
    <button class="btn btn-success btn-sm" data-bs-toggle="modal" data-bs-target="#addModal"><i class="bi bi-plus-lg me-1"></i>Add Manual</button>
  </div>
</nav>
<div class="container-fluid px-4 py-4">
  <div class="row g-3 mb-4">
    <div class="col-6 col-md-3"><div class="card stat-card p-3"><div class="d-flex align-items-center gap-3"><div class="rounded-3 bg-primary bg-opacity-10 text-primary p-3"><i class="bi bi-collection-fill fs-5"></i></div><div><div class="fs-4 fw-bold" id="statTotal">0</div><div class="text-muted small">Total Jobs</div></div></div></div></div>
    <div class="col-6 col-md-3"><div class="card stat-card p-3"><div class="d-flex align-items-center gap-3"><div class="rounded-3 bg-warning bg-opacity-10 text-warning p-3"><i class="bi bi-send-fill fs-5"></i></div><div><div class="fs-4 fw-bold" id="statApplied">0</div><div class="text-muted small">Applied</div></div></div></div></div>
    <div class="col-6 col-md-3"><div class="card stat-card p-3"><div class="d-flex align-items-center gap-3"><div class="rounded-3 bg-success bg-opacity-10 text-success p-3"><i class="bi bi-chat-dots-fill fs-5"></i></div><div><div class="fs-4 fw-bold" id="statInterview">0</div><div class="text-muted small">Interviews</div></div></div></div></div>
    <div class="col-6 col-md-3"><div class="card stat-card p-3"><div class="d-flex align-items-center gap-3"><div class="rounded-3 bg-danger bg-opacity-10 text-danger p-3"><i class="bi bi-x-circle-fill fs-5"></i></div><div><div class="fs-4 fw-bold" id="statRejected">0</div><div class="text-muted small">Rejected</div></div></div></div></div>
  </div>
  <div class="card border-0 shadow-sm rounded-4 mb-3 p-3">
    <div class="row g-2 align-items-center">
      <div class="col-md-5"><input type="text" class="form-control" id="searchInput" placeholder="Search title, company, tag..." oninput="filterJobs()" /></div>
      <div class="col-md-3"><select class="form-select" id="statusFilter" onchange="filterJobs()"><option value="">All Statuses</option><option value="saved">Saved</option><option value="applied">Applied</option><option value="interview">Interview</option><option value="offer">Offer</option><option value="rejected">Rejected</option><option value="withdrawn">Withdrawn</option></select></div>
      <div class="col-md-2"><select class="form-select" id="sourceFilter" onchange="filterJobs()"><option value="">All Sources</option><option value="manual">Manual</option><option value="remoteok">RemoteOK</option><option value="timesjobs">TimesJobs</option></select></div>
      <div class="col-md-2 text-end"><button class="btn btn-outline-danger btn-sm" onclick="clearFilters()">Clear</button></div>
    </div>
  </div>
  <div class="card border-0 shadow-sm rounded-4">
    <div class="card-body p-0">
      <div class="table-responsive">
        <table class="table mb-0">
          <thead class="table-light"><tr><th class="ps-4">Title</th><th>Company</th><th>Location</th><th>Status</th><th>Source</th><th>Date</th><th>Actions</th></tr></thead>
          <tbody id="jobsBody"><tr><td colspan="7" class="text-center py-4 text-muted">Loading...</td></tr></tbody>
        </table>
      </div>
    </div>
    <div class="card-footer bg-transparent border-0 px-4 py-2 d-flex justify-content-between">
      <span class="text-muted small" id="tableInfo"></span>
      <div id="pagination" class="d-flex gap-1"></div>
    </div>
  </div>
</div>

<!-- Scrape Modal -->
<div class="modal fade" id="scrapeModal" tabindex="-1">
  <div class="modal-dialog"><div class="modal-content rounded-4 border-0 shadow">
    <div class="modal-header" style="background:#4f46e5;color:white;"><h5 class="modal-title"><i class="bi bi-robot me-2"></i>Scrape Jobs</h5><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
    <div class="modal-body p-4">
      <div class="mb-3"><label class="form-label fw-semibold">Keyword</label><input type="text" class="form-control" id="scrapeKeyword" value="python" /></div>
      <div class="mb-3"><label class="form-label fw-semibold">Source</label><select class="form-select" id="scrapeSource"><option value="remoteok">RemoteOK (Remote jobs - Fast)</option><option value="timesjobs">TimesJobs (Indian jobs - Slower)</option></select></div>
      <div id="scrapeResult" class="alert d-none"></div>
    </div>
    <div class="modal-footer"><button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button><button class="btn btn-primary" onclick="runScraper()"><i class="bi bi-play-fill me-1"></i>Run Scraper</button></div>
  </div></div>
</div>

<!-- Add Modal -->
<div class="modal fade" id="addModal" tabindex="-1">
  <div class="modal-dialog modal-lg"><div class="modal-content rounded-4 border-0 shadow">
    <div class="modal-header" style="background:#059669;color:white;"><h5 class="modal-title"><i class="bi bi-plus-circle me-2"></i>Add Job Manually</h5><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
    <div class="modal-body p-4">
      <div class="row g-3">
        <div class="col-md-6"><label class="form-label fw-semibold">Job Title *</label><input type="text" class="form-control" id="addTitle" /></div>
        <div class="col-md-6"><label class="form-label fw-semibold">Company *</label><input type="text" class="form-control" id="addCompany" /></div>
        <div class="col-md-6"><label class="form-label fw-semibold">Location</label><input type="text" class="form-control" id="addLocation" placeholder="Bangalore / Remote" /></div>
        <div class="col-md-6"><label class="form-label fw-semibold">Salary</label><input type="text" class="form-control" id="addSalary" placeholder="8-12 LPA" /></div>
        <div class="col-md-8"><label class="form-label fw-semibold">Job URL</label><input type="url" class="form-control" id="addUrl" /></div>
        <div class="col-md-4"><label class="form-label fw-semibold">Status</label><select class="form-select" id="addStatus"><option value="saved">Saved</option><option value="applied">Applied</option><option value="interview">Interview</option><option value="offer">Offer</option></select></div>
        <div class="col-12"><label class="form-label fw-semibold">Tags (comma-separated)</label><input type="text" class="form-control" id="addTags" placeholder="python, django, remote" /></div>
        <div class="col-12"><label class="form-label fw-semibold">Notes</label><textarea class="form-control" id="addNotes" rows="2"></textarea></div>
      </div>
      <div id="addResult" class="alert mt-3 d-none"></div>
    </div>
    <div class="modal-footer"><button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button><button class="btn btn-success" onclick="addJob()">Save Job</button></div>
  </div></div>
</div>

<!-- Update Status Modal -->
<div class="modal fade" id="updateModal" tabindex="-1">
  <div class="modal-dialog modal-sm"><div class="modal-content rounded-4 border-0 shadow">
    <div class="modal-header"><h6 class="modal-title">Update Status</h6><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
    <div class="modal-body"><input type="hidden" id="updateJobId" /><label class="form-label fw-semibold">New Status</label><select class="form-select" id="updateStatus"><option value="saved">Saved</option><option value="applied">Applied</option><option value="interview">Interview Scheduled</option><option value="offer">Offer Received</option><option value="rejected">Rejected</option><option value="withdrawn">Withdrawn</option></select></div>
    <div class="modal-footer"><button class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button><button class="btn btn-primary btn-sm" onclick="saveStatus()">Save</button></div>
  </div></div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
const API = '/api/jobs/';
let allJobs = [], currentPage = 1;
const PAGE_SIZE = 15;

async function loadJobs() {
  const res = await fetch(API + '?page_size=200');
  const data = await res.json();
  allJobs = data.results || data;
  renderTable(allJobs);
  loadStats();
}

async function loadStats() {
  const res = await fetch('/api/jobs/stats/');
  const data = await res.json();
  document.getElementById('statTotal').textContent     = data.total;
  document.getElementById('statApplied').textContent   = data.by_status?.applied   || 0;
  document.getElementById('statInterview').textContent = data.by_status?.interview  || 0;
  document.getElementById('statRejected').textContent  = data.by_status?.rejected   || 0;
}

function renderTable(jobs) {
  const start = (currentPage - 1) * PAGE_SIZE;
  const slice = jobs.slice(start, start + PAGE_SIZE);
  const tbody = document.getElementById('jobsBody');
  if (!slice.length) { tbody.innerHTML = '<tr><td colspan="7" class="text-center py-4 text-muted">No jobs found.</td></tr>'; return; }
  tbody.innerHTML = slice.map(j => `
    <tr class="job-row">
      <td class="ps-4 fw-semibold">${j.url ? '<a href="'+j.url+'" target="_blank" class="text-decoration-none">'+j.title+'</a>' : j.title}</td>
      <td>${j.company}</td>
      <td class="text-muted">${j.location || '-'}</td>
      <td><span class="status-badge badge-${j.status}">${j.status_display}</span></td>
      <td class="text-muted text-capitalize">${j.source}</td>
      <td class="text-muted">${new Date(j.date_found).toLocaleDateString('en-IN',`{day:'2-digit',month:'short',year:'numeric'}`)}</td>
      <td>
        <button class="btn btn-sm btn-outline-primary py-0 me-1" onclick="openUpdate(${j.id},'${j.status}')"><i class="bi bi-pencil"></i></button>
        <button class="btn btn-sm btn-outline-danger py-0" onclick="deleteJob(${j.id})"><i class="bi bi-trash"></i></button>
      </td>
    </tr>`).join('');
  document.getElementById('tableInfo').textContent = `Showing ${start+1}–${Math.min(start+PAGE_SIZE,jobs.length)} of ${jobs.length} jobs`;
  const pages = Math.ceil(jobs.length / PAGE_SIZE);
  document.getElementById('pagination').innerHTML = pages <= 1 ? '' : [...Array(pages)].map((_,i) => `<button class="btn btn-sm ${i+1===currentPage?'btn-primary':'btn-outline-secondary'}" onclick="goPage(${i+1})">${i+1}</button>`).join('');
}

function filteredJobs() {
  const q=document.getElementById('searchInput').value.toLowerCase(), st=document.getElementById('statusFilter').value, src=document.getElementById('sourceFilter').value;
  return allJobs.filter(j => {
    const txt = `${j.title} ${j.company} ${j.location} ${(j.tags_list||[]).join(' ')}`.toLowerCase();
    return (!q||txt.includes(q))&&(!st||j.status===st)&&(!src||j.source===src);
  });
}
function filterJobs() { currentPage=1; renderTable(filteredJobs()); }
function clearFilters() { document.getElementById('searchInput').value=''; document.getElementById('statusFilter').value=''; document.getElementById('sourceFilter').value=''; filterJobs(); }
function goPage(p) { currentPage=p; renderTable(filteredJobs()); }

function openScrape() { document.getElementById('scrapeResult').classList.add('d-none'); new bootstrap.Modal(document.getElementById('scrapeModal')).show(); }

async function runScraper() {
  const keyword=document.getElementById('scrapeKeyword').value.trim()||'python', source=document.getElementById('scrapeSource').value;
  document.getElementById('spinnerMsg').textContent='Scraping '+source+'...';
  document.getElementById('spinnerOverlay').classList.add('active');
  try {
    const res=await fetch('/api/jobs/scrape/', {method:'POST',headers:{'Content-Type':'application/json','X-CSRFToken':getCookie('csrftoken')},body:JSON.stringify({keyword,source})});
    const data=await res.json();
    document.getElementById('spinnerOverlay').classList.remove('active');
    const el=document.getElementById('scrapeResult');
    el.className='alert alert-success';
    el.textContent='Done! Created '+data.created+' new jobs, skipped '+data.skipped+' duplicates.';
    loadJobs();
  } catch(e) {
    document.getElementById('spinnerOverlay').classList.remove('active');
    const el=document.getElementById('scrapeResult');
    el.className='alert alert-danger';
    el.textContent='Error: '+e.message;
  }
}

async function addJob() {
  const title=document.getElementById('addTitle').value.trim(), company=document.getElementById('addCompany').value.trim();
  if(!title||!company) { alert('Title and Company are required.'); return; }
  const payload={title,company,location:document.getElementById('addLocation').value,salary:document.getElementById('addSalary').value,url:document.getElementById('addUrl').value,status:document.getElementById('addStatus').value,tags:document.getElementById('addTags').value,notes:document.getElementById('addNotes').value,source:'manual'};
  const res=await fetch(API,{method:'POST',headers:{'Content-Type':'application/json','X-CSRFToken':getCookie('csrftoken')},body:JSON.stringify(payload)});
  if(res.ok) { bootstrap.Modal.getInstance(document.getElementById('addModal')).hide(); loadJobs(); }
  else { const err=await res.json(); const el=document.getElementById('addResult'); el.className='alert alert-danger'; el.textContent=JSON.stringify(err); el.classList.remove('d-none'); }
}

function openUpdate(id,s) { document.getElementById('updateJobId').value=id; document.getElementById('updateStatus').value=s; new bootstrap.Modal(document.getElementById('updateModal')).show(); }
async function saveStatus() {
  const id=document.getElementById('updateJobId').value, status=document.getElementById('updateStatus').value;
  await fetch(API+id+'/',{method:'PATCH',headers:{'Content-Type':'application/json','X-CSRFToken':getCookie('csrftoken')},body:JSON.stringify({status})});
  bootstrap.Modal.getInstance(document.getElementById('updateModal')).hide();
  loadJobs();
}
async function deleteJob(id) {
  if(!confirm('Delete this job?')) return;
  await fetch(API+id+'/',{method:'DELETE',headers:{'X-CSRFToken':getCookie('csrftoken')}});
  loadJobs();
}
function getCookie(name) { const val='; '+document.cookie; const parts=val.split('; '+name+'='); return parts.length===2?parts.pop().split(';').shift():''; }

loadJobs();
</script>
</body>
</html>
"@ | Set-Content -Path "templates\dashboard.html" -Encoding UTF8
Write-Host "  [OK] templates/dashboard.html" -ForegroundColor Green

Write-Host ""
Write-Host "All files created successfully!" -ForegroundColor Cyan
Write-Host ""
Write-Host "Now run these commands one by one:" -ForegroundColor Yellow
Write-Host "  pip install -r requirements.txt"
Write-Host "  python manage.py makemigrations jobs"
Write-Host "  python manage.py migrate"
Write-Host "  python manage.py createsuperuser"
Write-Host "  python manage.py runserver"