import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'deep_link_api_service.g.dart';

@RestApi()
abstract class DeepLinkAPI {
  factory DeepLinkAPI(Dio dio, {String baseUrl}) = _DeepLinkAPI;
  
  @GET('/app/deep-link/validate/')
  Future<Map<String, dynamic>> validate(@Queries() Map<String, dynamic> queryParams);
  
  @POST('/app/deep-link/process/')
  Future<Map<String, dynamic>> process(@Body() Map<String, dynamic> body);
}

