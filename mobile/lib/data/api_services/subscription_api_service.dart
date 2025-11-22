import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import '../../domain/models/subscription_model.dart';

part 'subscription_api_service.g.dart';

@RestApi()
abstract class SubscriptionAPI {
  factory SubscriptionAPI(Dio dio, {String baseUrl}) = _SubscriptionAPI;
  
  @POST('/subscriptions/purchase/')
  Future<Map<String, dynamic>> create(@Body() Map<String, dynamic> body);
  
  @GET('/subscriptions/plans/')
  Future<Map<String, dynamic>> list(@Queries() Map<String, dynamic>? queryParams);
  
  @GET('/subscriptions/current/')
  Future<SubscriptionModel> getCurrent();
  
  @POST('/subscriptions/verify/')
  Future<Map<String, dynamic>> verify(@Body() Map<String, dynamic> body);
  
  @POST('/subscriptions/cancel/')
  Future<Map<String, dynamic>> cancel();
}

