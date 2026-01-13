# Flutter 项目脚手架

这是一个功能完善的 Flutter 项目脚手架，包含常用库和基础架构，提升开发效率。

## 功能特性

### ✅ 已集成的功能

- **状态管理**: Provider
- **网络请求**: Dio（含缓存、日志、错误处理）
- **路由导航**: GoRouter
- **本地存储**: SharedPreferences、SQLite、Hive
- **蓝牙功能**: FlutterBluePlus
- **文件操作**: FilePicker、权限管理
- **UI 组件**: 屏幕适配、图片缓存、SVG、骨架屏、下拉刷新
- **工具库**: 日志、设备信息、网络检测、国际化等

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── app.dart                  # 应用主组件
├── config/                   # 配置文件
│   ├── app_config.dart      # 应用配置
│   └── theme_config.dart    # 主题配置
├── core/                     # 核心功能
│   ├── network/            # 网络请求封装
│   ├── storage/            # 存储封装
│   ├── utils/              # 工具类
│   └── constants/          # 常量
├── data/                     # 数据层
│   ├── models/             # 数据模型
│   ├── repositories/       # 数据仓库
│   └── datasources/        # 数据源
├── presentation/             # 表现层
│   ├── providers/         # Provider
│   ├── screens/           # 页面
│   ├── widgets/           # 组件
│   └── routes/            # 路由配置
└── services/                # 服务层
    ├── bluetooth_service.dart
    ├── file_service.dart
    └── storage_service.dart
```

## 快速开始

### 1. 安装依赖

```bash
flutter pub get
```

### 2. 运行项目

```bash
flutter run
```

## 使用示例

### 网络请求

```dart
import 'package:my_app/core/network/api_client.dart';

final apiClient = ApiClient();

// GET 请求
final response = await apiClient.get('/api/users');

// POST 请求
final response = await apiClient.post('/api/login', data: {
  'username': 'user',
  'password': 'pass',
});

// 设置认证 Token
apiClient.setAuthToken('your_token');
```

### 状态管理

```dart
import 'package:provider/provider.dart';
import 'package:my_app/presentation/providers/app_provider.dart';

// 在 Widget 中使用
Consumer<AppProvider>(
  builder: (context, appProvider, child) {
    return Switch(
      value: appProvider.isDarkMode,
      onChanged: (_) => appProvider.toggleTheme(),
    );
  },
)
```

### 本地存储

```dart
import 'package:my_app/core/storage/storage_service.dart';

final storage = await StorageService.getInstance();

// 保存数据
await storage.setString('key', 'value');
await storage.setInt('count', 100);
await storage.setBool('isLogin', true);

// 读取数据
final value = storage.getString('key');
final count = storage.getInt('count');
final isLogin = storage.getBool('isLogin');
```

### 蓝牙功能

```dart
import 'package:my_app/services/bluetooth_service.dart';

final bluetooth = BluetoothService();
await bluetooth.init();

// 检查蓝牙状态
if (await bluetooth.isOn()) {
  // 开始扫描
  bluetooth.startScan().listen((results) {
    for (var result in results) {
      print('发现设备: ${result.device.name}');
    }
  });
}
```

### 文件选择

```dart
import 'package:my_app/services/file_service.dart';

final fileService = FileService();

// 选择文件
final result = await fileService.pickFile(
  type: FileType.image,
  allowedExtensions: ['jpg', 'png'],
);

if (result != null) {
  final file = result.files.first;
  print('选择的文件: ${file.name}');
}
```

### 路由导航

```dart
import 'package:go_router/go_router.dart';

// 跳转到设置页面
context.push('/settings');

// 返回上一页
context.pop();

// 替换当前页面
context.go('/home');
```

### 日志使用

```dart
import 'package:my_app/core/utils/logger.dart';

AppLogger.d('调试信息');
AppLogger.i('普通信息');
AppLogger.w('警告信息');
AppLogger.e('错误信息', error, stackTrace);
```

### 工具类

```dart
import 'package:my_app/core/utils/common_utils.dart';

// 显示提示消息
CommonUtils.showSuccess(context, '操作成功');
CommonUtils.showError(context, '操作失败');

// 格式化日期
final dateStr = CommonUtils.formatDate(DateTime.now());

// 格式化文件大小
final sizeStr = CommonUtils.formatFileSize(1024 * 1024); // "1.00 MB"

// 验证邮箱
final isValid = CommonUtils.isValidEmail('test@example.com');
```

## 配置说明

### 修改 API 地址

编辑 `lib/config/app_config.dart`:

```dart
static const String baseUrl = 'https://your-api.com';
```

### 修改主题

编辑 `lib/config/theme_config.dart`:

```dart
static const Color primaryColor = Color(0xFF2196F3);
```

## 权限配置

### Android

在 `android/app/src/main/AndroidManifest.xml` 中添加权限：

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.BLUETOOTH"/>
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

### iOS

在 `ios/Runner/Info.plist` 中添加权限说明：

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>需要蓝牙权限以连接设备</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>需要访问相册以选择图片</string>
```

## 开发建议

1. **代码规范**: 遵循 Flutter 官方代码规范
2. **注释**: 关键代码添加中文注释
3. **错误处理**: 使用 try-catch 处理异常
4. **日志**: 使用 AppLogger 记录关键操作
5. **测试**: 编写单元测试和集成测试

## 依赖库列表

主要依赖库请查看 `pubspec.yaml` 文件。

## 许可证

MIT License
