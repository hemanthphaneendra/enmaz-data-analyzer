import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio_api;
import 'package:flutter/cupertino.dart';
import 'api_endpoint.dart';

class ApiService {
  static late Dio _dio;

  static void init({
    required String measurementType,
  }) async {
    try {
      //var accessToken = await SharedPreferenceLocalStorage.getAccessToken();
      var accessToken = '';
      var options = BaseOptions(
        baseUrl: measurementType,
        followRedirects: false,
        connectTimeout: const Duration(milliseconds: 1000),
      );
      _dio = Dio(options);
      debugPrint("auth : $accessToken");
      _dio.options.headers["Authorization"] = accessToken.toString();
      _dio.options.headers["Content-Type"] = "application/json";
    } catch (e) {
      debugPrint('$e');
    }
  }

  static Future<dynamic> getAuthToken({
    required endpoint,
    param = const {"": ""},
    required String measurementType,
  }) async {
    try {
      dio_api.Response response;
      var dio = dio_api.Dio();
      debugPrint("--------------------");
      debugPrint("REQUEST TYPE : AUTH ");
      debugPrint("REQUEST END POINT : $endpoint");
      debugPrint("REQUEST DATA : $param");
      debugPrint("REQUEST DATA URL : ${measurementType + endpoint}");
      response = await dio.post(
        measurementType + endpoint,
        options: Options(contentType: 'application/json'),
        data: param,
      );
      return response;
    } on DioException catch (err) {
      return err.response;
    }
  }

  static Future<dynamic> postRequest({
    required endpoint,
    param = const {"": ""},
    String token = '',
    String xApiKey = '',
  }) async {
    try {
      debugPrint("--------------------");
      debugPrint("REQUEST TYPE : POST ");
      debugPrint("REQUEST END POINT : $endpoint");
      debugPrint("REQUEST DATA : $param");

      _dio.options.receiveTimeout = const Duration(minutes: 10);

      // Only set content-type when NOT FormData
      final isFormData = param is dio_api.FormData;

      final headers = {
        if (!isFormData) "Content-Type": "application/json",
        if (token.isNotEmpty) "Authorization": "Bearer $token",
        if (xApiKey.isNotEmpty) "x-api-key": xApiKey,
      };

      final response = await _dio.post(
        endpoint,
        data: param,
        options: dio_api.Options(headers: headers),
      );

      return response;
    } on dio_api.DioException catch (err) {
      return err.response;
    }
  }

  static Future<dynamic> offlineDataPostRequest({
    required String endpoint,
    String token = '',
  }) async {
    try {
      debugPrint("--------------------");
      debugPrint("REQUEST TYPE : Post ");
      debugPrint("REQUEST END POINT : $endpoint");
      debugPrint("Token: ${token.toString()}");

      _dio.options.receiveTimeout = const Duration(minutes: 5);

      final response = await _dio.post(
        endpoint,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        ),
      );
      return response;
    } on DioException catch (err) {
      return err.response;
    }
  }

  static Future<dynamic> getRequest({
    endpoint,
    param = const {"": ""},
    token = '',
  }) async {
    try {
      debugPrint("--------------------");
      debugPrint("REQUEST TYPE : GET ");
      debugPrint("REQUEST END POINT : $endpoint");
      debugPrint("REQUEST DATA : $param");
      debugPrint("Token: ${token.toString()}");

      _dio.options.receiveTimeout = const Duration(seconds: 20);

      final response = await _dio.get(
        endpoint,
        options: Options(
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
          headers: {
            "Content-Type": "application/json",
            HttpHeaders.contentTypeHeader: 'application/json',
            "Authorization": "Bearer $token",
          },
        ),
        data: param,
      );
      return response;
    } on DioException catch (err) {
      return err.response;
    }
  }

  static Future<dynamic> offlineDataGetRequest({
    required String endpoint,
    String token = '',
  }) async {
    try {
      debugPrint("--------------------");
      debugPrint("REQUEST TYPE : GET ");
      debugPrint("REQUEST END POINT : $endpoint");
      debugPrint("Token: ${token.toString()}");

      _dio.options.receiveTimeout = const Duration(minutes: 5);

      final response = await _dio.get(
        endpoint,
        options: Options(
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
          headers: {
            HttpHeaders.contentTypeHeader: 'application/json',
            "Authorization": "Bearer $token",
          },
        ),
      );
      return response;
    } on DioException catch (err) {
      return err.response;
    }
  }

  static Future<dynamic> serviceDevice({
    ipAddress,
  }) async {
    String token = '';
    // await SharedPreferenceLocalStorage.getAccessToken().then(
    //       (value) => token = value ?? '',
    // );
    var response = await postRequest(
      endpoint: ApiEndpoint.serviceDevice(
        ipAddress: ipAddress,
      ),
      token: token,
    );
    return response;
  }

  static Future<dynamic> recordData({
    data,
    ipAddress,
  }) async {
    // String token = '';
    // await SharedPreferenceLocalStorage.getAccessToken().then(
    //       (value) => token = value ?? '',
    // );
    var response = await postRequest(
      endpoint: ApiEndpoint.recordData(
        ipAddress: ipAddress,
      ),
      // token: token,
      param: data,
    );
    return response;
  }

  static Future<dynamic> getFftSeriesData({data, ipAddress}) async {
    // String token = '';
    // await SharedPreferenceLocalStorage.getAccessToken().then(
    //       (value) => token = value ?? '',
    // );
    var response = await postRequest(
      endpoint: ApiEndpoint.getFFTSeries(
        ipAddress: ipAddress,
      ),
      // token: token,
      param: data,
    );
    return response;
  }

  static Future<dynamic> downloadRawData({
    ipAddress,
    data,
  }) async {
    // String token = '';
    // await SharedPreferenceLocalStorage.getAccessToken().then(
    //       (value) => token = value ?? '',
    // );
    var response = await getRequest(
      endpoint: ApiEndpoint.downloadRawData(
        ipAddress: ipAddress,
      ),
      // token: token,
      param: data,
    );
    return response;
  }

  static Future<dynamic> downloadUffData({
    ipAddress,
    data,
  }) async {
    // String token = '';
    // await SharedPreferenceLocalStorage.getAccessToken().then(
    //       (value) => token = value ?? '',
    // );
    var response = await getRequest(
      endpoint: ApiEndpoint.downloadUffData(
        ipAddress: ipAddress,
      ),
      // token: token,
      param: data,
    );
    return response;
  }
}