import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../core/storage/offline_cache.dart';
import '../../core/constants/api_constants.dart';
import '../providers/user_provider.dart';

// Expose the current Firebase user state
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// AuthNotifier manages sign-in, sign-up, sign-out
final authProvider = NotifierProvider<AuthNotifier, AsyncValue<User?>>(AuthNotifier.new);

class AuthNotifier extends Notifier<AsyncValue<User?>> {
  @override
  AsyncValue<User?> build() {
    return const AsyncValue.data(null);
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      // Step 1: Sign in with Firebase
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Step 2: Exchange Firebase token for platform JWT (best effort)
      await _exchangeFirebaseToken(credential.user!);

      state = AsyncValue.data(credential.user);
    } on FirebaseAuthException catch (e) {
      // Report to backend for brute-force tracking — fail silently
      () async {
        try {
          final apiClient = ref.read(apiClientProvider);
          await apiClient.post(ApiConstants.reportFailedLogin, data: {
            'email': email,
            'reason': e.code,
          });
        } catch (_) {}
      }();
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
          message = 'Incorrect password. Please try again.';
          break;
        case 'invalid-credential':
          message = 'Invalid email or password.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          message = 'Too many failed attempts. Try again later.';
          break;
        default:
          message = e.message ?? 'Sign in failed. Please try again.';
      }
      state = AsyncValue.error(message, StackTrace.current);
      rethrow;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      rethrow;
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // On web — use popup instead of redirect
        final provider = GoogleAuthProvider();
        userCredential = await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        // On mobile — use google_sign_in package
        // ignore: depend_on_referenced_packages
        final googleSignIn = await _mobileGoogleSignIn();
        if (googleSignIn == null) {
          state = const AsyncValue.data(null);
          return;
        }
        userCredential = googleSignIn;
      }

      await _exchangeFirebaseToken(userCredential.user!);
      state = AsyncValue.data(userCredential.user);
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      rethrow;
    }
  }

  Future<UserCredential?> _mobileGoogleSignIn() async {
    try {
      // ignore: depend_on_referenced_packages
      final googleSignIn = GoogleSignIn();
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return null; // user cancelled
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (_) {
      return null;
    }
  }

  Future<void> signOut() async {
    // Clear auth state and cached data first so the router guard sees a
    // logged-out user as soon as the provider is invalidated.
    try { await FirebaseAuth.instance.signOut(); } catch (_) {}
    if (!kIsWeb) {
      try { await GoogleSignIn().signOut(); } catch (_) {}
    }
    await ref.read(tokenStorageProvider).clear();
    await OfflineCache.clear();
    ref.invalidate(currentUserProvider);
    state = const AsyncValue.data(null);
  }

  /// Called from the register screen after Firebase account creation.
  /// Sends fullName, departmentId, and academicLevel to the backend.
  Future<void> registerWithFirebase({
    required User firebaseUser,
    required String fullName,
    String? departmentId,
    String? academicLevel,
  }) async {
    try {
      final idToken = await firebaseUser.getIdToken();
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.post(
        ApiConstants.login,
        data: {
          'idToken': idToken,
          'fullName': fullName,
          if (departmentId != null) 'departmentId': departmentId,
          if (academicLevel != null) 'academicLevel': academicLevel,
        },
      );
      final tokenStorage = ref.read(tokenStorageProvider);
      await tokenStorage.saveAccessToken(response.data['data']['accessToken']);
      await tokenStorage.saveRefreshToken(response.data['data']['refreshToken']);
      // Clear cached profile so a re-login (or first login after register)
      // always fetches fresh data — mirrors the same clear in _exchangeFirebaseToken.
      await OfflineCache.remove('profile');
      // FCM is initialized by the authStateProvider listener in app.dart
      // Refresh user profile so router guard picks it up
      ref.invalidate(currentUserProvider);
      state = AsyncValue.data(firebaseUser);
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      rethrow;
    }
  }

  /// Exchanges Firebase ID token for platform JWT.
  /// Fails silently if backend is unavailable — Firebase auth still works.
  Future<void> _exchangeFirebaseToken(User firebaseUser) async {
    try {
      final idToken = await firebaseUser.getIdToken();
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.post(
        ApiConstants.login,
        data: {'idToken': idToken},
      );
      final tokenStorage = ref.read(tokenStorageProvider);
      await tokenStorage.saveAccessToken(response.data['data']['accessToken']);
      await tokenStorage.saveRefreshToken(response.data['data']['refreshToken']);
      // Clear the cached profile so the next read fetches fresh data for this
      // user — prevents a stale profile (e.g. wrong department) being shown
      // when switching accounts or logging in after a previous session.
      await OfflineCache.remove('profile');
      // FCM is initialized by the authStateProvider listener in app.dart
      // Refresh user profile so router guard picks it up
      ref.invalidate(currentUserProvider);
    } catch (e) {
      // Backend unavailable — Firebase auth succeeded but platform JWT not stored
      // ignore: avoid_print
      print('Backend token exchange failed: $e');
    }
  }
}
