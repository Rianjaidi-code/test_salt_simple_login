part of 'user_bloc.dart';

@freezed
class UserState with _$UserState {
  const factory UserState.initial() = _Initial;
  const factory UserState.loading() = _Loading;
  const factory UserState.success(List<User> data, int currentPage, bool isLastPage) = _Success;
  const factory UserState.error(String message) = _Error;
}
