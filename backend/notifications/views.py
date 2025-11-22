"""
Push Notification Device Registration Views
Implements the 4 critical endpoints for device management
"""
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.utils import timezone
from .models import Device
from .serializers import DeviceSerializer, DeviceRegistrationSerializer


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def register_device(request):
    """
    POST /notifications/devices/register/
    Register a new device for push notifications
    """
    serializer = DeviceRegistrationSerializer(data=request.data)
    if serializer.is_valid():
        device_data = serializer.validated_data
        
        # Check if device already exists
        device, created = Device.objects.update_or_create(
            user=request.user,
            device_id=device_data['device_id'],
            platform=device_data['platform'],
            defaults={
                'device_token': device_data['device_token'],
                'app_version': device_data.get('app_version', ''),
                'os_version': device_data.get('os_version', ''),
                'device_model': device_data.get('device_model', ''),
                'push_enabled': device_data.get('push_enabled', True),
                'last_active': timezone.now(),
            }
        )
        
        if not created:
            device.registered_at = timezone.now()
            device.save()
        
        return Response(
            DeviceSerializer(device).data,
            status=status.HTTP_201_CREATED
        )
    
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@api_view(['PATCH'])
@permission_classes([IsAuthenticated])
def update_device(request, device_id):
    """
    PATCH /notifications/devices/{device_id}/
    Update device information (token, app version, etc.)
    """
    try:
        device = Device.objects.get(
            id=device_id,
            user=request.user
        )
    except Device.DoesNotExist:
        return Response(
            {'error': 'Device not found'},
            status=status.HTTP_404_NOT_FOUND
        )
    
    serializer = DeviceSerializer(device, data=request.data, partial=True)
    if serializer.is_valid():
        serializer.save(last_active=timezone.now())
        return Response(serializer.data)
    
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@api_view(['DELETE'])
@permission_classes([IsAuthenticated])
def unregister_device(request, device_id):
    """
    DELETE /notifications/devices/{device_id}/unregister/
    Unregister a device (remove from push notifications)
    """
    try:
        device = Device.objects.get(
            id=device_id,
            user=request.user
        )
        device.delete()
        return Response(
            {'success': True, 'message': 'Device unregistered successfully'},
            status=status.HTTP_200_OK
        )
    except Device.DoesNotExist:
        return Response(
            {'error': 'Device not found'},
            status=status.HTTP_404_NOT_FOUND
        )


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def list_devices(request):
    """
    GET /notifications/devices/
    List all devices registered for the current user
    """
    devices = Device.objects.filter(user=request.user)
    serializer = DeviceSerializer(devices, many=True)
    
    return Response({
        'count': devices.count(),
        'results': serializer.data
    })

