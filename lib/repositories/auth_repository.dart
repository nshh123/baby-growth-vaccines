import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  final String uid;
  final String email;
  final String displayName;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        uid: json['uid'] as String,
        email: json['email'] as String,
        displayName: (json['displayName'] ?? 'Caregiver') as String,
      );
}

/// Handles Firebase Authentication with built-in support for the two
/// co-parent presentation demo accounts:
///   1) sam@gmail.com  / password123 (Sam Nshuti — Mother · Owner)
///   2) keza@gmail.com / password123 (Keza Diane — Father · Co-Parent)
class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  static const String _prefsSessionKey = 'babycare_active_user';
  static const String _prefsUsersKey = 'babycare_registered_accounts';

  bool liveFirebaseReady = false;

  final Map<String, String> _passwords = {
    'sam@gmail.com': 'password123',
    'keza@gmail.com': 'password123',
  };

  final Map<String, AppUser> _accounts = {
    'sam@gmail.com': const AppUser(
      uid: 'uid_sam_01',
      email: 'sam@gmail.com',
      displayName: 'Sam Nshuti',
    ),
    'keza@gmail.com': const AppUser(
      uid: 'uid_keza_02',
      email: 'keza@gmail.com',
      displayName: 'Keza Diane',
    ),
  };

  AppUser? _currentUser;
  final StreamController<AppUser?> _authController =
      StreamController<AppUser?>.broadcast();

  AppUser? get currentUser => _currentUser;

  Stream<AppUser?> get authStateChanges async* {
    yield _currentUser;
    yield* _authController.stream;
  }

  Future<void> initialize({required bool firebaseAvailable}) async {
    liveFirebaseReady = firebaseAvailable;
    final prefs = await SharedPreferences.getInstance();

    // Restore any locally registered presentation accounts
    final storedAccounts = prefs.getString(_prefsUsersKey);
    if (storedAccounts != null && storedAccounts.isNotEmpty) {
      try {
        final decoded = jsonDecode(storedAccounts) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          final map = entry.value as Map<String, dynamic>;
          _passwords[entry.key] = map['password'] as String;
          _accounts[entry.key] =
              AppUser.fromJson(map['user'] as Map<String, dynamic>);
        }
      } catch (_) {}
    }

    // Restore active session if previously signed in
    final savedUser = prefs.getString(_prefsSessionKey);
    if (savedUser != null && savedUser.isNotEmpty) {
      try {
        _currentUser =
            AppUser.fromJson(jsonDecode(savedUser) as Map<String, dynamic>);
      } catch (_) {}
    }
    _authController.add(_currentUser);
  }

  bool isDemoEmail(String email) {
    final clean = email.trim().toLowerCase();
    return clean == 'sam@gmail.com' || clean == 'keza@gmail.com';
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final clean = email.trim().toLowerCase();

    // Try live FirebaseAuth first when configured with real API keys and non-demo account
    if (liveFirebaseReady && !isDemoEmail(clean)) {
      try {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: clean,
          password: password,
        );
        final fbUser = cred.user!;
        final appUser = AppUser(
          uid: fbUser.uid,
          email: fbUser.email ?? clean,
          displayName: fbUser.displayName ?? clean.split('@').first,
        );
        await _persistSession(appUser);
        return appUser;
      } on FirebaseAuthException catch (e) {
        if (e.code != 'internal-error' &&
            !e.message.toString().contains('API key')) {
          rethrow;
        }
      } catch (_) {}
    }

    await Future.delayed(const Duration(milliseconds: 220));
    if (!_passwords.containsKey(clean)) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No user found for that email.',
      );
    }
    if (_passwords[clean] != password) {
      throw FirebaseAuthException(
        code: 'wrong-password',
        message: 'Wrong password provided.',
      );
    }

    final user = _accounts[clean]!;
    await _persistSession(user);
    return user;
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final clean = email.trim().toLowerCase();
    if (password.length < 6) {
      throw FirebaseAuthException(
        code: 'weak-password',
        message: 'Password should be at least 6 characters.',
      );
    }

    if (liveFirebaseReady && !_passwords.containsKey(clean)) {
      try {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: clean,
          password: password,
        );
        await cred.user?.updateDisplayName(name.trim());
        final fbUser = cred.user!;
        final appUser = AppUser(
          uid: fbUser.uid,
          email: clean,
          displayName: name.trim().isEmpty ? 'Caregiver' : name.trim(),
        );
        await _persistSession(appUser);
        return appUser;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use' || e.code == 'weak-password') {
          rethrow;
        }
      } catch (_) {}
    }

    await Future.delayed(const Duration(milliseconds: 250));
    if (_passwords.containsKey(clean)) {
      throw FirebaseAuthException(
        code: 'email-already-in-use',
        message: 'An account with this email already exists.',
      );
    }

    final user = AppUser(
      uid: 'uid_${DateTime.now().millisecondsSinceEpoch}',
      email: clean,
      displayName: name.trim().isEmpty ? 'Caregiver' : name.trim(),
    );
    _passwords[clean] = password;
    _accounts[clean] = user;

    final prefs = await SharedPreferences.getInstance();
    final mapToSave = <String, dynamic>{};
    for (final k in _accounts.keys) {
      if (!isDemoEmail(k)) {
        mapToSave[k] = {
          'password': _passwords[k],
          'user': _accounts[k]!.toJson(),
        };
      }
    }
    await prefs.setString(_prefsUsersKey, jsonEncode(mapToSave));
    await _persistSession(user);
    return user;
  }

  Future<void> signOut() async {
    if (liveFirebaseReady) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsSessionKey);
    _authController.add(null);
  }

  AppUser? findKnownUserByEmail(String email) =>
      _accounts[email.trim().toLowerCase()];

  Future<void> _persistSession(AppUser user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsSessionKey, jsonEncode(user.toJson()));
    _authController.add(user);
  }
}
