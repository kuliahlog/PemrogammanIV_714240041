import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'user.dart';

class DataService {
  static const _apiKey = String.fromEnvironment('REQRES_API_KEY');

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://reqres.in/api',
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_apiKey.isNotEmpty) 'x-api-key': _apiKey,
      },
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  bool get hasApiKey => _apiKey.isNotEmpty;

  Future<Map<String, dynamic>?> getUsers() {
    return _request(() => dio.get('/users'), 200, (data) {
      return data as Map<String, dynamic>;
    });
  }

  Future<UserCreate?> postUser(UserCreate user) {
    return _request(() => dio.post('/users', data: user.toMap()), 201, (data) {
      return UserCreate.fromJson(data as Map<String, dynamic>);
    });
  }

  Future<Map<String, dynamic>?> putUser(
    String idUser,
    String name,
    String job,
  ) {
    return _request(
      () => dio.put('/users/$idUser', data: {'name': name, 'job': job}),
      200,
      (data) {
        final user = data as Map<String, dynamic>;
        return {
          'name': user['name'],
          'job': user['job'],
          'updatedAt': user['updatedAt'],
        };
      },
    );
  }

  Future<String?> deleteUser(String idUser) {
    return _request(
      () => dio.delete('/users/$idUser'),
      204,
      (_) => 'Delete user success',
    );
  }

  Future<Iterable<User>?> getUserModel() {
    return _request(() => dio.get('/users'), 200, (data) {
      final json = data as Map<String, dynamic>;
      final users = json['data'] as List<dynamic>;
      return users
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  Future<T?> _request<T>(
    Future<Response<dynamic>> Function() send,
    int expectedStatus,
    T Function(dynamic data) read,
  ) async {
    try {
      final response = await send();
      final request = response.requestOptions;
      debugPrint('${request.method} ${request.path}: ${response.statusCode}');
      debugPrint('${response.data}');
      if (response.statusCode != expectedStatus) return null;
      return read(response.data);
    } on DioException catch (error) {
      final request = error.requestOptions;
      final status = error.response?.statusCode ?? error.type.name;
      debugPrint('${request.method} ${request.path}: $status');
      debugPrint('${error.response?.data}');
      return null;
    } catch (error) {
      debugPrint('Gagal membaca respons ReqRes: $error');
      return null;
    }
  }

  void close() => dio.close(force: true);
}
