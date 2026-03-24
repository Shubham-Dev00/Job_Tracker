from rest_framework import serializers
from .models import Job, Interview


class InterviewSerializer(serializers.ModelSerializer):
    scheduled_at = serializers.DateTimeField(required=False, allow_null=True)
    interview_type_display = serializers.CharField(source='get_interview_type_display', read_only=True)
    outcome_display = serializers.CharField(source='get_outcome_display', read_only=True)

    class Meta:
        model = Interview
        fields = ['id','job','round_number','interview_type','interview_type_display',
                  'scheduled_at','interviewer','notes','outcome','outcome_display']


class JobSerializer(serializers.ModelSerializer):
    date_found    = serializers.DateTimeField(read_only=True)
    date_applied = serializers.DateField(required=False, allow_null=True)
    scraped_at    = serializers.DateTimeField(read_only=True)
    last_checked  = serializers.DateTimeField(read_only=True)
    interviews     = InterviewSerializer(many=True, read_only=True)
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    source_display = serializers.CharField(source='get_source_display', read_only=True)
    tags_list      = serializers.SerializerMethodField()

    class Meta:
        model = Job
        fields = ['id','title','company','location','url','salary','description','tags',
                  'tags_list','status','status_display','source','source_display',
                  'date_found','date_applied','notes','interviews', 'scraped_at', 'last_checked', 'is_active']

    def get_tags_list(self, obj):
        return obj.get_tags_list()


class JobListSerializer(serializers.ModelSerializer):
    date_found    = serializers.DateTimeField(read_only=True)
    scrapped_at    = serializers.DateTimeField(read_only=True)
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    tags_list      = serializers.SerializerMethodField()

    class Meta:
        model = Job
        fields = ['id','title','company','location','salary','status','status_display',
                  'source','date_found','tags_list', 'scrapped_at', 'is_active']

    def get_tags_list(self, obj):
        return obj.get_tags_list()
