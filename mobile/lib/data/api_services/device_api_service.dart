import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import '../../domain/models/device_model.dart';

part 'device_api_service.g.dart';

@RestApi()
abstract class DeviceAPI {
  factory DeviceAPI(Dio dio, {String baseUrl}) = _DeviceAPI;
  
  @POST('/notifications/devices/register/')
  Future<DeviceModel> register(@Body() Map<String, dynamic> body);
  
  @PATCH('/notifications/devices/{device_id}/')
  Future<DeviceModel> update(@Path('device_id') String deviceId, @Body() Map<String, dynamic> body);
  
  @DELETE('/notifications/devices/{device_id}/unregister/')
  Future<Map<String, dynamic>> unregister(@Path('device_id') String deviceId);
  
  @GET('/notifications/devices/')
  Future<Map<String, dynamic>> list();
}

