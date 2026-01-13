import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:my_app/core/utils/logger.dart';

/// 网络状态枚举
/// 
/// 表示不同的网络连接类型
enum NetworkStatus {
  wifi,        // WiFi 网络
  mobile,      // 移动网络（4G/5G）
  ethernet,    // 有线网络（桌面设备）
  none,        // 无网络连接
  unknown,     // 未知状态
}

/// 网络状态服务
/// 
/// 这个类用于检测和管理设备的网络连接状态
/// 
/// Flutter 网络检测原理：
/// 1. 使用 connectivity_plus 插件检测网络类型（WiFi、移动网络等）
/// 2. 监听网络状态变化
/// 3. 可以区分不同的网络类型
/// 
/// 注意：
/// - connectivity_plus 只能检测网络类型，不能检测是否能真正访问互联网
/// - 如果需要检测是否能访问互联网，需要实际发送网络请求
/// 
/// 使用示例：
/// ```dart
/// final networkService = NetworkService();
/// 
/// // 检查当前网络状态
/// final status = await networkService.getNetworkStatus();
/// print('网络类型: ${status.name}');
/// 
/// // 监听网络变化
/// networkService.onNetworkChange.listen((status) {
///   print('网络状态变化: ${status.name}');
/// });
/// ```
class NetworkService {
  // 单例模式
  static final NetworkService _instance = NetworkService._();
  factory NetworkService() => _instance;
  NetworkService._();

  final Connectivity _connectivity = Connectivity();
  
  // StreamController 用于创建自定义的 Stream
  // 当网络状态变化时，通过这个 Stream 通知监听者
  final StreamController<NetworkStatus> _networkStatusController =
      StreamController<NetworkStatus>.broadcast();

  /// 获取当前网络状态
  /// 
  /// 返回当前设备的网络连接类型
  /// 
  /// 注意：这个方法只检测网络类型，不检测是否能访问互联网
  /// 例如：设备连接到 WiFi，但 WiFi 没有互联网连接，这个方法仍会返回 WiFi
  Future<NetworkStatus> getNetworkStatus() async {
    try {
      // 获取当前的网络连接结果
      // ConnectivityResult 是 connectivity_plus 包定义的类型
      final result = await _connectivity.checkConnectivity();

      // 将 ConnectivityResult 转换为我们的 NetworkStatus 枚举
      return _convertToNetworkStatus(result);
    } catch (e) {
      AppLogger.e('获取网络状态失败', e);
      return NetworkStatus.unknown;
    }
  }

  /// 监听网络状态变化
  /// 
  /// 返回一个 Stream，当网络状态发生变化时会发出新的 NetworkStatus
  /// 
  /// 使用场景：
  /// - 检测网络断开，提示用户
  /// - 网络恢复时自动重试请求
  /// - 根据网络类型调整应用行为（WiFi 下载大文件，移动网络使用压缩）
  /// 
  /// 使用示例：
  /// ```dart
  /// final subscription = networkService.onNetworkChange.listen((status) {
  ///   if (status == NetworkStatus.none) {
  ///     // 网络断开，显示提示
  ///   } else if (status == NetworkStatus.wifi) {
  ///     // 连接到 WiFi，可以下载大文件
  ///   }
  /// });
  /// 
  /// // 记得在不需要时取消监听
  /// subscription.cancel();
  /// ```
  Stream<NetworkStatus> get onNetworkChange {
    // 首先发送当前网络状态
    _connectivity.checkConnectivity().then((result) {
      _networkStatusController.add(_convertToNetworkStatus(result));
    });

    // 监听网络变化
    // onConnectivityChanged 返回一个 Stream，当网络状态变化时会发出新值
    _connectivity.onConnectivityChanged.listen((result) {
      final status = _convertToNetworkStatus(result);
      AppLogger.i('网络状态变化: ${status.name}');
      _networkStatusController.add(status);
    });

    return _networkStatusController.stream;
  }

  /// 将 ConnectivityResult 转换为 NetworkStatus
  /// 
  /// 这是一个内部辅助方法，用于转换网络状态类型
  NetworkStatus _convertToNetworkStatus(dynamic result) {
    // connectivity_plus 5.0+ 返回 List<ConnectivityResult>
    // 旧版本返回单个 ConnectivityResult
    // 为了兼容性，我们处理两种情况
    
    List<ConnectivityResult> results;
    if (result is List<ConnectivityResult>) {
      results = result;
    } else if (result is ConnectivityResult) {
      results = [result];
    } else {
      return NetworkStatus.unknown;
    }

    // ConnectivityResult 可能包含多个值（例如同时连接 WiFi 和移动网络）
    // 我们按优先级选择：WiFi > 移动网络 > 有线网络 > 无网络

    if (results.contains(ConnectivityResult.wifi)) {
      return NetworkStatus.wifi;
    } else if (results.contains(ConnectivityResult.mobile)) {
      return NetworkStatus.mobile;
    } else if (results.contains(ConnectivityResult.ethernet)) {
      return NetworkStatus.ethernet;
    } else if (results.contains(ConnectivityResult.none)) {
      return NetworkStatus.none;
    } else {
      return NetworkStatus.unknown;
    }
  }

  /// 检查是否有网络连接
  /// 
  /// 返回 true 表示有网络连接（WiFi、移动网络或有线网络）
  /// 返回 false 表示无网络连接
  Future<bool> hasConnection() async {
    final status = await getNetworkStatus();
    return status != NetworkStatus.none && status != NetworkStatus.unknown;
  }

  /// 检查是否是 WiFi 网络
  /// 
  /// WiFi 网络通常速度较快且不消耗移动流量
  /// 适合下载大文件、同步数据等操作
  Future<bool> isWifi() async {
    final status = await getNetworkStatus();
    return status == NetworkStatus.wifi;
  }

  /// 检查是否是移动网络
  /// 
  /// 移动网络可能消耗用户流量，且速度可能较慢
  /// 应该提示用户或使用数据压缩
  Future<bool> isMobile() async {
    final status = await getNetworkStatus();
    return status == NetworkStatus.mobile;
  }

  /// 获取网络状态描述文本
  /// 
  /// 用于在 UI 中显示当前网络状态
  String getNetworkStatusText(NetworkStatus status) {
    switch (status) {
      case NetworkStatus.wifi:
        return 'WiFi 网络';
      case NetworkStatus.mobile:
        return '移动网络';
      case NetworkStatus.ethernet:
        return '有线网络';
      case NetworkStatus.none:
        return '无网络连接';
      case NetworkStatus.unknown:
        return '未知状态';
    }
  }

  /// 获取网络状态图标
  /// 
  /// 返回对应的 Material Icons 图标名称
  /// 用于在 UI 中显示图标
  String getNetworkStatusIcon(NetworkStatus status) {
    switch (status) {
      case NetworkStatus.wifi:
        return 'wifi';
      case NetworkStatus.mobile:
        return 'signal_cellular_alt';
      case NetworkStatus.ethernet:
        return 'settings_ethernet';
      case NetworkStatus.none:
        return 'wifi_off';
      case NetworkStatus.unknown:
        return 'help_outline';
    }
  }

  /// 释放资源
  /// 
  /// 当不再需要监听网络状态时，调用此方法释放资源
  /// 通常在应用退出或页面销毁时调用
  void dispose() {
    _networkStatusController.close();
  }
}
