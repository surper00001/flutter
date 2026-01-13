/// 应用常量
class AppConstants {
  // 存储 Key
  static const String keyThemeMode = 'theme_mode';
  static const String keyUserToken = 'user_token';
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  
  // API 路径
  static const String apiLogin = '/auth/login';
  static const String apiLogout = '/auth/logout';
  static const String apiUserInfo = '/user/info';
  
  // 页面路由名称
  static const String routeHome = '/';
  static const String routeSettings = '/settings';
  
  // 默认值
  static const int defaultPageSize = 20;
  static const int defaultTimeout = 30;
  
  // 文件类型
  static const List<String> imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
  static const List<String> videoExtensions = ['mp4', 'avi', 'mov', 'wmv'];
  static const List<String> documentExtensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx'];
}


