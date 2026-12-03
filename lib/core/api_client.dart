import 'package:dio/dio.dart';

class ApiClient {
  ApiClient() : _dio = Dio(
    BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    )
  );

  final Dio _dio;

  Future<dynamic> get(String path) async {
    try{

    
     final res= await _dio.get(path);
     return res.data;
    }on DioException catch(e){
          print("Error : ${e.toString()}");
          rethrow;
    }
  }
  
}