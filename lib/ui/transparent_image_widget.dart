import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TransparentImageWidget extends StatefulWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit? fit;

  const TransparentImageWidget({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit,
  });

  @override
  State<TransparentImageWidget> createState() => _TransparentImageWidgetState();
}

class _TransparentImageWidgetState extends State<TransparentImageWidget> {
  ui.Image? _image;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      // Load Asset Data
      final data = await rootBundle.load(widget.assetPath);
      final list = data.buffer.asUint8List();

      // Decode Image
      final buffer = await ui.ImmutableBuffer.fromUint8List(list);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final codec = await descriptor.instantiateCodec();
      final frame = await codec.getNextFrame();

      if (mounted) {
        setState(() {
          _image = frame.image;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading image: $e");
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _image == null) {
      return SizedBox(width: widget.width, height: widget.height);
    }

    return RawImage(
      image: _image,
      width: widget.width,
      height: widget.height,
      fit: widget.fit ?? BoxFit.contain,
    );
  }
}
