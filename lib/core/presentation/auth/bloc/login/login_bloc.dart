// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:test_salt/data/datasources/auth_remote_datasources.dart';
import 'package:test_salt/data/models/response/login_response_model.dart';

import '../../../../../data/models/request/login_request.dart';

part 'login_bloc.freezed.dart';
part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  AuthRemoteDatasources authRemoteDatasources;
  LoginBloc(this.authRemoteDatasources) : super(_Initial()) {
    on<_Login>((event, emit) async {
      emit(_Loading());

      final result = await authRemoteDatasources.login(event.loginRequest);
      result.fold((l) => emit(_Error(l)), (r) => emit(_Success(r)));
    });
  }
}
