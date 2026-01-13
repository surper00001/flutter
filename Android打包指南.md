# Android 应用打包指南

## 前置准备

### 1. 检查环境

```bash
# 检查 Flutter 环境
flutter doctor

# 确保 Android SDK 已正确配置
flutter doctor -v
```

### 2. 配置应用信息

#### 修改应用名称和包名

编辑 `android/app/build.gradle.kts`：

```kotlin
android {
    namespace = "com.example.my_app"  // 修改为你的包名
    compileSdk = 34
    
    defaultConfig {
        applicationId = "com.example.my_app"  // 应用 ID（包名）
        minSdk = 21
        targetSdk = 34
        versionCode = 1  // 版本号（每次发布递增）
        versionName = "1.0.0"  // 版本名称
    }
}
```

编辑 `android/app/src/main/AndroidManifest.xml`：

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:label="我的应用"  <!-- 应用显示名称 -->
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
```

## 生成签名密钥

### 1. 创建密钥库

```bash
# Windows (PowerShell)
keytool -genkey -v -keystore android/app/my-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias my-key-alias

# 会提示输入：
# - 密钥库密码
# - 密钥密码（可以与密钥库密码相同）
# - 姓名、组织等信息
```

### 2. 创建密钥配置文件

创建 `android/key.properties` 文件：

```properties
storePassword=你的密钥库密码
keyPassword=你的密钥密码
keyAlias=my-key-alias
storeFile=my-release-key.jks
```

**⚠️ 重要：不要将 `key.properties` 和 `.jks` 文件提交到 Git！**

## 配置签名

### 1. 修改 build.gradle.kts

编辑 `android/app/build.gradle.kts`，在文件开头添加：

```kotlin
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
```

在 `android` 块中添加签名配置：

```kotlin
android {
    // ... 其他配置
    
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

## 构建应用

### 1. 构建 APK（用于直接安装）

```bash
# Debug 版本（未签名，用于测试）
flutter build apk --debug

# Release 版本（已签名，用于发布）
flutter build apk --release

# 构建特定架构
flutter build apk --release --target-platform android-arm64
flutter build apk --release --target-platform android-arm,android-arm64,android-x64

# 构建 Split APK（按架构分开，体积更小）
flutter build apk --release --split-per-abi
```

### 2. 构建 AAB（用于 Google Play 发布）

```bash
# 构建 App Bundle（推荐用于 Google Play）
flutter build appbundle --release
```

### 3. 输出位置

- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

## 快速打包命令

### 一键打包脚本

创建 `build_android.ps1`（Windows PowerShell）：

```powershell
# 清理之前的构建
flutter clean

# 获取依赖
flutter pub get

# 构建 Release APK
flutter build apk --release

# 构建 App Bundle
# flutter build appbundle --release

Write-Host "构建完成！"
Write-Host "APK 位置: build/app/outputs/flutter-apk/app-release.apk"
```

## 优化建议

### 1. 减小 APK 体积

```bash
# 只构建特定架构
flutter build apk --release --target-platform android-arm64

# 或使用 Split APK
flutter build apk --release --split-per-abi
```

### 2. 启用代码混淆

在 `android/app/build.gradle.kts` 中：

```kotlin
buildTypes {
    release {
        minifyEnabled true
        shrinkResources true
        proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
    }
}
```

### 3. 移除未使用的资源

```bash
flutter build apk --release --shrink
```

## 测试安装

### 1. 通过 ADB 安装

```bash
# 连接设备后
flutter install

# 或直接安装 APK
adb install build/app/outputs/flutter-apk/app-release.apk
```

### 2. 检查应用信息

```bash
# 查看应用版本
adb shell dumpsys package com.example.my_app | grep versionName
```

## 发布到应用商店

### Google Play

1. 构建 AAB：`flutter build appbundle --release`
2. 登录 [Google Play Console](https://play.google.com/console)
3. 创建新应用
4. 上传 `app-release.aab` 文件
5. 填写应用信息、截图等
6. 提交审核

### 其他应用商店

- 使用 APK 文件
- 按照各商店要求上传

## 常见问题

### 1. 构建失败：找不到签名配置

- 检查 `key.properties` 文件是否存在
- 检查路径是否正确
- 确保密钥库文件在正确位置

### 2. 版本冲突

- 修改 `versionCode` 和 `versionName`
- `versionCode` 必须递增

### 3. 权限问题

- 检查 `AndroidManifest.xml` 中的权限配置
- 确保已添加必要的权限说明

### 4. 着色器编译错误（ShaderCompilerException）⚠️

**错误信息**：
```
Could not write file to E:\个人代码\Flutter\my_app\build\app\intermediates\flutter\debug\flutter_assets\shaders/stretch_effect.frag
Target debug_android_application failed: ShaderCompilerException
```

**原因**：
- 项目路径包含中文字符（如 `E:\个人代码\Flutter\my_app`）
- Flutter 的着色器编译器（impellerc）无法处理包含非 ASCII 字符的路径
- 即使设置了 `android.overridePathCheck=true`，也只能解决 Gradle 的路径检查，无法解决着色器编译器的问题

**解决方案**：

**方案一：移动项目到英文路径（强烈推荐）⭐**

1. 关闭所有相关程序（IDE、终端等）
2. 将项目移动到纯英文路径：
   ```powershell
   # 从
   E:\个人代码\Flutter\my_app
   
   # 移动到（例如）
   E:\Projects\Flutter\my_app
   # 或
   D:\Flutter\my_app
   ```
3. 在新路径重新打开项目
4. 运行 `flutter clean` 清理构建缓存
5. 运行 `flutter pub get` 获取依赖
6. 重新构建：`flutter build apk --debug`

**方案二：临时解决方案（不推荐）**

如果暂时无法移动项目，可以尝试：
1. 清理构建缓存：`flutter clean`
2. 删除 `build` 目录
3. 以管理员权限运行构建命令
4. 检查是否有杀毒软件或安全软件阻止文件写入

**注意**：方案二可能仍会失败，因为这是 impellerc 工具本身的限制。强烈建议使用方案一。

## 安全检查清单

- [ ] 已配置应用签名
- [ ] 已移除调试信息
- [ ] 已启用代码混淆
- [ ] 已测试 Release 版本
- [ ] 已检查权限配置
- [ ] 已更新版本号
- [ ] 已测试所有功能
- [ ] 已优化应用图标和启动画面


