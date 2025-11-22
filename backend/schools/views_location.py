"""
Location-Based School Search Views
Implements nearby schools search with distance calculation using PostGIS
"""
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from django.contrib.gis.geos import Point
from django.contrib.gis.measure import Distance
from django.contrib.gis.db.models.functions import Distance as DistanceFunc
from .models import School
from .serializers import SchoolSerializer


@api_view(['GET'])
@permission_classes([AllowAny])
def nearby_schools(request):
    """
    GET /schools/nearby/
    Get schools near a location with distance calculation
    Query params: latitude, longitude, radius (km), limit, country, city, curriculum
    """
    try:
        latitude = float(request.query_params.get('latitude'))
        longitude = float(request.query_params.get('longitude'))
        radius_km = int(request.query_params.get('radius', 50))  # Default 50km
        limit = int(request.query_params.get('limit', 20))  # Default 20 results
    except (ValueError, TypeError):
        return Response(
            {'error': 'latitude and longitude are required and must be valid numbers'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Validate radius and limit
    radius_km = min(radius_km, 500)  # Max 500km
    limit = min(limit, 100)  # Max 100 results
    
    # Create point from coordinates
    user_location = Point(longitude, latitude, srid=4326)
    
    # Build query
    queryset = School.objects.filter(
        location__distance_lte=(user_location, Distance(km=radius_km))
    ).annotate(
        distance_km=DistanceFunc('location', user_location)
    ).order_by('distance_km')
    
    # Apply filters
    country = request.query_params.get('country')
    if country:
        queryset = queryset.filter(country=country)
    
    city = request.query_params.get('city')
    if city:
        queryset = queryset.filter(city=city)
    
    curriculum = request.query_params.get('curriculum')
    if curriculum:
        queryset = queryset.filter(programs__icontains=curriculum)
    
    # Limit results
    schools = queryset[:limit]
    
    serializer = SchoolSerializer(schools, many=True)
    
    # Format response with distance
    results = []
    for school_data, school_obj in zip(serializer.data, schools):
        distance_km = school_obj.distance_km.km
        distance_miles = distance_km * 0.621371  # Convert to miles
        
        school_data['distance_km'] = round(distance_km, 2)
        school_data['distance_miles'] = round(distance_miles, 2)
        results.append(school_data)
    
    return Response({
        'count': len(results),
        'user_location': {
            'latitude': latitude,
            'longitude': longitude
        },
        'results': results
    })


@api_view(['GET'])
@permission_classes([AllowAny])
def list_schools_with_location(request):
    """
    GET /schools/ (Enhanced)
    Enhanced schools list with optional location-based distance calculation
    """
    queryset = School.objects.all()
    
    # Check if location parameters provided
    latitude = request.query_params.get('latitude')
    longitude = request.query_params.get('longitude')
    sort_by_distance = request.query_params.get('sort_by_distance', 'false').lower() == 'true'
    
    if latitude and longitude and sort_by_distance:
        try:
            lat = float(latitude)
            lon = float(longitude)
            user_location = Point(lon, lat, srid=4326)
            
            queryset = queryset.annotate(
                distance_km=DistanceFunc('location', user_location)
            ).order_by('distance_km')
        except (ValueError, TypeError):
            pass  # Ignore invalid coordinates
    
    # Apply other filters
    country = request.query_params.get('country')
    if country:
        queryset = queryset.filter(country=country)
    
    city = request.query_params.get('city')
    if city:
        queryset = queryset.filter(city=city)
    
    # Pagination
    page_size = int(request.query_params.get('page_size', 20))
    page = int(request.query_params.get('page', 1))
    start = (page - 1) * page_size
    end = start + page_size
    
    schools = queryset[start:end]
    serializer = SchoolSerializer(schools, many=True)
    
    # Add distance if location provided
    results = serializer.data
    if latitude and longitude:
        try:
            lat = float(latitude)
            lon = float(longitude)
            user_location = Point(lon, lat, srid=4326)
            
            for school_data, school_obj in zip(results, schools):
                if school_obj.location:
                    distance_km = user_location.distance(school_obj.location) * 111.0  # Approximate km
                    distance_miles = distance_km * 0.621371
                    school_data['distance_km'] = round(distance_km, 2)
                    school_data['distance_miles'] = round(distance_miles, 2)
        except (ValueError, TypeError):
            pass
    
    return Response({
        'count': queryset.count(),
        'results': results
    })

