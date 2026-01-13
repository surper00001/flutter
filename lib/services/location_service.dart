import 'package:geolocator/geolocator.dart';
import 'package:my_app/services/permission_service.dart';
import 'package:my_app/core/utils/logger.dart';

/// 定位服务
/// 
/// 这个类用于获取设备的 GPS 位置信息
/// 
/// Flutter 定位原理：
/// 1. 首先需要请求位置权限（Android/iOS）
/// 2. 检查定位服务是否开启
/// 3. 获取当前位置（经纬度、海拔、精度等）
/// 4. 可以监听位置变化（用于导航、运动轨迹等场景）
/// 
/// 使用示例：
/// ```dart
/// final locationService = LocationService();
/// 
/// // 获取当前位置
/// final position = await locationService.getCurrentPosition();
/// if (position != null) {
///   print('纬度: ${position.latitude}');
///   print('经度: ${position.longitude}');
/// }
/// 
/// // 监听位置变化
/// locationService.getPositionStream().listen((position) {
///   print('位置更新: ${position.latitude}, ${position.longitude}');
/// });
/// ```
class LocationService {
  // 单例模式
  static final LocationService _instance = LocationService._();
  factory LocationService() => _instance;
  LocationService._();

  final PermissionService _permissionService = PermissionService();

  /// 获取当前位置
  /// 
  /// 这是最常用的定位方法，获取设备当前的 GPS 位置
  /// 
  /// 参数说明：
  /// - desiredAccuracy: 定位精度要求
  ///   - LocationAccuracy.lowest: 最低精度（约 3000 米）
  ///   - LocationAccuracy.low: 低精度（约 1000 米）
  ///   - LocationAccuracy.medium: 中等精度（约 100 米）
  ///   - LocationAccuracy.high: 高精度（约 10 米）
  ///   - LocationAccuracy.best: 最高精度（约 1 米，耗电量大）
  /// - timeLimit: 超时时间，如果在这个时间内无法获取位置则抛出异常
  /// 
  /// 返回 Position 对象，包含：
  /// - latitude: 纬度（-90 到 90）
  /// - longitude: 经度（-180 到 180）
  /// - altitude: 海拔高度（米）
  /// - accuracy: 精度（米）
  /// - speed: 速度（米/秒）
  /// - heading: 方向（0-360 度）
  /// - timestamp: 时间戳
  Future<Position?> getCurrentPosition({
    LocationAccuracy desiredAccuracy = LocationAccuracy.high,
    Duration? timeLimit,
  }) async {
    try {
      // 步骤1: 检查并请求位置权限
      final hasPermission = await _permissionService.requestLocationPermission();
      if (!hasPermission) {
        AppLogger.w('没有位置权限，无法获取位置');
        return null;
      }

      // 步骤2: 检查定位服务是否开启
      // Android 需要检查定位服务是否开启
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppLogger.w('定位服务未开启');
        // 可以提示用户去设置中开启定位服务
        // await Geolocator.openLocationSettings();
        return null;
      }

      // 步骤3: 检查位置权限状态
      // 即使请求了权限，也要再次检查状态
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // 权限被拒绝，再次请求
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          AppLogger.w('位置权限被拒绝');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // 权限被永久拒绝，需要打开设置页面
        AppLogger.w('位置权限被永久拒绝');
        await _permissionService.openSystemSettings();
        return null;
      }

      // 步骤4: 获取当前位置
      // Geolocator.getCurrentPosition() 是异步方法，会等待 GPS 定位完成
      // 在室内或信号不好的地方可能需要较长时间
      AppLogger.i('开始获取当前位置...');
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: desiredAccuracy,
        timeLimit: timeLimit,
      );

      AppLogger.i('获取位置成功: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      AppLogger.e('获取当前位置失败', e);
      return null;
    }
  }

  /// 监听位置变化
  /// 
  /// 返回一个 Stream，当位置发生变化时会发出新的 Position 对象
  /// 
  /// 使用场景：
  /// - 导航应用：实时更新位置
  /// - 运动轨迹：记录运动路径
  /// - 附近搜索：根据位置变化更新搜索结果
  /// 
  /// 参数说明：
  /// - desiredAccuracy: 定位精度
  /// - distanceFilter: 距离过滤器（米）
  ///   只有当位置变化超过这个距离时才会触发更新
  ///   例如设置为 10，表示移动超过 10 米才更新位置
  /// - timeInterval: 时间间隔（毫秒）
  ///   每隔多长时间检查一次位置
  /// 
  /// 注意：监听位置会持续消耗电量，使用完后记得取消监听
  Stream<Position> getPositionStream({
    LocationAccuracy desiredAccuracy = LocationAccuracy.high,
    int distanceFilter = 10,
    Duration? timeInterval,
  }) async* {
    try {
      // 检查权限和服务状态
      final hasPermission = await _permissionService.requestLocationPermission();
      if (!hasPermission) {
        AppLogger.w('没有位置权限');
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppLogger.w('定位服务未开启');
        return;
      }

      // 使用 getPositionStream 监听位置变化
      // yield* 用于将另一个 Stream 的所有事件转发到当前 Stream
      yield* Geolocator.getPositionStream(
        locationSettings: LocationSettings(
          accuracy: desiredAccuracy,
          distanceFilter: distanceFilter,
          timeLimit: timeInterval,
        ),
      );
    } catch (e) {
      AppLogger.e('监听位置变化失败', e);
    }
  }

  /// 计算两点之间的距离（米）
  /// 
  /// 使用 Haversine 公式计算地球表面两点间的距离
  /// 
  /// 参数：
  /// - startLatitude: 起点纬度
  /// - startLongitude: 起点经度
  /// - endLatitude: 终点纬度
  /// - endLongitude: 终点经度
  /// 
  /// 返回：距离（米）
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  /// 计算两点之间的方位角（度）
  /// 
  /// 方位角是指从起点指向终点的方向，范围 0-360 度
  /// 0 度表示正北，90 度表示正东，180 度表示正南，270 度表示正西
  double calculateBearing(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.bearingBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  /// 检查定位服务是否开启
  /// 
  /// Android: 检查系统的定位服务是否开启
  /// iOS: 检查定位服务是否可用
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      AppLogger.e('检查定位服务状态失败', e);
      return false;
    }
  }

  /// 打开定位设置页面
  /// 
  /// 当定位服务未开启时，可以调用此方法打开系统设置页面
  /// 让用户手动开启定位服务
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      AppLogger.e('打开定位设置失败', e);
      return false;
    }
  }

  /// 检查位置权限状态
  /// 
  /// 返回权限状态：
  /// - LocationPermission.denied: 未授予
  /// - LocationPermission.whileInUse: 仅在使用时允许
  /// - LocationPermission.always: 始终允许
  /// - LocationPermission.deniedForever: 永久拒绝
  Future<LocationPermission> checkPermission() async {
    try {
      return await Geolocator.checkPermission();
    } catch (e) {
      AppLogger.e('检查位置权限失败', e);
      return LocationPermission.denied;
    }
  }

  /// 获取最后一次已知位置
  /// 
  /// 这个方法会返回设备最后一次获取到的位置信息
  /// 如果设备从未获取过位置，则返回 null
  /// 
  /// 优点：速度快，不需要等待 GPS 定位
  /// 缺点：位置可能不准确（可能是很久以前的位置）
  /// 
  /// 适用场景：快速获取大概位置，不需要高精度
  Future<Position?> getLastKnownPosition() async {
    try {
      final hasPermission = await _permissionService.requestLocationPermission();
      if (!hasPermission) {
        return null;
      }

      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      AppLogger.e('获取最后已知位置失败', e);
      return null;
    }
  }
}
