import 'package:flutter/material.dart';

/// 应用全局状态管理
class AppProvider extends ChangeNotifier {
  // 当前主题模式
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  
  // 是否深色模式
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  
  /// 切换主题
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    notifyListeners();
  }
  
  /// 设置主题
  void setTheme(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }
  
  // 加载状态
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  /// 设置加载状态
  void setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }
}


