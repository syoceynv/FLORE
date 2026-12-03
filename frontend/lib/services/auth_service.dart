import '../models/user_model.dart';
import 'api_client.dart';

class AuthResult {
  final String token;
  final UserModel user;
  const AuthResult(this.token, this.user);
}

class AuthService {
  final ApiClient _api = ApiClient.instance;

  AuthResult _parse(Map<String, dynamic> data) => AuthResult(
        data['token'].toString(),
        UserModel.fromJson(Map<String, dynamic>.from(data['user'] as Map)),
      );

  Future<AuthResult> login(String email, String password) => _api.guard(() async {
        final res = await _api.dio
            .post('/auth/login', data: {'email': email, 'password': password});
        return _parse(unwrapMap(res));
      });

  Future<AuthResult> register(
    String name,
    String email,
    String password,
  ) =>
      _api.guard(() async {
        final body = <String, dynamic>{
          'name': name,
          'email': email,
          'password': password,
        };
        final res = await _api.dio.post('/auth/register', data: body);
        return _parse(unwrapMap(res));
      });

  Future<UserModel> me() => _api.guard(() async {
        final res = await _api.dio.get('/auth/me');
        return UserModel.fromJson(unwrapMap(res));
      });
}
