import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:test_salt/data/models/request/login_request.dart';
import 'package:test_salt/data/models/response/login_response_model.dart';
import 'package:test_salt/data/models/response/user_response_model.dart';

class AuthRemoteDatasources {
  final Dio dio;

  AuthRemoteDatasources({Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://reqres.in/api',
              headers: {
                'Content-Type': 'application/json',
                'x-api-key': 'reqres-free-v1',
              },
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  Future<Either<String, TokenResponseModel>> login(
    LoginRequest loginRequest,
  ) async {
    try {
      final response = await dio.post('/login', data: loginRequest.toMap());

      return Right(TokenResponseModel.fromJson(json.encode(response.data)));
    } on DioException catch (e) {
      return Left(e.response?.data['error'] ?? e.message);
    }
  }

  Future<Either<String, UserResponseModel>> getUser({int? page}) async {
    try {
      final response = await dio.get('/users?page=$page');

      return Right(UserResponseModel.fromJson(json.encode(response.data)));
    } on DioException catch (e) {
      return Left(e.response?.data['error'] ?? e.message);
    }
  }
}
