import 'package:flutter/material.dart';
import 'dart:io';
import '../services/image_service.dart';

/// 图片编辑页面 - 颜色矫正
class ImageEditorScreen extends StatefulWidget {
  final File imageFile;

  const ImageEditorScreen({
    super.key,
    required this.imageFile,
  });

  @override
  State<ImageEditorScreen> createState() => _ImageEditorScreenState();
}

class _ImageEditorScreenState extends State<ImageEditorScreen> {
  final _imageService = ImageService();
  late File _currentImage;
  File? _originalImage;
  
  double _brightness = 1.0;
  double _contrast = 1.0;
  double _saturation = 1.0;
  
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _currentImage = widget.imageFile;
    _originalImage = widget.imageFile;
  }

  Future<void> _applyColorCorrection() async {
    if (_originalImage == null) return;
    
    setState(() => _isProcessing = true);

    try {
      final correctedImage = await _imageService.colorCorrection(
        _originalImage!,
        brightness: _brightness,
        contrast: _contrast,
        saturation: _saturation,
      );

      if (correctedImage != null && mounted) {
        setState(() {
          _currentImage = correctedImage;
          _isProcessing = false;
        });
      } else {
        setState(() => _isProcessing = false);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('颜色矫正失败: $e')),
        );
      }
    }
  }

  Future<void> _autoWhiteBalance() async {
    if (_originalImage == null) return;
    
    setState(() => _isProcessing = true);

    try {
      final balancedImage = await _imageService.autoWhiteBalance(_originalImage!);

      if (balancedImage != null && mounted) {
        setState(() {
          _currentImage = balancedImage;
          _originalImage = balancedImage;
          _brightness = 1.0;
          _contrast = 1.0;
          _saturation = 1.0;
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('自动白平衡完成')),
        );
      } else {
        setState(() => _isProcessing = false);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('自动白平衡失败: $e')),
        );
      }
    }
  }

  void _resetValues() {
    setState(() {
      _brightness = 1.0;
      _contrast = 1.0;
      _saturation = 1.0;
      _currentImage = _originalImage ?? widget.imageFile;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图片编辑'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_fix_high),
            onPressed: _isProcessing ? null : _autoWhiteBalance,
            tooltip: '自动白平衡',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isProcessing ? null : _resetValues,
            tooltip: '重置',
          ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isProcessing
                ? null
                : () => Navigator.of(context).pop(_currentImage),
            tooltip: '完成',
          ),
        ],
      ),
      body: Column(
        children: [
          // 图片预览区域
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.black,
              child: Center(
                child: _isProcessing
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 16),
                          Text(
                            '处理中...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      )
                    : InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 4.0,
                        child: Image.file(
                          _currentImage,
                          fit: BoxFit.contain,
                        ),
                      ),
              ),
            ),
          ),
          
          // 控制面板
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.grey[100],
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '颜色调整',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    
                    // 亮度调节
                    _buildSlider(
                      label: '亮度',
                      value: _brightness,
                      min: 0.0,
                      max: 2.0,
                      icon: Icons.brightness_6,
                      onChanged: (value) {
                        setState(() => _brightness = value);
                      },
                    ),
                    
                    // 对比度调节
                    _buildSlider(
                      label: '对比度',
                      value: _contrast,
                      min: 0.0,
                      max: 2.0,
                      icon: Icons.contrast,
                      onChanged: (value) {
                        setState(() => _contrast = value);
                      },
                    ),
                    
                    // 饱和度调节
                    _buildSlider(
                      label: '饱和度',
                      value: _saturation,
                      min: 0.0,
                      max: 2.0,
                      icon: Icons.palette,
                      onChanged: (value) {
                        setState(() => _saturation = value);
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // 应用按钮
                    ElevatedButton.icon(
                      onPressed: _isProcessing ? null : _applyColorCorrection,
                      icon: const Icon(Icons.done),
                      label: const Text('应用调整'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required IconData icon,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[700]),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              value.toStringAsFixed(2),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: 100,
          onChanged: _isProcessing ? null : onChanged,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
