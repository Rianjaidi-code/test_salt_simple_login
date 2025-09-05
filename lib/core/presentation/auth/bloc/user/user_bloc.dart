// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:test_salt/data/datasources/auth_remote_datasources.dart';

import '../../../../../data/models/response/user_response_model.dart';

part 'user_bloc.freezed.dart';
part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  AuthRemoteDatasources authRemoteDatasources;
  bool _isFetching = false;

  UserBloc(this.authRemoteDatasources) : super(_Initial()) {
    on<_GetUser>((event, emit) async {
      if (_isFetching) {
        return;
      }

      _isFetching = true;

      // Jika halaman pertama, tampilkan spinner loading penuh
      if (event.page == 1) {
        emit(const UserState.loading());
      }

      final response = await authRemoteDatasources.getUser(page: event.page);

      response.fold(
        (error) {
          emit(UserState.error(error));
        },
        (data) {
          final newUser = data.data;
          final pageNow = data.page;
          final isLastPage = pageNow == data.totalPages;

          final currentItems = state.maybeWhen(
            success: (data, _, __) => data,
            orElse: () => <User>[],
          );

          final updateList = [
            ...currentItems,
            ...newUser!.where(
              (user) => !currentItems.any((existing) => existing.id == user.id),
            ),
          ];

          emit(UserState.success(updateList, pageNow!, isLastPage));

          debugPrint(
            '✅ Loaded: ${updateList.length} items | Page: $pageNow/${data.totalPages}',
          );
        },
      );
      _isFetching = false;
    });
  }
}
