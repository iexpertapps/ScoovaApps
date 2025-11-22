"""
Anonymous Review Submission Views
Implements anonymous review submission with rate limiting
"""
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from django.utils import timezone
from django.core.cache import cache
from django.db import transaction
from .models import Review, School
from .serializers import AnonymousReviewSerializer, ReviewSerializer
from .utils import rate_limit_anonymous_review


@api_view(['POST'])
@permission_classes([AllowAny])
def submit_anonymous_review(request):
    """
    POST /reviews/anonymous/
    Submit a review without authentication (anonymous)
    Rate limited: 5 reviews/hour per device/IP
    """
    # Rate limiting check
    device_id = request.data.get('device_id')
    client_ip = request.META.get('REMOTE_ADDR')
    
    if not rate_limit_anonymous_review(device_id, client_ip):
        return Response(
            {
                'error': 'Rate limit exceeded',
                'message': 'You can only submit 5 reviews per hour. Please try again later.'
            },
            status=status.HTTP_429_TOO_MANY_REQUESTS
        )
    
    serializer = AnonymousReviewSerializer(data=request.data)
    if not serializer.is_valid():
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
    
    data = serializer.validated_data
    
    # Validate: People reviews can only use short form (per .cursorrules)
    if data.get('person') and data.get('review_form') == 'long':
        return Response(
            {
                'error': 'Validation error',
                'message': 'People reviews can only use short form'
            },
            status=status.HTTP_400_BAD_REQUEST
        )
    
    try:
        with transaction.atomic():
            # Handle school (UUID or name)
            school = None
            if isinstance(data['school'], str):
                # Try to find by UUID first
                try:
                    school = School.objects.get(id=data['school'])
                except School.DoesNotExist:
                    # Create new school if name provided
                    school = School.objects.create(
                        name=data['school'],
                        status='pending',  # Requires admin approval
                    )
            else:
                school = data['school']
            
            # Create anonymous review
            review = Review.objects.create(
                school=school,
                person=data.get('person'),
                title=data.get('title'),
                content=data.get('content', ''),
                overall_rating=data['overall_rating'],
                reviewer_type=data['reviewer_type'],
                review_form=data['review_form'],
                status='pending',  # Requires moderation
                is_anonymous=True,
                # Category ratings
                academics_rating=data.get('academics_rating'),
                facilities_rating=data.get('facilities_rating'),
                staff_rating=data.get('staff_rating'),
                value_rating=data.get('value_rating'),
                # Additional fields
                pros=data.get('pros'),
                cons=data.get('cons'),
                detailed_text=data.get('detailed_text'),
                would_recommend=data.get('would_recommend'),
                attendance_years=data.get('attendance_years'),
            )
            
            # Check if user is eligible for unlock (free user)
            unlock_eligible = False
            if request.user.is_authenticated:
                # Check subscription status
                subscription = getattr(request.user, 'subscription', None)
                if not subscription or subscription.status != 'active':
                    unlock_eligible = True
            
            return Response(
                {
                    'id': str(review.id),
                    'status': review.status,
                    'message': 'Review submitted successfully. It will be published after moderation (typically within 2 days).',
                    'unlock_review_eligible': unlock_eligible,
                    'school': {
                        'id': str(school.id),
                        'name': school.name
                    },
                    'created_at': review.created_at.isoformat()
                },
                status=status.HTTP_201_CREATED
            )
    
    except Exception as e:
        return Response(
            {'error': str(e)},
            status=status.HTTP_500_INTERNAL_SERVER_ERROR
        )

