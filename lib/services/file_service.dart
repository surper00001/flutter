import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:permission_handler/permission_handler.dart';
import 'package:my_app/core/utils/logger.dart';

/// 文件服务
/// 
/// 这个类用于处理文件相关的操作，包括：
/// 1. 选择文件（从设备存储中选择）
/// 2. 保存文件到应用目录
/// 3. 读取和删除文件
/// 
/// Flutter 文件系统说明：
/// 1. 应用目录：
///    - 文档目录（Documents）：用于保存用户数据，应用卸载时可能保留
///    - 临时目录（Temporary）：用于临时文件，应用卸载时会被清除
///    - 缓存目录（Cache）：用于缓存数据，系统空间不足时可能被清除
/// 2. 外部存储：
///    - Android: 需要存储权限才能访问
///    - iOS: 使用相册或文件应用，通过系统选择器访问
/// 
/// 使用示例：
/// ```dart
/// final fileService = FileService();
/// 
/// // 选择文件
/// final result = await fileService.pickFile();
/// if (result != null) {
///   print('选择的文件: ${result.files.single.path}');
/// }
/// 
/// // 保存文件
/// final path = await fileService.saveFile(
///   fileName: 'test.txt',
///   bytes: [72, 101, 108, 108, 111], // "Hello" 的字节
/// );
/// ```
class FileService {
  // 单例模式
  static final FileService _instance = FileService._();
  factory FileService() => _instance;
  FileService._();
  
  /// 请求存储权限
  /// 
  /// 在访问设备存储之前，需要请求存储权限
  /// 
  /// Android 权限说明：
  /// - Android 10 及以下：需要 READ_EXTERNAL_STORAGE 和 WRITE_EXTERNAL_STORAGE
  /// - Android 11-12：需要 READ_EXTERNAL_STORAGE（写入权限被限制）
  /// - Android 13+：需要 READ_MEDIA_IMAGES、READ_MEDIA_VIDEO 等细分权限
  /// 
  /// iOS 权限说明：
  /// - iOS 使用沙盒机制，应用只能访问自己的目录
  /// - 访问相册需要 NSPhotoLibraryUsageDescription 权限
  /// 
  /// 返回 true 表示权限已授予，false 表示被拒绝
  Future<bool> requestStoragePermission() async {
    try {
      if (Platform.isAndroid) {
        // Android 请求存储权限
        final status = await Permission.storage.request();
        return status.isGranted;
      } else if (Platform.isIOS) {
        // iOS 请求相册权限（用于选择图片）
        final status = await Permission.photos.request();
        return status.isGranted;
      }
      // 其他平台（如桌面）不需要权限
      return true;
    } catch (e) {
      AppLogger.e('请求存储权限失败', e);
      return false;
    }
  }
  
  /// 选择文件
  /// 
  /// 打开系统文件选择器，让用户选择文件
  /// 
  /// 参数说明：
  /// - type: 文件类型
  ///   - FileType.any: 任何文件
  ///   - FileType.image: 只选择图片
  ///   - FileType.video: 只选择视频
  ///   - FileType.audio: 只选择音频
  ///   - FileType.custom: 自定义类型（需要指定 allowedExtensions）
  /// - allowedExtensions: 允许的文件扩展名列表（如 ['pdf', 'doc', 'docx']）
  ///   只在 type 为 FileType.custom 时有效
  /// - allowMultiple: 是否允许选择多个文件
  /// 
  /// 返回 FilePickerResult，包含：
  /// - files: 选中的文件列表（List<PlatformFile>）
  ///   - path: 文件路径
  ///   - name: 文件名
  ///   - size: 文件大小（字节）
  ///   - bytes: 文件内容（字节数组，可选）
  /// 
  /// 如果用户取消选择，返回 null
  /// 
  /// 使用示例：
  /// ```dart
  /// // 选择单个文件
  /// final result = await fileService.pickFile();
  /// if (result != null) {
  ///   final file = result.files.single;
  ///   print('文件名: ${file.name}');
  ///   print('文件大小: ${file.size} 字节');
  /// }
  /// 
  /// // 选择多个 PDF 文件
  /// final pdfs = await fileService.pickFile(
  ///   type: FileType.custom,
  ///   allowedExtensions: ['pdf'],
  ///   allowMultiple: true,
  /// );
  /// ```
  Future<FilePickerResult?> pickFile({
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    try {
      // 步骤1: 请求存储权限
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        AppLogger.w('没有存储权限');
        return null;
      }
      
      // 步骤2: 打开文件选择器
      // FilePicker.platform.pickFiles() 会打开系统原生的文件选择器
      // 不同平台的文件选择器界面可能不同，但功能相同
      return await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );
    } catch (e) {
      AppLogger.e('选择文件失败', e);
      return null;
    }
  }
  
  /// 选择多个文件
  /// 
  /// 允许用户一次选择多个文件
  /// 
  /// 参数：
  /// - type: 文件类型
  /// - allowedExtensions: 允许的扩展名
  /// 
  /// 返回：选中的文件列表（List<PlatformFile>）
  /// 
  /// 注意：如果用户取消选择，返回空列表
  Future<List<PlatformFile>?> pickMultipleFiles({
    FileType type = FileType.any,
    List<String>? allowedExtensions,
  }) async {
    try {
      // 调用 pickFile 方法，设置 allowMultiple 为 true
      final result = await pickFile(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: true,
      );
      
      // 返回文件列表
      return result?.files;
    } catch (e) {
      AppLogger.e('选择多个文件失败', e);
      return null;
    }
  }
  
  /// 保存文件到应用文档目录
  /// 
  /// 将数据保存为文件，存储在应用的私有文档目录
  /// 这个目录只有当前应用可以访问，其他应用无法访问
  /// 
  /// 参数：
  /// - fileName: 要保存的文件名（包含扩展名，如 'data.json'）
  /// - bytes: 要保存的数据（字节数组）
  /// 
  /// 返回：保存后的文件完整路径，失败返回 null
  /// 
  /// 使用场景：
  /// - 保存用户数据（设置、缓存等）
  /// - 保存下载的文件
  /// - 保存应用生成的文件
  /// 
  /// 使用示例：
  /// ```dart
  /// // 保存文本文件
  /// final text = 'Hello, Flutter!';
  /// final bytes = utf8.encode(text); // 将字符串转换为字节
  /// final path = await fileService.saveFile(
  ///   fileName: 'hello.txt',
  ///   bytes: bytes,
  /// );
  /// 
  /// // 保存 JSON 数据
  /// final json = jsonEncode({'name': 'Flutter', 'version': '3.0'});
  /// final jsonBytes = utf8.encode(json);
  /// await fileService.saveFile(
  ///   fileName: 'config.json',
  ///   bytes: jsonBytes,
  /// );
  /// ```
  Future<String?> saveFile({
    required String fileName,
    required List<int> bytes,
  }) async {
    try {
      // 步骤1: 获取应用文档目录
      // getApplicationDocumentsDirectory() 返回应用的私有文档目录
      // Android: /data/data/包名/app_flutter/
      // iOS: /var/mobile/Containers/Data/Application/应用ID/Documents/
      final directory = await path_provider.getApplicationDocumentsDirectory();
      
      // 步骤2: 构建文件路径
      // 使用路径拼接，确保路径正确
      final file = File('${directory.path}/$fileName');
      
      // 步骤3: 写入文件
      // writeAsBytes() 将字节数组写入文件
      // 如果文件已存在，会被覆盖
      await file.writeAsBytes(bytes);
      
      AppLogger.i('文件保存成功: ${file.path}');
      return file.path;
    } catch (e) {
      AppLogger.e('保存文件失败', e);
      return null;
    }
  }
  
  /// 读取文件
  /// 
  /// 从指定路径读取文件内容
  /// 
  /// 参数：
  /// - filePath: 文件的完整路径
  /// 
  /// 返回：文件内容的字节数组，如果文件不存在或读取失败返回 null
  /// 
  /// 使用示例：
  /// ```dart
  /// final bytes = await fileService.readFile('/path/to/file.txt');
  /// if (bytes != null) {
  ///   final text = utf8.decode(bytes); // 将字节转换为字符串
  ///   print('文件内容: $text');
  /// }
  /// ```
  Future<List<int>?> readFile(String filePath) async {
    try {
      // 创建 File 对象
      final file = File(filePath);
      
      // 检查文件是否存在
      if (await file.exists()) {
        // 读取文件内容为字节数组
        // readAsBytes() 是异步方法，适合读取大文件
        // 对于小文件，也可以使用 readAsString() 直接读取为字符串
        return await file.readAsBytes();
      }
      
      AppLogger.w('文件不存在: $filePath');
      return null;
    } catch (e) {
      AppLogger.e('读取文件失败', e);
      return null;
    }
  }
  
  /// 删除文件
  /// 
  /// 删除指定路径的文件
  /// 
  /// 参数：
  /// - filePath: 要删除的文件路径
  /// 
  /// 返回：true 表示删除成功，false 表示文件不存在或删除失败
  /// 
  /// 注意：删除操作不可恢复，请谨慎使用
  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      
      // 检查文件是否存在
      if (await file.exists()) {
        // 删除文件
        await file.delete();
        AppLogger.i('文件删除成功: $filePath');
        return true;
      }
      
      AppLogger.w('文件不存在: $filePath');
      return false;
    } catch (e) {
      AppLogger.e('删除文件失败', e);
      return false;
    }
  }
  
  /// 获取应用文档目录路径
  /// 
  /// 返回应用文档目录的完整路径
  /// 
  /// 文档目录用于保存用户数据，应用卸载时可能保留（取决于平台）
  /// 
  /// 使用场景：
  /// - 保存用户设置
  /// - 保存用户生成的内容
  /// - 保存需要持久化的数据
  /// 
  /// 注意：这个目录是应用私有的，其他应用无法访问
  Future<String> getDocumentsDirectory() async {
    // getApplicationDocumentsDirectory() 获取应用文档目录
    // 这个目录在应用安装时创建，应用卸载时可能被删除
    final directory = await path_provider.getApplicationDocumentsDirectory();
    return directory.path;
  }
  
  /// 获取临时目录路径
  /// 
  /// 返回应用临时目录的完整路径
  /// 
  /// 临时目录用于保存临时文件，系统可能会自动清理
  /// 
  /// 使用场景：
  /// - 下载临时文件
  /// - 缓存数据
  /// - 处理过程中的中间文件
  /// 
  /// 注意：
  /// - 临时文件可能被系统自动删除
  /// - 不要将重要数据保存在临时目录
  Future<String> getTemporaryDir() async {
    // getTemporaryDirectory() 获取临时目录
    // 这个目录用于保存临时文件，系统空间不足时可能被清理
    final directory = await path_provider.getTemporaryDirectory();
    return directory.path;
  }
  
  /// 检查文件是否存在
  /// 
  /// 检查指定路径的文件是否存在
  /// 
  /// 参数：
  /// - filePath: 文件路径
  /// 
  /// 返回：true 表示文件存在，false 表示不存在
  /// 
  /// 使用场景：
  /// - 在读取文件前检查文件是否存在
  /// - 在保存文件前检查是否已存在同名文件
  Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      // file.exists() 检查文件是否存在
      // 这是一个异步方法，因为需要访问文件系统
      return await file.exists();
    } catch (e) {
      AppLogger.e('检查文件存在失败', e);
      return false;
    }
  }
  
  /// 获取文件大小
  /// 
  /// 获取指定文件的大小（字节）
  /// 
  /// 参数：
  /// - filePath: 文件路径
  /// 
  /// 返回：文件大小（字节），如果文件不存在返回 null
  /// 
  /// 使用示例：
  /// ```dart
  /// final size = await fileService.getFileSize('/path/to/file.txt');
  /// if (size != null) {
  ///   print('文件大小: ${size / 1024} KB');
  /// }
  /// ```
  Future<int?> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      
      // 先检查文件是否存在
      if (await file.exists()) {
        // file.length() 获取文件大小（字节）
        return await file.length();
      }
      
      return null;
    } catch (e) {
      AppLogger.e('获取文件大小失败', e);
      return null;
    }
  }
}
