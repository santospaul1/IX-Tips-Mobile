import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/storage/local_storage.dart';
import '../models/token_model.dart';

class AuthService {
  final _api = ApiClient();

  Future<bool> login(String username, String password) async {
    try {
      final response = await _api.post(
        Endpoints.tokenObtain,
        data: {'username': username, 'password': password},
      );
      final token = TokenModel.fromJson(response.data);
      await LocalStorage.setString('access_token', token.access);
      await LocalStorage.setString('refresh_token', token.refresh);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() => LocalStorage.clearAuth();

  Future<bool> isLoggedIn() async {
    final token = await LocalStorage.getString('access_token');
    return token != null && token.isNotEmpty;
  }
}
