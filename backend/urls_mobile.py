"""
URL Configuration for Mobile API Endpoints
"""
from django.urls import path, include
from rest_framework.routers import DefaultRouter

# Import views
from notifications import views as notification_views
from reviews import views_anonymous as review_views
from schools import views_location as school_views
from app_deep_linking import views as deep_link_views

router = DefaultRouter()

urlpatterns = [
    # Push Notification Device Registration
    path('notifications/devices/register/', notification_views.register_device, name='register-device'),
    path('notifications/devices/<uuid:device_id>/', notification_views.update_device, name='update-device'),
    path('notifications/devices/<uuid:device_id>/unregister/', notification_views.unregister_device, name='unregister-device'),
    path('notifications/devices/', notification_views.list_devices, name='list-devices'),
    
    # Anonymous Review Submission
    path('reviews/anonymous/', review_views.submit_anonymous_review, name='anonymous-review'),
    
    # Location-Based School Search
    path('schools/nearby/', school_views.nearby_schools, name='nearby-schools'),
    path('schools/', school_views.list_schools_with_location, name='schools-list'),
    
    # Deep Linking
    path('app/deep-link/validate/', deep_link_views.validate_deep_link, name='validate-deep-link'),
    path('app/deep-link/process/', deep_link_views.process_deep_link, name='process-deep-link'),
]

