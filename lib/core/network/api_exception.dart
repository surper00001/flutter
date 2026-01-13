import 'package:dio/dio.dart';

/// API 异常类
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;
  
  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });
  
  /// 从 DioException 创建 ApiException
  factory ApiException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: '连接超时，请检查网络',
          statusCode: 408,
        );
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'] ?? 
                       error.response?.statusMessage ?? 
                       '服务器错误';
        return ApiException(
          message: message.toString(),
          statusCode: statusCode,
          data: error.response?.data,
        );
      
      case DioExceptionType.cancel:
        return ApiException(
          message: '请求已取消',
          statusCode: -1,
        );
      
      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') ?? false) {
          return ApiException(
            message: '网络连接失败，请检查网络设置',
            statusCode: -1,
          );
        }
        return ApiException(
          message: error.message ?? '未知错误',
          statusCode: -1,
        );
      
      default:
        return ApiException(
          message: '网络错误，请稍后重试',
          statusCode: -1,
        );
    }
  }
  
  @override
  String toString() => message;
}


