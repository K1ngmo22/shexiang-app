import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// 图片处理服务类
class ImageService {
  final ImagePicker _picker = ImagePicker();

  /// 从相机拍照
  Future<File?> takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo == null) return null;
      return File(photo.path);
    } catch (e) {
      print('拍照错误: $e');
      return null;
    }
  }

  /// 从图库选择图片
  Future<File?> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null) return null;
      return File(image.path);
    } catch (e) {
      print('选择图片错误: $e');
      return null;
    }
  }

  /// 颜色矫正 - 白平衡调整
  Future<File?> colorCorrection(File imageFile, {
    double brightness = 1.0,  // 亮度 0.0-2.0
    double contrast = 1.0,    // 对比度 0.0-2.0
    double saturation = 1.0,  // 饱和度 0.0-2.0
  }) async {
    try {
      // 读取图片
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) return null;

      // 调整亮度
      if (brightness != 1.0) {
        image = img.adjustColor(
          image,
          brightness: brightness,
        );
      }

      // 调整对比度
      if (contrast != 1.0) {
        image = img.adjustColor(
          image,
          contrast: contrast,
        );
      }

      // 调整饱和度
      if (saturation != 1.0) {
        image = img.adjustColor(
          image,
          saturation: saturation,
        );
      }

      // 保存处理后的图片
      final correctedBytes = img.encodeJpg(image, quality: 85);
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        path.join(tempDir.path, 'corrected_${DateTime.now().millisecondsSinceEpoch}.jpg'),
      );
      await tempFile.writeAsBytes(correctedBytes);

      return tempFile;
    } catch (e) {
      print('颜色矫正错误: $e');
      return null;
    }
  }

  /// 自动白平衡
  Future<File?> autoWhiteBalance(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) return null;

      // 简单的白平衡算法：灰度世界假设
      int rSum = 0, gSum = 0, bSum = 0;
      int pixelCount = image.width * image.height;

      // 计算各通道平均值
      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final pixel = image.getPixel(x, y);
          rSum += pixel.r.toInt();
          gSum += pixel.g.toInt();
          bSum += pixel.b.toInt();
        }
      }

      double rAvg = rSum / pixelCount;
      double gAvg = gSum / pixelCount;
      double bAvg = bSum / pixelCount;
      double grayAvg = (rAvg + gAvg + bAvg) / 3;

      // 计算调整系数
      double rScale = grayAvg / rAvg;
      double gScale = grayAvg / gAvg;
      double bScale = grayAvg / bAvg;

      // 应用白平衡
      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final pixel = image.getPixel(x, y);
          int newR = (pixel.r * rScale).clamp(0, 255).toInt();
          int newG = (pixel.g * gScale).clamp(0, 255).toInt();
          int newB = (pixel.b * bScale).clamp(0, 255).toInt();
          image.setPixelRgba(x, y, newR, newG, newB, pixel.a.toInt());
        }
      }

      // 保存处理后的图片
      final correctedBytes = img.encodeJpg(image, quality: 85);
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        path.join(tempDir.path, 'wb_${DateTime.now().millisecondsSinceEpoch}.jpg'),
      );
      await tempFile.writeAsBytes(correctedBytes);

      return tempFile;
    } catch (e) {
      print('自动白平衡错误: $e');
      return null;
    }
  }

  /// 保存图片到应用目录
  Future<String> saveImage(File imageFile, String recordId) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(path.join(appDir.path, 'images'));
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final fileName = '${recordId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(imagesDir.path, fileName);
      await imageFile.copy(savedPath);

      return savedPath;
    } catch (e) {
      print('保存图片错误: $e');
      rethrow;
    }
  }

  /// 删除图片文件
  Future<void> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('删除图片错误: $e');
    }
  }
}
