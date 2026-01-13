/// 应用配置
class AppConfig {
  // 应用名称
  static const String appName = 'My App';
  
  // 应用版本
  static const String appVersion = '1.0.0';
  
  // API 基础地址（可根据环境切换）
  static const String baseUrl = 'https://api.example.com';
  
  // API 超时时间（秒）
  static const int connectTimeout = 30;
  static const int receiveTimeout = 30;
  
  // 是否启用调试模式
  static const bool debugMode = true;
  
  // 是否启用日志
  static const bool enableLog = true;
  
  // 是否启用缓存
  static const bool enableCache = true;
  
  // 缓存最大大小（MB）
  static const int cacheMaxSize = 100;
}


