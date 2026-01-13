import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/services/permission_service.dart';
import 'package:my_app/services/location_service.dart';
import 'package:my_app/services/image_service.dart';
import 'package:my_app/services/network_service.dart';
import 'package:my_app/services/bluetooth_service.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_card.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_text.dart';
import 'package:my_app/core/utils/common_utils.dart';

// 导入 NetworkStatus 枚举
// NetworkStatus 现在定义在 network_service.dart 文件的顶层，可以直接导入使用

/// 权限功能演示页面
/// 
/// 这个页面展示了如何使用各种权限和功能：
/// 1. 定位功能 - 获取当前位置
/// 2. 照片功能 - 选择图片和拍照
/// 3. 网络检测 - 检测网络状态
/// 4. 蓝牙功能 - 扫描和连接蓝牙设备
/// 
/// 这个页面是学习 Flutter 权限和功能开发的绝佳示例
class PermissionsDemoScreen extends StatefulWidget {
  const PermissionsDemoScreen({super.key});

  @override
  State<PermissionsDemoScreen> createState() => _PermissionsDemoScreenState();
}

class _PermissionsDemoScreenState extends State<PermissionsDemoScreen> {
  // 服务实例
  final PermissionService _permissionService = PermissionService();
  final LocationService _locationService = LocationService();
  final ImageService _imageService = ImageService();
  final NetworkService _networkService = NetworkService();
  final BluetoothService _bluetoothService = BluetoothService();

  // 状态变量 - 用于存储和显示操作结果
  Position? _currentPosition; // 当前位置
  XFile? _selectedImage; // 选中的图片
  NetworkStatus _networkStatus = NetworkStatus.unknown; // 网络状态
  String _bluetoothStatus = '未检查'; // 蓝牙状态
  StreamSubscription<NetworkStatus>? _networkSubscription; // 网络监听订阅

  @override
  void initState() {
    super.initState();
    // initState 是 StatefulWidget 的生命周期方法
    // 在 Widget 创建时调用，只调用一次
    // 适合在这里初始化数据、订阅 Stream 等

    // 监听网络状态变化
    _networkSubscription = _networkService.onNetworkChange.listen((status) {
      setState(() {
        _networkStatus = status;
      });
    });

    // 获取初始网络状态
    _checkNetworkStatus();
  }

  @override
  void dispose() {
    // dispose 是 StatefulWidget 的生命周期方法
    // 在 Widget 销毁时调用
    // 必须在这里取消订阅、释放资源，避免内存泄漏

    // 取消网络监听
    _networkSubscription?.cancel();
    _networkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // build 方法是 Widget 的核心方法
    // Flutter 框架会调用这个方法来构建 UI
    // 每次 setState() 被调用时，build 方法会重新执行

    final isMobile = ResponsiveUtils.isMobile(context);

    return Scaffold(
      // Scaffold 是 Material Design 的页面骨架
      // 提供了 AppBar、Body、FloatingActionButton 等标准组件
      appBar: AppBar(
        title: const Text('权限功能演示'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(), // 返回上一页
        ),
      ),
      body: SingleChildScrollView(
        // SingleChildScrollView 使内容可以滚动
        // 当内容超出屏幕时，用户可以上下滑动查看
        padding: ResponsiveUtils.responsivePadding(
          context: context,
          mobilePadding: 16.0,
          tabletPadding: 24.0,
        ),
        child: Column(
          // Column 是垂直布局组件，子组件垂直排列
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 定位功能区域
            _buildLocationSection(),
            const SizedBox(height: 16),

            // 照片功能区域
            _buildImageSection(),
            const SizedBox(height: 16),

            // 网络检测区域
            _buildNetworkSection(),
            const SizedBox(height: 16),

            // 蓝牙功能区域
            _buildBluetoothSection(),
          ],
        ),
      ),
    );
  }

  /// 构建定位功能区域
  /// 
  /// 展示如何获取和使用定位功能
  Widget _buildLocationSection() {
    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Row(
            children: [
              Icon(Icons.location_on, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              ResponsiveSubtitleText('定位功能'),
            ],
          ),
          const SizedBox(height: 16),

          // 说明文字
          ResponsiveText(
            '点击按钮获取当前位置。需要位置权限。',
            mobileFontSize: 14.0,
            tabletFontSize: 14.0,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),

          // 获取位置按钮
          ElevatedButton.icon(
            onPressed: _getCurrentLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('获取当前位置'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),

          // 显示位置信息
          if (_currentPosition != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _buildLocationInfo(),
          ],
        ],
      ),
    );
  }

  /// 构建位置信息显示
  Widget _buildLocationInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveText(
          '位置信息',
          mobileFontSize: 16.0,
          tabletFontSize: 18.0,
          fontWeight: FontWeight.bold,
        ),
        const SizedBox(height: 12),
        _buildInfoRow('纬度', _currentPosition!.latitude.toStringAsFixed(6)),
        _buildInfoRow('经度', _currentPosition!.longitude.toStringAsFixed(6)),
        if (_currentPosition!.altitude > 0)
          _buildInfoRow('海拔', '${_currentPosition!.altitude.toStringAsFixed(2)} 米'),
        _buildInfoRow('精度', '${_currentPosition!.accuracy.toStringAsFixed(2)} 米'),
        if (_currentPosition!.speed > 0)
          _buildInfoRow('速度', '${(_currentPosition!.speed * 3.6).toStringAsFixed(2)} km/h'),
      ],
    );
  }

  /// 构建照片功能区域
  Widget _buildImageSection() {
    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.image, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              ResponsiveSubtitleText('照片功能'),
            ],
          ),
          const SizedBox(height: 16),
          ResponsiveText(
            '选择图片或拍照。需要相册/相机权限。',
            mobileFontSize: 14.0,
            tabletFontSize: 14.0,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),

          // 按钮行
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _pickImageFromGallery,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('选择图片'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('拍照'),
                ),
              ),
            ],
          ),

          // 显示选中的图片
          if (_selectedImage != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _buildImageInfo(),
          ],
        ],
      ),
    );
  }

  /// 构建图片信息显示
  Widget _buildImageInfo() {
    return FutureBuilder<Map<String, dynamic>?>(
      // FutureBuilder 用于异步构建 Widget
      // 当 Future 完成时，会自动重新构建
      future: _imageService.getImageInfo(_selectedImage!),
      builder: (context, snapshot) {
        // snapshot 包含 Future 的状态和数据
        if (snapshot.connectionState == ConnectionState.waiting) {
          // 数据加载中，显示加载指示器
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasData && snapshot.data != null) {
          final info = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResponsiveText(
                '图片信息',
                mobileFontSize: 16.0,
                tabletFontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 12),
              _buildInfoRow('文件名', info['name'] ?? '未知'),
              _buildInfoRow('大小', '${info['sizeMB']} MB'),
              _buildInfoRow('类型', info['mimeType'] ?? '未知'),
              const SizedBox(height: 12),
              // 显示图片预览
              // 注意：XFile.path 在移动端是文件路径，在 Web 上可能是数据 URL
              // 这里使用 Image.file 显示本地文件
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  // 导入 dart:io 的 File 类
                  File(_selectedImage!.path),
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // 如果图片加载失败，显示占位符
                    return const SizedBox(
                      width: double.infinity,
                      height: 200,
                      child: Center(child: Icon(Icons.image, size: 64)),
                    );
                  },
                ),
              ),
            ],
          );
        }

        return const Text('无法获取图片信息');
      },
    );
  }

  /// 构建网络检测区域
  Widget _buildNetworkSection() {
    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getNetworkIcon(),
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              ResponsiveSubtitleText('网络检测'),
            ],
          ),
          const SizedBox(height: 16),
          ResponsiveText(
            '当前网络状态会自动更新。',
            mobileFontSize: 14.0,
            tabletFontSize: 14.0,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),

          // 网络状态显示
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getNetworkStatusColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _getNetworkIcon(),
                  color: _getNetworkStatusColor(),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveText(
                        _networkService.getNetworkStatusText(_networkStatus),
                        mobileFontSize: 18.0,
                        tabletFontSize: 20.0,
                        fontWeight: FontWeight.bold,
                      ),
                      const SizedBox(height: 4),
                      ResponsiveText(
                        _getNetworkStatusDescription(),
                        mobileFontSize: 12.0,
                        tabletFontSize: 14.0,
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建蓝牙功能区域
  Widget _buildBluetoothSection() {
    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bluetooth, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              ResponsiveSubtitleText('蓝牙功能'),
            ],
          ),
          const SizedBox(height: 16),
          ResponsiveText(
            '检查蓝牙状态和扫描设备。需要蓝牙权限。',
            mobileFontSize: 14.0,
            tabletFontSize: 14.0,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),

          // 蓝牙状态显示
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ResponsiveText(
              _bluetoothStatus,
              mobileFontSize: 14.0,
              tabletFontSize: 16.0,
            ),
          ),
          const SizedBox(height: 16),

          // 按钮
          ElevatedButton.icon(
            onPressed: _checkBluetooth,
            icon: const Icon(Icons.bluetooth_searching),
            label: const Text('检查蓝牙状态'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建信息行（用于显示键值对）
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: ResponsiveText(
              '$label:',
              mobileFontSize: 14.0,
              tabletFontSize: 14.0,
              color: Colors.grey[600],
            ),
          ),
          Expanded(
            child: ResponsiveText(
              value,
              mobileFontSize: 14.0,
              tabletFontSize: 14.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ========== 事件处理方法 ==========

  /// 获取当前位置
  /// 
  /// 这个方法演示了如何获取设备的 GPS 位置
  /// 
  /// 流程：
  /// 1. 请求位置权限（如果还没有）
  /// 2. 检查定位服务是否开启
  /// 3. 获取当前位置
  /// 4. 更新 UI 显示位置信息
  Future<void> _getCurrentLocation() async {
    try {
      // 显示加载提示
      if (!mounted) return; // 检查 Widget 是否还在树中
      CommonUtils.showSnackBar(context, '正在获取位置...');

      // 调用定位服务获取位置
      final position = await _locationService.getCurrentPosition();

      if (position != null) {
        // setState 用于更新 Widget 的状态
        // 调用 setState 后，build 方法会重新执行，UI 会更新
        setState(() {
          _currentPosition = position;
        });

        if (!mounted) return;
        CommonUtils.showSuccess(context, '获取位置成功');
      } else {
        if (!mounted) return;
        CommonUtils.showError(context, '获取位置失败，请检查权限和定位服务');
      }
    } catch (e) {
      if (!mounted) return;
      CommonUtils.showError(context, '获取位置出错: $e');
    }
  }

  /// 从相册选择图片
  /// 
  /// 演示如何从相册选择图片
  Future<void> _pickImageFromGallery() async {
    try {
      // 调用图片服务选择图片
      final image = await _imageService.pickImageFromGallery();

      if (image != null) {
        setState(() {
          _selectedImage = image;
        });

        if (!mounted) return;
        CommonUtils.showSuccess(context, '图片选择成功');
      } else {
        if (!mounted) return;
        CommonUtils.showSnackBar(context, '未选择图片');
      }
    } catch (e) {
      if (!mounted) return;
      CommonUtils.showError(context, '选择图片失败: $e');
    }
  }

  /// 拍照
  /// 
  /// 演示如何使用相机拍照
  Future<void> _takePhoto() async {
    try {
      // 调用图片服务拍照
      final photo = await _imageService.takePhoto();

      if (photo != null) {
        setState(() {
          _selectedImage = photo;
        });

        if (!mounted) return;
        CommonUtils.showSuccess(context, '拍照成功');
      } else {
        if (!mounted) return;
        CommonUtils.showSnackBar(context, '未拍照');
      }
    } catch (e) {
      if (!mounted) return;
      CommonUtils.showError(context, '拍照失败: $e');
    }
  }

  /// 检查网络状态
  /// 
  /// 获取当前的网络连接状态
  Future<void> _checkNetworkStatus() async {
    final status = await _networkService.getNetworkStatus();
    setState(() {
      _networkStatus = status;
    });
  }

  /// 检查蓝牙状态
  /// 
  /// 演示如何检查蓝牙是否可用和开启
  Future<void> _checkBluetooth() async {
    try {
      if (!mounted) return;
      CommonUtils.showSnackBar(context, '正在检查蓝牙状态...');

      // 检查蓝牙是否可用
      final isAvailable = await _bluetoothService.isAvailable();
      if (!isAvailable) {
        setState(() {
          _bluetoothStatus = '设备不支持蓝牙';
        });
        if (!mounted) return;
        CommonUtils.showError(context, '设备不支持蓝牙');
        return;
      }

      // 检查蓝牙是否开启
      final isOn = await _bluetoothService.isOn();
      if (isOn) {
        setState(() {
          _bluetoothStatus = '蓝牙已开启，可以扫描设备';
        });
        if (!mounted) return;
        CommonUtils.showSuccess(context, '蓝牙已开启');
      } else {
        setState(() {
          _bluetoothStatus = '蓝牙未开启，请先开启蓝牙';
        });
        if (!mounted) return;
        CommonUtils.showError(context, '蓝牙未开启');
      }
    } catch (e) {
      setState(() {
        _bluetoothStatus = '检查蓝牙状态失败: $e';
      });
      if (!mounted) return;
      CommonUtils.showError(context, '检查蓝牙状态失败');
    }
  }

  // ========== 辅助方法 ==========

  /// 获取网络状态图标
  IconData _getNetworkIcon() {
    switch (_networkStatus) {
      case NetworkStatus.wifi:
        return Icons.wifi;
      case NetworkStatus.mobile:
        return Icons.signal_cellular_alt;
      case NetworkStatus.ethernet:
        return Icons.settings_ethernet;
      case NetworkStatus.none:
        return Icons.wifi_off;
      case NetworkStatus.unknown:
        return Icons.help_outline;
    }
  }

  /// 获取网络状态颜色
  Color _getNetworkStatusColor() {
    switch (_networkStatus) {
      case NetworkStatus.wifi:
        return Colors.green;
      case NetworkStatus.mobile:
        return Colors.blue;
      case NetworkStatus.ethernet:
        return Colors.orange;
      case NetworkStatus.none:
        return Colors.red;
      case NetworkStatus.unknown:
        return Colors.grey;
    }
  }

  /// 获取网络状态描述
  String _getNetworkStatusDescription() {
    switch (_networkStatus) {
      case NetworkStatus.wifi:
        return 'WiFi 网络连接正常，可以下载大文件';
      case NetworkStatus.mobile:
        return '移动网络连接，请注意流量消耗';
      case NetworkStatus.ethernet:
        return '有线网络连接';
      case NetworkStatus.none:
        return '无网络连接，请检查网络设置';
      case NetworkStatus.unknown:
        return '网络状态未知';
    }
  }
}
