import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:my_app/services/permission_service.dart';
import 'package:my_app/core/utils/logger.dart';

/// 图片服务
/// 
/// 这个类用于处理图片相关的操作，包括：
/// 1. 从相册选择图片
/// 2. 使用相机拍照
/// 3. 图片保存和压缩
/// 
/// Flutter 图片处理流程：
/// 1. 请求相册/相机权限
/// 2. 使用 ImagePicker 选择或拍摄图片
/// 3. 获取图片文件（XFile 类型）
/// 4. 可以读取图片字节、保存到本地、压缩等
/// 
/// 使用示例：
/// ```dart
/// final imageService = ImageService();
/// 
/// // 从相册选择图片
/// final image = await imageService.pickImageFromGallery();
/// if (image != null) {
///   print('图片路径: ${image.path}');
/// }
/// 
/// // 拍照
/// final photo = await imageService.takePhoto();
/// if (photo != null) {
///   print('照片路径: ${photo.path}');
/// }
/// ```
class ImageService {
  // 单例模式
  static final ImageService _instance = ImageService._();
  factory ImageService() => _instance;
  ImageService._();

  final PermissionService _permissionService = PermissionService();
  final ImagePicker _imagePicker = ImagePicker();

  /// 从相册选择图片
  /// 
  /// 这个方法会打开系统的相册选择器，让用户选择一张图片
  /// 
  /// 参数说明：
  /// - imageQuality: 图片质量（0-100）
  ///   100 表示最高质量（文件最大）
  ///   50 表示中等质量（文件大小适中）
  ///   1 表示最低质量（文件最小）
  ///   注意：这个参数只对 JPEG 格式有效
  /// 
  /// 返回 XFile 对象，包含：
  /// - path: 图片文件路径
  /// - name: 图片文件名
  /// - size: 图片文件大小（字节）
  /// - mimeType: 图片 MIME 类型（如 image/jpeg）
  /// 
  /// 如果用户取消选择或发生错误，返回 null
  Future<XFile?> pickImageFromGallery({int imageQuality = 100}) async {
    try {
      // 步骤1: 请求相册权限
      final hasPermission = await _permissionService.requestPhotoPermission();
      if (!hasPermission) {
        AppLogger.w('没有相册权限，无法选择图片');
        return null;
      }

      // 步骤2: 打开相册选择器
      // ImageSource.gallery 表示从相册选择
      // ImageSource.camera 表示使用相机拍照
      AppLogger.i('打开相册选择器...');
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: imageQuality,
        // maxWidth 和 maxHeight 可以限制图片尺寸，减少内存占用
        // 如果不设置，会使用原始尺寸
        // maxWidth: 1920,
        // maxHeight: 1080,
      );

      if (image != null) {
        AppLogger.i('图片选择成功: ${image.path}');
        AppLogger.i('图片大小: ${(await image.length()) / 1024 / 1024} MB');
      } else {
        AppLogger.i('用户取消了图片选择');
      }

      return image;
    } catch (e) {
      AppLogger.e('选择图片失败', e);
      return null;
    }
  }

  /// 从相册选择多张图片
  /// 
  /// 允许用户一次选择多张图片
  /// 
  /// 返回 List<XFile>，包含所有选中的图片
  Future<List<XFile>> pickMultipleImagesFromGallery({
    int imageQuality = 100,
    int? maxImages,
  }) async {
    try {
      // 请求相册权限
      final hasPermission = await _permissionService.requestPhotoPermission();
      if (!hasPermission) {
        AppLogger.w('没有相册权限');
        return [];
      }

      // 使用 pickMultiImage 选择多张图片
      AppLogger.i('打开相册选择器（多选）...');
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: imageQuality,
      );

      // 如果设置了最大数量，只取前 N 张
      if (maxImages != null && images.length > maxImages) {
        AppLogger.w('选择了 ${images.length} 张图片，只保留前 $maxImages 张');
        return images.take(maxImages).toList();
      }

      AppLogger.i('成功选择 ${images.length} 张图片');
      return images;
    } catch (e) {
      AppLogger.e('选择多张图片失败', e);
      return [];
    }
  }

  /// 使用相机拍照
  /// 
  /// 这个方法会打开设备的相机应用，让用户拍照
  /// 
  /// 参数说明：
  /// - imageQuality: 图片质量（0-100）
  /// 
  /// 返回 XFile 对象，如果用户取消拍照或发生错误，返回 null
  /// 
  /// 注意：
  /// - 需要相机权限
  /// - 某些设备可能没有相机，需要先检查
  /// - 拍照后的图片通常保存在临时目录
  Future<XFile?> takePhoto({int imageQuality = 100}) async {
    try {
      // 步骤1: 请求相机权限
      final hasPermission = await _permissionService.requestCameraPermission();
      if (!hasPermission) {
        AppLogger.w('没有相机权限，无法拍照');
        return null;
      }

      // 步骤2: 检查设备是否有相机
      // 虽然大多数手机都有相机，但为了健壮性，最好检查一下
      // ImagePicker 会自动处理，但我们可以提前检查

      // 步骤3: 打开相机
      AppLogger.i('打开相机...');
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: imageQuality,
        // preferredCameraDevice 可以指定使用前置或后置摄像头
        // preferredCameraDevice: CameraDevice.front,
      );

      if (photo != null) {
        AppLogger.i('拍照成功: ${photo.path}');
        AppLogger.i('照片大小: ${(await photo.length()) / 1024 / 1024} MB');
      } else {
        AppLogger.i('用户取消了拍照');
      }

      return photo;
    } catch (e) {
      AppLogger.e('拍照失败', e);
      return null;
    }
  }

  /// 保存图片到应用目录
  /// 
  /// 将图片保存到应用的文档目录，这样即使应用卸载，图片也会保留
  /// 
  /// 参数：
  /// - imageFile: 要保存的图片文件（XFile）
  /// - fileName: 保存的文件名（可选，不提供则使用原文件名）
  /// 
  /// 返回：保存后的文件路径，失败返回 null
  Future<String?> saveImageToAppDirectory(
    XFile imageFile, {
    String? fileName,
  }) async {
    try {
      // 获取应用文档目录
      // getApplicationDocumentsDirectory() 返回应用的私有文档目录
      // 这个目录只有当前应用可以访问，用户无法直接访问
      final directory = await getApplicationDocumentsDirectory();
      
      // 确定文件名
      final name = fileName ?? imageFile.name;
      final filePath = '${directory.path}/$name';

      // 读取图片字节
      final bytes = await imageFile.readAsBytes();

      // 创建文件并写入
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      AppLogger.i('图片保存成功: $filePath');
      return filePath;
    } catch (e) {
      AppLogger.e('保存图片失败', e);
      return null;
    }
  }

  /// 保存图片到相册（Android）或照片库（iOS）
  /// 
  /// 将图片保存到系统的相册/照片库，用户可以在相册中看到
  /// 
  /// 注意：
  /// - Android: 需要存储权限
  /// - iOS: 需要相册权限
  /// 
  /// 这个方法需要使用 image_gallery_saver 或类似插件
  /// 这里只是示例，实际使用时需要添加相应依赖
  Future<bool> saveImageToGallery(XFile imageFile) async {
    try {
      // 注意：这个方法需要 image_gallery_saver 插件
      // 需要在 pubspec.yaml 中添加依赖：
      // image_gallery_saver: ^2.0.3
      // 
      // 然后可以这样使用：
      // final result = await ImageGallerySaver.saveFile(imageFile.path);
      // return result['isSuccess'] == true;

      AppLogger.w('保存图片到相册功能需要 image_gallery_saver 插件');
      return false;
    } catch (e) {
      AppLogger.e('保存图片到相册失败', e);
      return false;
    }
  }

  /// 压缩图片
  /// 
  /// 压缩图片可以减少文件大小，节省存储空间和网络流量
  /// 
  /// 参数：
  /// - imageFile: 要压缩的图片文件
  /// - quality: 压缩质量（0-100），数值越小压缩率越高
  /// - maxWidth: 最大宽度（像素），超过会缩放
  /// - maxHeight: 最大高度（像素），超过会缩放
  /// 
  /// 返回：压缩后的图片文件路径，失败返回 null
  /// 
  /// 注意：这个方法需要使用 flutter_image_compress 插件
  /// 这里只是示例，实际使用时需要添加相应依赖
  Future<String?> compressImage(
    XFile imageFile, {
    int quality = 85,
    int? maxWidth,
    int? maxHeight,
  }) async {
    try {
      // 注意：这个方法需要 flutter_image_compress 插件
      // 需要在 pubspec.yaml 中添加依赖：
      // flutter_image_compress: ^2.3.0
      // 
      // 然后可以这样使用：
      // final result = await FlutterImageCompress.compressAndGetFile(
      //   imageFile.path,
      //   '${imageFile.path}_compressed.jpg',
      //   quality: quality,
      //   minWidth: maxWidth,
      //   minHeight: maxHeight,
      // );
      // return result?.path;

      AppLogger.w('图片压缩功能需要 flutter_image_compress 插件');
      return null;
    } catch (e) {
      AppLogger.e('压缩图片失败', e);
      return null;
    }
  }

  /// 获取图片信息
  /// 
  /// 获取图片的基本信息，如大小、尺寸等
  /// 
  /// 返回 Map，包含：
  /// - path: 图片路径
  /// - size: 文件大小（字节）
  /// - name: 文件名
  /// - mimeType: MIME 类型
  Future<Map<String, dynamic>?> getImageInfo(XFile imageFile) async {
    try {
      final size = await imageFile.length();
      final name = imageFile.name;
      final mimeType = imageFile.mimeType;

      return {
        'path': imageFile.path,
        'size': size,
        'sizeMB': (size / 1024 / 1024).toStringAsFixed(2),
        'name': name,
        'mimeType': mimeType,
      };
    } catch (e) {
      AppLogger.e('获取图片信息失败', e);
      return null;
    }
  }

  /// 删除图片文件
  /// 
  /// 删除指定的图片文件
  Future<bool> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        AppLogger.i('图片删除成功: $imagePath');
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.e('删除图片失败', e);
      return false;
    }
  }
}
