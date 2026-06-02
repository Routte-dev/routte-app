import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';

class AuthController extends ChangeNotifier {
  AuthController() {
    _session = _client.auth.currentSession;
    _sub = _client.auth.onAuthStateChange.listen((event) {
      _session = event.session;
      notifyListeners();
    });
  }

  final _client = Supabase.instance.client;
  late final StreamSubscription<AuthState> _sub;
  Session? _session;
  bool _busy = false;
  String? _error;

  Session? get session => _session;
  User? get user => _session?.user;
  bool get isSignedIn => _session != null;
  bool get busy => _busy;
  String? get error => _error;

  Future<void> signInWithPassword(String email, String password) async {
    await _guard(() async {
      await _client.auth.signInWithPassword(email: email, password: password);
    });
  }

  Future<void> signUp(String email, String password) async {
    await _guard(() async {
      await _client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: SupabaseConfig.redirectUrl,
      );
    });
  }

  Future<void> resetPassword(String email) async {
    await _guard(() async {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: SupabaseConfig.redirectUrl,
      );
    });
  }

  Future<void> signInWithGoogle() async {
    await _guard(() async {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: SupabaseConfig.redirectUrl,
      );
    });
  }

  Future<void> signInWithApple() async {
    await _guard(() async {
      await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: SupabaseConfig.redirectUrl,
      );
    });
  }

  Future<void> signOut() async {
    await _guard(_client.auth.signOut);
  }

  Future<void> _guard(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
