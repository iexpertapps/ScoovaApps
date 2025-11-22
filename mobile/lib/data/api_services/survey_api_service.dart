import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import '../../domain/models/survey_model.dart';

part 'survey_api_service.g.dart';

@RestApi()
abstract class SurveyAPI {
  factory SurveyAPI(Dio dio, {String baseUrl}) = _SurveyAPI;
  
  @POST('/surveys/')
  Future<SurveyModel> create(@Body() Map<String, dynamic> body);
  
  // Note: sendCsv is implemented manually in SurveyAPIManual
  // due to Retrofit code generation issues with MultipartFile
  // The sendCsv method is handled separately - see SurveyAPIManual
  
  @GET('/surveys/')
  Future<Map<String, dynamic>> list(@Queries() Map<String, dynamic>? queryParams);
  
  @GET('/surveys/{id}/')
  Future<SurveyModel> detail(@Path('id') String id);
  
  @GET('/surveys/{id}/responses/')
  Future<Map<String, dynamic>> listResponses(@Path('id') String id);
  
  @POST('/surveys/{id}/send-invitations/')
  Future<Map<String, dynamic>> sendInvitations(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}

