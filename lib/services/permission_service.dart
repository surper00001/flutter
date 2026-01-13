import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:my_app/core/utils/logger.dart' as app_logger;

/// 权限管理服务
/// 
/// 这个类用于统一管理应用所需的各种权限请求
/// Flutter 中权限分为两种：
/// 1. 声明式权限：在 AndroidManifest.xml 或 Info.plist 中声明
/// 2. 运行时权限：在代码中动态请求（Android 6.0+ 和 iOS）
/// 
/// 使用示例：
/// ```dart
/// final permissionService = PermissionService();
/// final hasPermission = await permissionService.requestLocationPermission();
/// if (hasPermission) {
///   // 可以使用定位功能
/// }
/// ```
class PermissionService {
  // 单例模式：确保整个应用只有一个权限服务实例
  static final PermissionService _instance = PermissionService._();
  factory PermissionService() => _instance;
  PermissionService._();

  /// 请求定位权限
  /// 
  /// 定位权限用于获取设备的 GPS 位置信息
  /// Android: ACCESS_FINE_LOCATION 或 ACCESS_COARSE_LOCATION
  /// iOS: NSLocationWhenInUseUsageDescription
  /// 
  /// 返回 true 表示权限已授予，false 表示被拒绝
  Future<bool> requestLocationPermission() async {
    try {
      // 检查当前权限状态
      PermissionStatus status;
      
      if (Platform.isAndroid) {
        // Android 需要请求位置权限
        // Android 10+ 需要同时请求前台和后台位置权限
        status = await Permission.location.request();
      } else if (Platform.isIOS) {
        // iOS 只需要请求位置权限
        status = await Permission.locationWhenInUse.request();
      } else {
        // 其他平台默认返回 true
        return true;
      }

      // 判断权限状态
      // isGranted: 用户已授予权限
      // isDenied: 用户拒绝权限，但可以再次请求
      // isPermanentlyDenied: 用户永久拒绝，需要打开设置页面
      if (status.isGranted) {
        app_logger.AppLogger.i('定位权限已授予');
        return true;
      } else if (status.isPermanentlyDenied) {
        // 权限被永久拒绝，提示用户去设置页面开启
        app_logger.AppLogger.w('定位权限被永久拒绝，需要手动开启');
        return false;
      } else {
        app_logger.AppLogger.w('定位权限被拒绝');
        return false;
      }
    } catch (e) {
      app_logger.AppLogger.e('请求定位权限失败', e);
      return false;
    }
  }

  /// 请求相机权限
  /// 
  /// 相机权限用于使用设备摄像头拍照
  /// Android: CAMERA
  /// iOS: NSCameraUsageDescription
  Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      
      if (status.isGranted) {
        app_logger.AppLogger.i('相机权限已授予');
        return true;
      } else if (status.isPermanentlyDenied) {
        app_logger.AppLogger.w('相机权限被永久拒绝');
        return false;
      } else {
        app_logger.AppLogger.w('相机权限被拒绝');
        return false;
      }
    } catch (e) {
      app_logger.AppLogger.e('请求相机权限失败', e);
      return false;
    }
  }

  /// 请求相册权限
  /// 
  /// 相册权限用于访问设备的照片库
  /// Android: READ_EXTERNAL_STORAGE 或 READ_MEDIA_IMAGES (Android 13+)
  /// iOS: NSPhotoLibraryUsageDescription
  Future<bool> requestPhotoPermission() async {
    try {
      PermissionStatus status;
      
      if (Platform.isAndroid) {
        // Android 13+ 使用新的媒体权限
        if (Platform.version.contains('33') || Platform.version.contains('34')) {
          status = await Permission.photos.request();
        } else {
          // Android 12 及以下使用存储权限
          status = await Permission.storage.request();
        }
      } else if (Platform.isIOS) {
        status = await Permission.photos.request();
      } else {
        return true;
      }

      if (status.isGranted) {
        app_logger.AppLogger.i('相册权限已授予');
        return true;
      } else if (status.isPermanentlyDenied) {
        app_logger.AppLogger.w('相册权限被永久拒绝');
        return false;
      } else {
        app_logger.AppLogger.w('相册权限被拒绝');
        return false;
      }
    } catch (e) {
      app_logger.AppLogger.e('请求相册权限失败', e);
      return false;
    }
  }

  /// 请求存储权限
  /// 
  /// 存储权限用于读写设备存储空间
  /// Android: READ_EXTERNAL_STORAGE, WRITE_EXTERNAL_STORAGE
  /// iOS: 不需要（使用沙盒机制）
  Future<bool> requestStoragePermission() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (status.isGranted) {
          app_logger.AppLogger.i('存储权限已授予');
          return true;
        }
        return false;
      } else if (Platform.isIOS) {
        // iOS 不需要存储权限，使用应用沙盒
        return true;
      }
      return true;
    } catch (e) {
      app_logger.AppLogger.e('请求存储权限失败', e);
      return false;
    }
  }

  /// 请求蓝牙权限
  /// 
  /// 蓝牙权限用于扫描和连接蓝牙设备
  /// Android 12+: BLUETOOTH_SCAN, BLUETOOTH_CONNECT
  /// iOS: NSBluetoothAlwaysUsageDescription
  Future<bool> requestBluetoothPermission() async {
    try {
      if (Platform.isAndroid) {
        // Android 12+ 需要新的蓝牙权限
        if (Platform.version.contains('31') || Platform.version.contains('33') || Platform.version.contains('34')) {
          // 请求蓝牙扫描和连接权限
          final scanStatus = await Permission.bluetoothScan.request();
          final connectStatus = await Permission.bluetoothConnect.request();
          
          if (scanStatus.isGranted && connectStatus.isGranted) {
            app_logger.AppLogger.i('蓝牙权限已授予');
            return true;
          }
          return false;
        } else {
          // Android 11 及以下只需要位置权限（蓝牙扫描需要位置权限）
          return await requestLocationPermission();
        }
      } else if (Platform.isIOS) {
        // iOS 蓝牙权限在 Info.plist 中声明即可
        return true;
      }
      return true;
    } catch (e) {
      app_logger.AppLogger.e('请求蓝牙权限失败', e);
      return false;
    }
  }

  /// 检查权限状态（不请求权限）
  /// 
  /// 用于在请求权限前检查当前权限状态
  /// 不会弹出权限请求对话框
  Future<bool> checkPermissionStatus(Permission permission) async {
    try {
      final status = await permission.status;
      return status.isGranted;
    } catch (e) {
      app_logger.AppLogger.e('检查权限状态失败', e);
      return false;
    }
  }

  /// 打开应用设置页面
  /// 
  /// 当权限被永久拒绝时，引导用户到系统设置页面手动开启
  /// 这是 Flutter 权限处理的标准流程
  /// 
  /// 注意：这里调用的是 permission_handler 包提供的 openAppSettings 函数
  /// 它会打开系统的应用设置页面，用户可以手动开启权限
  Future<bool> openSystemSettings() async {
    try {
      // 调用 permission_handler 包提供的 openAppSettings 函数
      // 这会打开系统的应用设置页面
      final opened = await openAppSettings();
      if (opened) {
        app_logger.AppLogger.i('已打开应用设置页面');
      }
      return opened;
    } catch (e) {
      app_logger.AppLogger.e('打开设置页面失败', e);
      return false;
    }
  }

  /// 请求多个权限
  /// 
  /// 一次性请求多个权限，提高用户体验
  /// 返回 Map，key 是权限类型，value 是是否授予
  Future<Map<Permission, bool>> requestMultiplePermissions(
    List<Permission> permissions,
  ) async {
    final Map<Permission, bool> results = {};
    
    try {
      // 使用 request() 方法批量请求权限
      final statuses = await permissions.request();
      
      // 遍历结果，记录每个权限的状态
      statuses.forEach((permission, status) {
        results[permission] = status.isGranted;
        if (status.isGranted) {
          app_logger.AppLogger.i('权限已授予: $permission');
        } else {
          app_logger.AppLogger.w('权限被拒绝: $permission');
        }
      });
      
      return results;
    } catch (e) {
      app_logger.AppLogger.e('请求多个权限失败', e);
      // 返回所有权限都为 false
      for (var permission in permissions) {
        results[permission] = false;
      }
      return results;
    }
  }
}
