import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_with_native_auth/blocs/auth/auth_bloc.dart';
import 'package:bloc_with_native_auth/blocs/posts/posts_bloc.dart';
import 'package:bloc_with_native_auth/blocs/todo/todos_bloc.dart';
import 'package:bloc_with_native_auth/blocs/user/user_bloc.dart';
import 'package:bloc_with_native_auth/core/api_client.dart';
import 'package:bloc_with_native_auth/core/theme.dart';
import 'package:bloc_with_native_auth/repositories/auth_repository.dart';
import 'package:bloc_with_native_auth/repositories/post_repository.dart';
import 'package:bloc_with_native_auth/repositories/todo_repository.dart';
import 'package:bloc_with_native_auth/repositories/user_repository.dart';
import 'package:bloc_with_native_auth/views/auth_view.dart';
import 'package:bloc_with_native_auth/views/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    print('[$bloc] $transition');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stacktrace) {
    print('[ERROR - $bloc] => $error');
    super.onError(bloc, error, stacktrace);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  Bloc.observer = AppBlocObserver();

  await Hive.initFlutter();
  final todoBox = await Hive.openBox<Map>('todos');

  final api = ApiClient();
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => AuthRepository()),
        RepositoryProvider<PostRepository>(create: (_) => PostRepository(api)),
        RepositoryProvider<UserRepository>(create: (_) => UserRepository(api)),
        RepositoryProvider<TodoRepository>(
          create: (_) => TodoRepository(todoBox),
        ),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (ctx) => AuthBloc(ctx.read<AuthRepository>()),
        ),
        BlocProvider<PostsBloc>(
          create: (ctx) => PostsBloc(ctx.read<PostRepository>()),
        ),
        BlocProvider<UserBloc>(
          create: (ctx) => UserBloc(ctx.read<UserRepository>()),
        ),
        BlocProvider<TodosBloc>(
          create: (ctx) => TodosBloc(ctx.read<TodoRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Bloc Showcases',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const _RootGate(),
      ),
    );
  }
}

enum RelockStrategy { immediate, graceWindow }

class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> with WidgetsBindingObserver {
  static const _relockGrace = Duration(seconds: 8);

  RelockStrategy _strategy = RelockStrategy.immediate;
  Timer? _relockTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _relockTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isBackgroundish = state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive;

    if (_strategy == RelockStrategy.immediate) {
      if (isBackgroundish) _relockNow();
      return;
    }

    if (isBackgroundish) {
      _relockTimer?.cancel();
      _relockTimer = Timer(_relockGrace, _relockNow);
    } else if (state == AppLifecycleState.resumed) {
      _relockTimer?.cancel();
    }
  }

  void _relockNow() {
    if (!mounted) return;
    final authBloc = context.read<AuthBloc>();
    if (authBloc.state.status == AuthStatus.authenticated) {
      authBloc.add(AuthLoggedOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.authenticated:
            return HomeView(
              onLock: () => context.read<AuthBloc>().add(AuthLoggedOut()),
              relockStrategy: _strategy,
              onRelockStrategyChanged: (strategy) {
                _relockTimer?.cancel();
                setState(() => _strategy = strategy);
              },
            );
          case AuthStatus.unknown:
          case AuthStatus.locked:
          case AuthStatus.failed:
          case AuthStatus.unsupported:
            return AuthView(onAuthenticated: () {});
        }
      },
    );
  }
}
