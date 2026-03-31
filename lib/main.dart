import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/user_repository_impl.dart';
import 'data/sources/local/user_local_datasource.dart';
import 'data/sources/remote/user_remote_datasource.dart';
import 'presentation/providers/user_provider.dart';
import 'presentation/screens/user_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserProvider(
        repository: UserRepositoryImpl(
          remoteDataSource: UserRemoteDataSource(),
          localDataSource: UserLocalDataSource(),
        ),
      )..fetchUsers(),
      child: MaterialApp(
        title: 'User Directory',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF),
            brightness: Brightness.light,
          ).copyWith(
            primary: const Color(0xFF6C63FF),
            secondary: const Color(0xFF03DAC6),
            surface: Colors.white,
            surfaceContainerLow: const Color(0xFFF4F3FF),
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF4F3FF),
          cardTheme: CardThemeData(
            elevation: 3,
            shadowColor: const Color(0xFF6C63FF).withValues(alpha: 0.18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Colors.white,
          ),
        ),
        home: const UserListScreen(),
      ),
    );
  }
}
