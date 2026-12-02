import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

// Menyimpan foto profil user di folder dokumen aplikasi
class ProfilePhotoController extends ChangeNotifier {
  ProfilePhotoController._();
  static final ProfilePhotoController instance = ProfilePhotoController._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'profile_photo_file';
  final ImagePicker _picker = ImagePicker();

  String? _path;
  String? get path => _path;
  bool get hasPhoto => _path != null;

  // Dipanggil sekali di main()
  Future<void> init() async {
    try {
      final fileName = await _storage.read(key: _key);
      if (fileName == null || fileName.isEmpty) return;

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      if (await file.exists()) {
        _path = file.path;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Gagal memuat foto profil: $e');
    }
  }

  Future<void> pick(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return; // kalo user batal

    final dir = await getApplicationDocumentsDirectory();
    // nama file dibuat baru tiap ganti foto biar cache gambar tidak nyangkut
    final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(picked.path).copy('${dir.path}/$fileName');

    await _deleteFile(); // hapus foto lama
    _path = saved.path;
    await _storage.write(key: _key, value: fileName);
    notifyListeners();
  }

  Future<void> remove() async {
    await _deleteFile();
    _path = null;
    await _storage.delete(key: _key);
    notifyListeners();
  }

  // Dipanggil waktu logout 
  Future<void> reset() async {
    await _deleteFile();
    _path = null;
    notifyListeners();
  }

  Future<void> _deleteFile() async {
    if (_path == null) return;
    try {
      await File(_path!).delete();
    } catch (_) {}
  }
}