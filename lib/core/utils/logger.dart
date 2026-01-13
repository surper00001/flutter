import 'package:logger/logger.dart';
import 'package:my_app/config/app_config.dart';

/// 日志工具类
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2, // 显示方法调用栈数量
      errorMethodCount: 8, // 错误时显示更多方法调用栈
      lineLength: 120, // 每行最大长度
      colors: true, // 启用颜色
      printEmojis: true, // 打印表情符号
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart, // 打印时间
    ),
    level: AppConfig.debugMode ? Level.debug : Level.warning,
  );
  
  /// 调试日志
  static void d(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConfig.enableLog) {
      _logger.d(message, error: error, stackTrace: stackTrace);
    }
  }
  
  /// 信息日志
  static void i(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConfig.enableLog) {
      _logger.i(message, error: error, stackTrace: stackTrace);
    }
  }
  
  /// 警告日志
  static void w(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConfig.enableLog) {
      _logger.w(message, error: error, stackTrace: stackTrace);
    }
  }
  
  /// 错误日志
  static void e(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
  
  /// 致命错误日志
  static void f(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }
}

