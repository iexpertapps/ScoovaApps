"""
Device Model for Push Notification Registration
"""
import uuid
from django.db import models
from django.contrib.auth.models import User
from django.utils import timezone


class Device(models.Model):
    PLATFORM_CHOICES = [
        ('ios', 'iOS'),
        ('android', 'Android'),
    ]
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='devices')
    device_token = models.CharField(max_length=255)
    platform = models.CharField(max_length=10, choices=PLATFORM_CHOICES)
    device_id = models.CharField(max_length=255, unique=True)
    app_version = models.CharField(max_length=20, blank=True)
    os_version = models.CharField(max_length=50, blank=True)
    device_model = models.CharField(max_length=100, blank=True)
    push_enabled = models.BooleanField(default=True)
    registered_at = models.DateTimeField(auto_now_add=True)
    last_active = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'devices'
        unique_together = ['user', 'device_id', 'platform']
        indexes = [
            models.Index(fields=['user', 'push_enabled']),
            models.Index(fields=['device_id']),
        ]
    
    def __str__(self):
        return f"{self.platform} - {self.device_id}"

