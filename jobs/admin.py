from django.contrib import admin
from .models import Job, Interview

class InterviewInline(admin.TabularInline):
    model  = Interview
    extra  = 0
    fields = ('round_number', 'interview_type', 'scheduled_at', 'outcome')

# @admin.register(Job)
class JobAdmin(admin.ModelAdmin):
    list_display  = ('title', 'company', 'location', 'status', 'source', 'date_found')
    list_filter   = ('status', 'source')
    search_fields = ('title', 'company', 'location', 'tags')
    inlines       = [InterviewInline]

# @admin.register(Interview)
class InterviewAdmin(admin.ModelAdmin):
    list_display  = ('job', 'round_number', 'interview_type', 'scheduled_at', 'outcome')
    list_filter   = ('interview_type', 'outcome')

admin.site.register(Job)
admin.site.register(Interview)