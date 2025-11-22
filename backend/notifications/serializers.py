"""
Serializers for Device Registration
"""
from rest_framework import serializers
from .models import Device


class DeviceSerializer(serializers.ModelSerializer):
    class Meta:
        model = Device
        fields = [
            'id',
            'device_token',
            'platform',
            'device_id',
            'app_version',
            'os_version',
            'device_model',
            'push_enabled',
            'registered_at',
            'last_active',
        ]
        read_only_fields = ['id', 'registered_at', 'last_active']


class DeviceRegistrationSerializer(serializers.Serializer):
    device_token = serializers.CharField(required=True, max_length=255)
    platform = serializers.ChoiceField(
        choices=['ios', 'android'],
        required=True
    )
    device_id = serializers.CharField(required=True, max_length=255)
    app_version = serializers.CharField(required=False, max_length=20, allow_blank=True)
    os_version = serializers.CharField(required=False, max_length=50, allow_blank=True)
    device_model = serializers.CharField(required=False, max_length=100, allow_blank=True)
    push_enabled = serializers.BooleanField(required=False, default=True)
    
    def validate(self, data):
        # If any device field is provided, device_token, platform, and device_id are required
        if 'device_token' in data or 'platform' in data or 'device_id' in data:
            required_fields = ['device_token', 'platform', 'device_id']
            for field in required_fields:
                if field not in data or not data[field]:
                    raise serializers.ValidationError(
                        f"{field} is required when registering a device"
                    )
        return data

