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
    scraped_at  = models.DateTimeField(null=True, blank=True)
    last_checked = models.DateTimeField(null=True, blank=True)
    is_active   = models.BooleanField(default=True)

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
    scheduled_at   = models.DateTimeField(null=True, blank=True)
    interviewer    = models.CharField(max_length=255, blank=True, default='')
    notes          = models.TextField(blank=True, default='')
    outcome        = models.CharField(max_length=20, choices=OUTCOME_CHOICES, default='pending')

    class Meta:
        ordering = ['scheduled_at']

    def __str__(self):
        return f'Round {self.round_number} for {self.job}'
