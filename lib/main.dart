import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_salt/core/presentation/auth/bloc/login/login_bloc.dart';
import 'package:test_salt/core/presentation/auth/bloc/user/user_bloc.dart';
import 'package:test_salt/core/presentation/auth/pages/login_page.dart';
import 'package:test_salt/data/datasources/auth_remote_datasources.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LoginBloc(AuthRemoteDatasources())),
        BlocProvider(create: (context) => UserBloc(AuthRemoteDatasources())),
      ],
      child: MaterialApp(
        home: LoginPage(),
      ),
    );
  }
}
