import 'package:flutter/material.dart';
import 'app.dart';

/// Flutter 应用入口点
/// 
/// main() 函数是 Dart 程序的入口点
/// 在 Flutter 应用中，main() 函数必须调用 runApp() 来启动应用
/// 
/// Flutter 应用启动流程：
/// 1. main() 函数执行
/// 2. runApp() 创建并运行 Flutter 应用
/// 3. App Widget 被创建并成为应用的根 Widget
/// 4. Flutter 框架开始构建 Widget 树并渲染到屏幕
/// 
/// 学习要点：
/// - runApp() 接收一个 Widget 作为参数，这个 Widget 成为应用的根
/// - 通常根 Widget 是 MaterialApp 或 CupertinoApp
/// - 在 main() 中可以进行一些初始化操作（如初始化插件、设置错误处理等）
void main() {
  // runApp() 是 Flutter 框架提供的函数
  // 它接收一个 Widget 作为参数，这个 Widget 成为应用的根 Widget
  // 所有其他 Widget 都是这个根 Widget 的子节点
  runApp(const App());
}
