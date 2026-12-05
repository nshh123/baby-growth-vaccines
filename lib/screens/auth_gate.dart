import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/auth_repository.dart';
import '../repositories/baby_repository.dart';
import '../repositories/photo_repository.dart';
import '../state/baby_state.dart';
import 'home_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: AuthRepository.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData &&
            AuthRepository.instance.currentUser == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data ?? AuthRepository.instance.currentUser;
        if (user == null) {
          return const LoginScreen();
        }

        // Signed in: one reactive Brain (BabyState) given both repositories.
        return ChangeNotifierProvider<BabyState>(
          key: ValueKey(user.uid),
          create: (_) => BabyState(
            BabyRepository(user),
            PhotoRepository(),
          ),
          child: const HomeShell(),
        );
      },
    );
  }
}
