"""
Deep Linking Views
Implements deep link validation and processing
"""
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from django.utils import timezone
from urllib.parse import urlparse, parse_qs
import re


@api_view(['GET'])
@permission_classes([AllowAny])
def validate_deep_link(request):
    """
    GET /app/deep-link/validate/
    Validate a deep link URL
    Query params: link (deep link URL)
    """
    link = request.query_params.get('link')
    if not link:
        return Response(
            {
                'valid': False,
                'error': 'Invalid deep link format',
                'message': 'The link parameter is required'
            },
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Parse deep link
    parsed = urlparse(link)
    
    # Check if it's a Scoova deep link
    valid_schemes = ['scoova', 'scoovapro', 'https']
    valid_hosts = ['app.scoovapro.com', 'www.scoovapro.com']
    
    is_valid_scheme = parsed.scheme in valid_schemes
    is_valid_host = parsed.netloc in valid_hosts or parsed.scheme in ['scoova', 'scoovapro']
    
    if not (is_valid_scheme and (is_valid_host or parsed.scheme in ['scoova', 'scoovapro'])):
        return Response(
            {
                'valid': False,
                'error': 'Invalid deep link format',
                'message': 'The provided link is not a valid Scoova deep link'
            },
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Extract deep link type and resource ID
    path = parsed.path.strip('/')
    parts = path.split('/')
    
    deep_link_type = None
    resource_id = None
    metadata = {}
    
    # Parse deep link patterns
    patterns = {
        'survey': r'^survey[s]?/([^/?]+)',
        'review': r'^review[s]?/([^/?]+)',
        'school': r'^school[s]?/([^/?]+)',
        'person': r'^person[s]?/people?/([^/?]+)',
        'claim': r'^claim/([^/?]+)',
        'auth': r'^auth/([^/?]+)',
    }
    
    for link_type, pattern in patterns.items():
        match = re.match(pattern, path, re.IGNORECASE)
        if match:
            deep_link_type = link_type
            resource_id = match.group(1)
            break
    
    # Parse query parameters
    query_params = parse_qs(parsed.query)
    if 'token' in query_params:
        metadata['token'] = query_params['token'][0]
    
    # Determine redirect path
    redirect_path = f'/{path}'
    if deep_link_type == 'survey':
        redirect_path = f'/surveys/{resource_id}'
    elif deep_link_type == 'school':
        redirect_path = f'/schools/{resource_id}'
    elif deep_link_type == 'person':
        redirect_path = f'/people/{resource_id}'
    
    # Check if auth required (surveys and claims typically require auth)
    requires_auth = deep_link_type in ['survey', 'claim']
    
    return Response({
        'valid': True,
        'type': deep_link_type,
        'resource_id': resource_id,
        'redirect_path': redirect_path,
        'requires_auth': requires_auth,
        'expires_at': None,  # Can be implemented for time-limited links
        'metadata': metadata
    })


@api_view(['POST'])
@permission_classes([AllowAny])
def process_deep_link(request):
    """
    POST /app/deep-link/process/
    Process a deep link and return navigation target
    """
    link = request.data.get('link')
    device_id = request.data.get('device_id')
    platform = request.data.get('platform', 'unknown')
    app_version = request.data.get('app_version', '1.0.0')
    
    if not link:
        return Response(
            {'error': 'link is required'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Validate the link first
    validation_response = validate_deep_link(request._request if hasattr(request, '_request') else request)
    
    if validation_response.status_code != status.HTTP_200_OK:
        return validation_response
    
    validation_data = validation_response.data
    
    if not validation_data.get('valid'):
        return Response(
            validation_data,
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Process based on type
    link_type = validation_data['type']
    resource_id = validation_data['resource_id']
    metadata = validation_data.get('metadata', {})
    
    # Fetch resource data based on type
    resource_data = {}
    action = 'open'
    
    if link_type == 'survey':
        # Fetch survey data
        from surveys.models import Survey
        try:
            survey = Survey.objects.get(id=resource_id)
            resource_data = {
                'id': str(survey.id),
                'title': survey.title,
                'status': survey.status
            }
            action = 'open_survey'
        except Survey.DoesNotExist:
            return Response(
                {'error': 'Survey not found'},
                status=status.HTTP_404_NOT_FOUND
            )
    
    elif link_type == 'school':
        from schools.models import School
        try:
            school = School.objects.get(id=resource_id)
            resource_data = {
                'id': str(school.id),
                'name': school.name
            }
            action = 'open_school'
        except School.DoesNotExist:
            return Response(
                {'error': 'School not found'},
                status=status.HTTP_404_NOT_FOUND
            )
    
    # Build redirect URL
    redirect_url = f'scoova://{link_type}/{resource_id}'
    if 'token' in metadata:
        redirect_url += f'?token={metadata["token"]}'
    
    return Response({
        'type': link_type,
        'resource': resource_data,
        'action': action,
        'data': {
            'invitation_token': metadata.get('token'),
            'survey_url': validation_data.get('redirect_path'),
        },
        'redirect_url': redirect_url
    })

