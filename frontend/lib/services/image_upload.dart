import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

/// Gambar yang dipilih pengguna (sudah dibaca ke memori; aman untuk web & mobile).
class PickedImage {
  final Uint8List bytes;
  final String name;
  const PickedImage(this.bytes, this.name);

  MultipartFile toMultipart() => MultipartFile.fromBytes(
        bytes,
        filename: name.isEmpty ? 'upload.jpg' : name,
        contentType: MediaType.parse(_mimeFor(name)),
      );
}

String _mimeFor(String name) {
  final n = name.toLowerCase();
  if (n.endsWith('.png')) return 'image/png';
  if (n.endsWith('.webp')) return 'image/webp';
  if (n.endsWith('.gif')) return 'image/gif';
  return 'image/jpeg';
}
