import 'dart:convert';
import 'dart:math';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// Recorta la imagen a un cuadrado central, la reduce a 256x256 y la comprime
/// como JPEG, devolviéndola en base64 listo para guardar en Firestore.
///
/// El resultado pesa típicamente 15-25 KB, muy por debajo del límite de 1 MB
/// por documento de Firestore.
Future<String?> imagenABase64(XFile file) async {
  final bytes = await file.readAsBytes();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;

  // Respeta la orientación EXIF (fotos de cámara).
  final baked = img.bakeOrientation(decoded);

  // Recorte cuadrado centrado.
  final lado = min(baked.width, baked.height);
  final cropped = img.copyCrop(
    baked,
    x: (baked.width - lado) ~/ 2,
    y: (baked.height - lado) ~/ 2,
    width: lado,
    height: lado,
  );

  final resized = img.copyResize(cropped, width: 256, height: 256);
  final jpg = img.encodeJpg(resized, quality: 80);
  return base64Encode(jpg);
}
