import 'dart:ui';
import 'dart:typed_data';

class ImageUtils {
  /// Scans the image and converts a specific target color (or close to it)
  /// to fully transparent.
  ///
  /// [tolerance] is 0-255.
  static Future<Image> makeTransparent(
    Image src, {
    Color? targetColor,
    int tolerance = 10,
    bool autoDetectColor = false,
  }) async {
    final width = src.width;
    final height = src.height;

    // Get the pixels
    final ByteData? byteData = await src.toByteData(
      format: ImageByteFormat.rawRgba,
    );
    if (byteData == null) return src;

    final pixels = byteData.buffer.asUint8List();

    int rTarget = 0;
    int gTarget = 0;
    int bTarget = 0;

    if (autoDetectColor && pixels.length >= 4) {
      rTarget = pixels[0];
      gTarget = pixels[1];
      bTarget = pixels[2];
    } else if (targetColor != null) {
      rTarget = targetColor.r.toInt();
      gTarget = targetColor.g.toInt();
      bTarget = targetColor.b.toInt();
    } // else defaults to black (0,0,0) or handled reasonably

    // Fix for Float color values if using Color.r (0-1) vs bytes (0-255) in new Flutter/Dart versions?
    // Color.r is double 0.0-1.0 in recent Flutter. Color.red is int 0-255.
    // Let's use `red`, `green`, `blue` accessors if available or verify context.
    // In recent Flutter `Color.r` is double. The user's previous code used `targetColor.r * 255`.
    // We should allow for that logic.
    if (!autoDetectColor && targetColor != null) {
      // If the user passed a Color, we need to convert to 0-255.
      // Assuming standard Color object.
      // Safest is to use (color.r * 255).round() if it's double, or color.red if it's int.
      // Since previous code used `targetColor.r * 255`, we assume it's double.
      // But let's check if we can use `.red`, `.green`, `.blue` (int properties) which are standard on Color.
      // Actually, `Color` in `dart:ui` has `.red` (int).
      // Let's use that for safety.
      rTarget = targetColor.red;
      gTarget = targetColor.green;
      bTarget = targetColor.blue;
    }

    for (int i = 0; i < pixels.length; i += 4) {
      final r = pixels[i];
      final g = pixels[i + 1];
      final b = pixels[i + 2];
      // pixels[i+3] is alpha

      // Check distance
      if ((r - rTarget).abs() <= tolerance &&
          (g - gTarget).abs() <= tolerance &&
          (b - bTarget).abs() <= tolerance) {
        pixels[i] = 0; // Clear RGB
        pixels[i + 1] = 0;
        pixels[i + 2] = 0;
        pixels[i + 3] = 0; // Set Alpha to 0
      }
    }

    final ImageDescriptor descriptor = ImageDescriptor.raw(
      await ImmutableBuffer.fromUint8List(pixels),
      width: width,
      height: height,
      pixelFormat: PixelFormat.rgba8888,
    );

    final Codec codec = await descriptor.instantiateCodec();
    final FrameInfo frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  }
}
