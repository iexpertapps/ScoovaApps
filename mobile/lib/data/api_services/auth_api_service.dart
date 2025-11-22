import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import '../../domain/models/user_model.dart';

part 'auth_api_service.g.dart';

@RestApi()
abstract class AuthAPI {
  factory AuthAPI(Dio dio, {String baseUrl}) = _AuthAPI;
  
  @POST('/auth/login/')
  Future<Map<String, dynamic>> login(@Body() Map<String, dynamic> body);
  
  @POST('/auth/register/')
  Future<Map<String, dynamic>> register(@Body() Map<String, dynamic> body);
  
  @POST('/auth/oauth/google/')
  Future<Map<String, dynamic>> oauthGoogle(@Body() Map<String, dynamic> body);
  
  @POST('/auth/oauth/apple/')
  Future<Map<String, dynamic>> oauthApple(@Body() Map<String, dynamic> body);
  
  @POST('/auth/logout/')
  Future<Map<String, dynamic>> logout(@Body() Map<String, dynamic> body);
  
  @POST('/auth/token/refresh/')
  Future<Map<String, dynamic>> refreshToken(@Body() Map<String, dynamic> body);
  
  @GET('/auth/me/')
  Future<UserModel> getCurrentUser();
}

