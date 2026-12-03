import 'package:dio/dio.dart';

import '../models/user_model.dart';
import 'api_client.dart';
import 'image_upload.dart';

class UserService {
  final ApiClient _api = ApiClient.instance;

  Future<UserModel> updateProfile({
    String? name,
    String? currentPassword,
    String? newPassword,
  }) =>
      _api.guard(() async {
        final body = <String, dynamic>{};
        if (name != null) body['name'] = name;
        if (newPassword != null && newPassword.isNotEmpty) {
          body['current_password'] = currentPassword ?? '';
          body['new_password'] = newPassword;
        }
        final res = await _api.dio.put('/users/me', data: body);
        return UserModel.fromJson(unwrapMap(res));
      });

  Future<UserModel> uploadPhoto(PickedImage image) => _api.guard(() async {
        final form = FormData();
        form.files.add(MapEntry('photo', image.toMultipart()));
        final res = await _api.dio.put('/users/me/photo', data: form);
        return UserModel.fromJson(unwrapMap(res));
      });

  Future<UserModel> deletePhoto() => _api.guard(() async {
        final res = await _api.dio.delete('/users/me/photo');
        return UserModel.fromJson(unwrapMap(res));
      });

  Future<List<CustomerSummary>> customers() => _api.guard(() async {
        final res = await _api.dio.get('/users');
        return unwrapList(res).map(CustomerSummary.fromJson).toList();
      });
}
