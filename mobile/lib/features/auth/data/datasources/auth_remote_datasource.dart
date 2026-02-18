import 'package:dio/dio.dart';

import '../models/token_model.dart';
import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<TokenModel> login(String email, String password);
  Future<UserModel> register(String email, String password, String fullName);
  Future<UserModel> getMe();
  Future<TokenModel> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<TokenModel> login(String email, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return TokenModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserModel> register(String email, String password, String fullName) async {
    final response = await _dio.post(
      '/auth/register',
      data: {'email': email, 'password': password, 'full_name': fullName},
    );
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserModel> getMe() async {
    final response = await _dio.get('/auth/me');
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<TokenModel> refreshToken(String refreshToken) async {
    final response = await _dio.post(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return TokenModel.fromJson(response.data as Map<String, dynamic>);
  }
}
