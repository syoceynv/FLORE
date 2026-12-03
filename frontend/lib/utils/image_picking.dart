import 'package:image_picker/image_picker.dart';

import '../services/image_upload.dart';

/// Pilih gambar dari galeri. Mengembalikan null jika dibatalkan.
Future<PickedImage?> pickImageFromGallery() async {
  final picker = ImagePicker();
  final file = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 85,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedImage(bytes, file.name);
}
