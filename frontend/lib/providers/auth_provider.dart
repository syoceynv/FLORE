import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/image_upload.dart';
import '../services/user_service.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();
  final UserService _users = UserService();

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Dipanggil saat aplikasi dibuka: pulihkan sesi dari token tersimpan.
  Future<void> init() async {
    await ApiClient.instance.loadToken();
    if (ApiClient.instance.token == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      _user = await _auth.me();
      _status = AuthStatus.authenticated;
    } on ApiException catch (e) {
      // 401 = token tidak valid -> keluar. Error jaringan -> tetap minta login ulang.
      if (e.statusCode == 401) await ApiClient.instance.clearToken();
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  /// Mengembalikan null jika sukses, atau pesan error.
  Future<String?> login(String email, String password) async {
    try {
      final r = await _auth.login(email.trim(), password);
      await ApiClient.instance.saveToken(r.token);
      _user = r.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final r = await _auth.register(name.trim(), email.trim(), password);
      await ApiClient.instance.saveToken(r.token);
      _user = r.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await ApiClient.instance.clearToken();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<String?> updateProfile({
    String? name,
    String? currentPassword,
    String? newPassword,
  }) async {
    try {
      _user = await _users.updateProfile(
        name: name,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> uploadPhoto(PickedImage image) async {
    try {
      _user = await _users.uploadPhoto(image);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> deletePhoto() async {
    try {
      _user = await _users.deletePhoto();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
