"""
Utility functions for reviews
"""
from django.core.cache import cache
from django.conf import settings


def rate_limit_anonymous_review(device_id=None, client_ip=None):
    """
    Rate limiting for anonymous reviews: 5 reviews/hour per device/IP
    Returns True if allowed, False if rate limited
    """
    RATE_LIMIT = 5  # reviews per hour
    RATE_LIMIT_WINDOW = 3600  # 1 hour in seconds
    
    # Use device_id if available, otherwise use IP
    identifier = device_id or client_ip or 'unknown'
    cache_key = f'anonymous_review_limit:{identifier}'
    
    # Get current count
    count = cache.get(cache_key, 0)
    
    if count >= RATE_LIMIT:
        return False
    
    # Increment count
    cache.set(cache_key, count + 1, RATE_LIMIT_WINDOW)
    return True

