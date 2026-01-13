import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:my_app/core/utils/logger.dart';

/// 蓝牙服务
/// 
/// 这个类用于管理蓝牙设备的连接和数据传输
/// 
/// Flutter 蓝牙开发原理：
/// 1. 蓝牙分为两种角色：
///    - 中心设备（Central）：扫描和连接其他设备（通常是手机）
///    - 外设设备（Peripheral）：被其他设备连接（通常是蓝牙耳机、手环等）
/// 2. 蓝牙通信流程：
///    - 扫描设备 -> 连接设备 -> 发现服务 -> 读写特征值
/// 3. 蓝牙协议栈：
///    - 设备（Device）：蓝牙设备本身
///    - 服务（Service）：设备提供的功能服务
///    - 特征值（Characteristic）：具体的数据读写接口
/// 
/// 使用示例：
/// ```dart
/// final bluetoothService = BluetoothService();
/// 
/// // 检查蓝牙是否可用
/// if (await bluetoothService.isAvailable()) {
///   // 开始扫描设备
///   bluetoothService.startScan().listen((devices) {
///     for (var device in devices) {
///       print('发现设备: ${device.device.name}');
///     }
///   });
/// }
/// ```
class BluetoothService {
  // 单例模式：确保整个应用只有一个蓝牙服务实例
  // 这样可以避免多个蓝牙连接冲突
  static final BluetoothService _instance = BluetoothService._();
  factory BluetoothService() => _instance;
  BluetoothService._();
  
  /// 初始化蓝牙服务
  /// 
  /// 在应用启动时调用，用于初始化蓝牙相关的配置
  /// 虽然这个方法目前是空的，但保留它以便将来扩展
  Future<void> init() async {
    try {
      AppLogger.i('蓝牙服务初始化成功');
    } catch (e) {
      AppLogger.e('蓝牙服务初始化失败', e);
    }
  }
  
  /// 检查蓝牙是否可用
  /// 
  /// 检查设备是否支持蓝牙功能
  /// 某些设备（如模拟器）可能不支持蓝牙
  /// 
  /// 返回 true 表示设备支持蓝牙，false 表示不支持
  Future<bool> isAvailable() async {
    try {
      // FlutterBluePlus.isSupported 检查设备是否支持蓝牙
      return await FlutterBluePlus.isSupported;
    } catch (e) {
      AppLogger.e('检查蓝牙可用性失败', e);
      return false;
    }
  }
  
  /// 检查蓝牙是否开启
  /// 
  /// 检查设备的蓝牙功能是否已开启
  /// 即使设备支持蓝牙，也需要用户手动开启
  /// 
  /// 返回 true 表示蓝牙已开启，false 表示未开启
  /// 
  /// 注意：这个方法使用 Stream 获取蓝牙状态
  /// adapterState 是一个 Stream，会持续发出蓝牙状态变化
  /// .first 表示只获取第一个值（当前状态）
  Future<bool> isOn() async {
    try {
      // 获取蓝牙适配器的当前状态
      // BluetoothAdapterState 可能的值：
      // - on: 蓝牙已开启
      // - off: 蓝牙已关闭
      // - turningOn: 正在开启
      // - turningOff: 正在关闭
      // - unavailable: 不可用
      final adapterState = await FlutterBluePlus.adapterState.first;
      return adapterState == BluetoothAdapterState.on;
    } catch (e) {
      AppLogger.e('检查蓝牙状态失败', e);
      return false;
    }
  }
  
  /// 开启蓝牙（仅 Android）
  /// 
  /// 在 Android 上可以程序化开启蓝牙
  /// iOS 上需要用户手动在设置中开启
  /// 
  /// 注意：这个方法会弹出系统对话框请求用户确认
  Future<void> turnOn() async {
    try {
      await FlutterBluePlus.turnOn();
      AppLogger.i('蓝牙已开启');
    } catch (e) {
      AppLogger.e('开启蓝牙失败', e);
    }
  }
  
  /// 开始扫描蓝牙设备
  /// 
  /// 扫描附近的蓝牙设备，返回一个 Stream
  /// 当发现新设备时，Stream 会发出包含所有已发现设备的列表
  /// 
  /// 参数：
  /// - timeout: 扫描超时时间，超过这个时间自动停止扫描
  /// 
  /// 返回 Stream<List<ScanResult>>，包含扫描到的设备列表
  /// 
  /// 使用示例：
  /// ```dart
  /// final subscription = bluetoothService.startScan().listen((results) {
  ///   for (var result in results) {
  ///     print('设备: ${result.device.name}, 信号强度: ${result.rssi}');
  ///   }
  /// });
  /// 
  /// // 记得在不需要时取消监听和停止扫描
  /// await bluetoothService.stopScan();
  /// subscription.cancel();
  /// ```
  /// 
  /// 注意：
  /// - 扫描会消耗电量，使用完后记得停止
  /// - Android 12+ 需要位置权限才能扫描蓝牙设备
  /// - 扫描结果中的 rssi 表示信号强度（数值越大信号越强，单位是 dBm）
  Stream<List<ScanResult>> startScan({
    Duration? timeout,
  }) {
    try {
      // 开始扫描
      // timeout 参数设置扫描超时时间
      FlutterBluePlus.startScan(timeout: timeout);
      
      // 返回扫描结果 Stream
      // scanResults 会持续发出扫描到的设备列表
      // 每次发现新设备或设备列表更新时都会发出新值
      return FlutterBluePlus.scanResults;
    } catch (e) {
      AppLogger.e('开始扫描失败', e);
      return const Stream.empty();
    }
  }
  
  /// 停止扫描
  /// 
  /// 停止当前的蓝牙设备扫描
  /// 停止扫描可以节省电量
  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
      AppLogger.i('扫描已停止');
    } catch (e) {
      AppLogger.e('停止扫描失败', e);
    }
  }
  
  /// 连接蓝牙设备
  /// 
  /// 连接到指定的蓝牙设备
  /// 
  /// 参数：
  /// - device: 要连接的蓝牙设备（从扫描结果中获取）
  /// 
  /// 连接流程：
  /// 1. 建立物理连接
  /// 2. 配对设备（如果需要）
  /// 3. 建立数据传输通道
  /// 
  /// 注意：
  /// - 连接可能需要几秒钟时间
  /// - 某些设备需要配对密码
  /// - 连接失败会抛出异常
  Future<void> connect(BluetoothDevice device) async {
    try {
      // device.connect() 建立与设备的连接
      // 这是一个异步操作，会等待连接完成
      await device.connect();
      AppLogger.i('设备连接成功: ${device.platformName}');
    } catch (e) {
      AppLogger.e('设备连接失败', e);
      // 重新抛出异常，让调用者知道连接失败
      rethrow;
    }
  }
  
  /// 断开蓝牙设备连接
  /// 
  /// 断开与指定设备的连接
  /// 
  /// 参数：
  /// - device: 要断开的蓝牙设备
  /// 
  /// 注意：断开连接后，需要重新连接才能再次通信
  Future<void> disconnect(BluetoothDevice device) async {
    try {
      await device.disconnect();
      AppLogger.i('设备已断开: ${device.platformName}');
    } catch (e) {
      AppLogger.e('断开连接失败', e);
    }
  }
  
  /// 获取已连接的设备列表
  /// 
  /// 返回当前已连接的所有蓝牙设备
  /// 
  /// 使用场景：
  /// - 应用启动时检查已连接的设备
  /// - 显示当前连接的设备列表
  Future<List<BluetoothDevice>> getConnectedDevices() async {
    // FlutterBluePlus.connectedDevices 返回所有已连接的设备
    return await FlutterBluePlus.connectedDevices;
  }
  
  /// 发现设备的服务
  /// 
  /// 连接设备后，需要发现设备提供的服务
  /// 每个蓝牙设备可能提供多个服务（例如：电池服务、心率服务等）
  /// 
  /// 参数：
  /// - device: 已连接的蓝牙设备
  /// 
  /// 返回：设备提供的服务列表
  /// 
  /// 蓝牙服务结构：
  /// - 服务（Service）：设备的功能模块
  ///   - 特征值（Characteristic）：具体的数据接口
  ///     - 描述符（Descriptor）：特征的额外信息
  /// 
  /// 使用示例：
  /// ```dart
  /// final services = await bluetoothService.discoverServices(device);
  /// for (var service in services) {
  ///   print('服务 UUID: ${service.uuid}');
  ///   for (var characteristic in service.characteristics) {
  ///     print('特征值 UUID: ${characteristic.uuid}');
  ///   }
  /// }
  /// ```
  Future<List<BluetoothService>> discoverServices(BluetoothDevice device) async {
    try {
      // 发现设备的所有服务
      // 这个过程可能需要几秒钟
      final services = await device.discoverServices();
      
      // 转换为 List 类型返回
      return List<BluetoothService>.from(services);
    } catch (e) {
      AppLogger.e('发现服务失败', e);
      return <BluetoothService>[];
    }
  }
  
  /// 读取特征值
  /// 
  /// 从蓝牙设备的特征值中读取数据
  /// 
  /// 参数：
  /// - characteristic: 要读取的特征值（从服务中获取）
  /// 
  /// 返回：读取到的数据（字节数组）
  /// 
  /// 使用场景：
  /// - 读取传感器数据（心率、温度等）
  /// - 读取设备状态（电池电量、连接状态等）
  /// 
  /// 注意：
  /// - 特征值必须支持读取（read 属性为 true）
  /// - 读取是异步操作，可能需要等待
  Future<List<int>> readCharacteristic(BluetoothCharacteristic characteristic) async {
    try {
      // characteristic.read() 读取特征值的当前值
      // 返回 List<int>，即字节数组
      return await characteristic.read();
    } catch (e) {
      AppLogger.e('读取特征值失败', e);
      rethrow;
    }
  }
  
  /// 写入特征值
  /// 
  /// 向蓝牙设备的特征值写入数据
  /// 
  /// 参数：
  /// - characteristic: 要写入的特征值
  /// - value: 要写入的数据（字节数组）
  /// - withoutResponse: 是否不需要响应
  ///   - true: 写入后不等待设备响应（速度快，但不保证成功）
  ///   - false: 写入后等待设备响应（速度慢，但保证成功）
  /// 
  /// 使用场景：
  /// - 发送控制命令（开关、设置参数等）
  /// - 发送数据（文件传输、消息发送等）
  /// 
  /// 注意：
  /// - 特征值必须支持写入（write 或 writeWithoutResponse 属性为 true）
  /// - 写入的数据大小有限制（通常是 20 字节）
  /// - 如果数据较大，需要分多次写入
  Future<void> writeCharacteristic(
    BluetoothCharacteristic characteristic,
    List<int> value, {
    bool withoutResponse = false,
  }) async {
    try {
      // characteristic.write() 写入数据到特征值
      // withoutResponse 参数决定是否等待响应
      await characteristic.write(value, withoutResponse: withoutResponse);
      AppLogger.i('写入特征值成功');
    } catch (e) {
      AppLogger.e('写入特征值失败', e);
      rethrow;
    }
  }
}
