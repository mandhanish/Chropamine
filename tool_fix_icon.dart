import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final bytes = File('assets/logo.png').readAsBytesSync();
  final src = img.decodeImage(bytes);
  if (src == null) {
    print('Gagal membaca assets/logo.png');
    return;
  }

  // 1. Potong area kosong di pinggir logo agar ukurannya akurat
  final trimmed = img.trim(src);

  // 2. Buat kanvas kotak 1024x1024 transparan
  const int canvasSize = 1024;
  final canvas = img.Image(width: canvasSize, height: canvasSize, numChannels: 4);

  // 3. Ubah ukuran logo maksimal 60% dari kanvas (rasio asli tetap utuh, anti gepeng)
  const int maxLogoSize = 610;
  final img.Image resized = trimmed.width >= trimmed.height
      ? img.copyResize(trimmed, width: maxLogoSize, interpolation: img.Interpolation.cubic)
      : img.copyResize(trimmed, height: maxLogoSize, interpolation: img.Interpolation.cubic);

  // 4. Tempel tepat di tengah kanvas 1024x1024
  final int dstX = (canvasSize - resized.width) ~/ 2;
  final int dstY = (canvasSize - resized.height) ~/ 2;
  img.compositeImage(canvas, resized, dstX: dstX, dstY: dstY);

  File('assets/logo_icon_square.png').writeAsBytesSync(img.encodePng(canvas));
  print('Berhasil membuat assets/logo_icon_square.png!');
}