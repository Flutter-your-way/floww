import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:floww/config/constants/app_api.dart';
import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/user_model.dart';
import 'package:floww/config/services/avatar_cache_service.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthCancelledException extends AuthException {
  AuthCancelledException(super.message);
}

class AccountPresence {
  const AccountPresence({
    required this.uid,
    required this.exists,
    required this.deletionRequested,
    required this.fromCache,
  });

  final String uid;
  final bool exists;
  final bool deletionRequested;
  final bool fromCache;
}

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  String? get currentUid => _auth.currentUser?.uid;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  GoogleSignIn get _googleSignIn => GoogleSignIn.instance;

  static Future<void>? _googleSignInSetup;

  static bool _googleSignInInitialized = false;

  static const String _introSeenKey = 'app_intro_seen';

  static const Set<String> _hiddenResetCodes = {
    'user-not-found',
    'user-disabled',
  };

  Future<bool> hasSeenIntro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_introSeenKey) ?? false;
  }

  Future<void> markIntroSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_introSeenKey, true);
  }

  Future<void> _ensureGoogleSignIn() {
    return _googleSignInSetup ??= _googleSignIn.initialize().then((_) {
      _googleSignInInitialized = true;
    });
  }

  bool _isGoogleCancel(GoogleSignInExceptionCode code) =>
      code == GoogleSignInExceptionCode.canceled ||
      code == GoogleSignInExceptionCode.interrupted;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(AppCollection.users);

  Future<UserModel> signInWithGoogle() async {
    try {
      final google = await _googleCredential();
      final userCredential = await _auth.signInWithCredential(
        google.credential,
      );
      return await _findOrCreateUser(
        userCredential.user!,
        provider: AuthProvider.google,
        displayName: google.displayName,
      );
    } on GoogleSignInException catch (e) {
      if (_isGoogleCancel(e.code)) {
        throw AuthCancelledException('Sign in was cancelled.');
      }
      throw AuthException('Could not sign in with Google. Please try again.');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseAuthError(e));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Could not sign in with Google. Please try again.');
    }
  }

  Future<UserModel> signInWithApple() async {
    try {
      final apple = await _appleCredential();
      final userCredential = await _auth.signInWithCredential(apple.credential);
      final firebaseUser = userCredential.user!;
      final name = apple.displayName;

      if (name.isNotEmpty && (firebaseUser.displayName ?? '').isEmpty) {
        await firebaseUser.updateDisplayName(name);
        await firebaseUser.reload();
      }

      return await _findOrCreateUser(
        _auth.currentUser ?? firebaseUser,
        provider: AuthProvider.apple,
        displayName: name,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw AuthCancelledException('Sign in was cancelled.');
      }
      throw AuthException('Could not sign in with Apple. Please try again.');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseAuthError(e));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Could not sign in with Apple. Please try again.');
    }
  }

  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _findOrCreateUser(
        userCredential.user!,
        provider: AuthProvider.email,
        displayName: userCredential.user!.displayName ?? '',
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapEmailSignInError(e));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Could not sign in with email. Please try again.');
    }
  }

  Future<UserModel> createAccountWithEmail(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _findOrCreateUser(
        userCredential.user!,
        provider: AuthProvider.email,
        displayName: '',
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw AuthException(
          'An account with this email already exists. Sign in instead.',
        );
      }
      throw AuthException(_mapFirebaseAuthError(e));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Could not create your account. Please try again.');
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (_hiddenResetCodes.contains(e.code)) return;
      throw AuthException(_mapFirebaseAuthError(e));
    } catch (_) {
      throw AuthException('Could not send the reset email. Please try again.');
    }
  }

  String _mapEmailSignInError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. New here? Create an account.';
      default:
        return _mapFirebaseAuthError(e);
    }
  }

  DateTime? get accountCreatedAt {
    try {
      return _auth.currentUser?.metadata.creationTime;
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> fetchCurrentUserProfile() async {
    final firebaseUser = await _auth.authStateChanges().first;
    if (firebaseUser == null) return null;

    final doc = await _usersCollection.doc(firebaseUser.uid).get();
    if (!doc.exists) return null;

    return UserModel.fromJson(doc.data()!);
  }

  Stream<String?> watchAvatarUrl() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream<String?>.empty();

    return _usersCollection
        .doc(uid)
        .snapshots()
        .map((doc) => doc.data()?['avatarUrl'] as String?);
  }

  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) await _removeFcmToken(uid);

    try {
      if (_googleSignInInitialized) await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (_) {
      throw AuthException('Could not sign you out. Please try again.');
    }
  }

  static bool _isDeletingAccount = false;

  static bool get isDeletingAccount => _isDeletingAccount;

  static const String _deletionFlag = 'deletionRequestedAt';

  Stream<String?> watchUserId() =>
      _auth.authStateChanges().map((user) => user?.uid);

  Stream<AccountPresence> watchAccountPresence(String uid) => _usersCollection
      .doc(uid)
      .snapshots()
      .map(
        (doc) => AccountPresence(
          uid: uid,
          exists: doc.exists,
          deletionRequested: doc.data()?[_deletionFlag] != null,
          fromCache: doc.metadata.isFromCache,
        ),
      );

  Future<bool> isSignInGone() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
      return false;
    } on FirebaseAuthException catch (e) {
      return e.code == 'user-not-found';
    } catch (_) {
      return false;
    }
  }

  Future<void> clearRemovedAccount() async {
    await _clearLocalData();
    try {
      if (_googleSignInInitialized) await _googleSignIn.signOut();
    } catch (_) {
      debugPrint('clearRemovedAccount google sign out skipped');
    }
    try {
      await _auth.signOut();
    } catch (e, stackTrace) {
      debugPrint('clearRemovedAccount sign out skipped: $e\n$stackTrace');
    }
  }

  Future<void> deleteAccount({bool needsAppleConfirmation = true}) async {
    final user = _auth.currentUser;
    if (user == null) throw AuthException('Please sign in again.');

    _isDeletingAccount = true;
    try {
      if (_isAppleUser(user)) {
        try {
          await _revokeAppleToken();
        } on AuthException {
          if (needsAppleConfirmation) rethrow;
        }
      }

      await _removeFcmToken(user.uid);
      await _requestAccountDeletion(user);
      await _clearLocalData();

      try {
        if (_googleSignInInitialized) await _googleSignIn.signOut();
      } catch (_) {
        debugPrint('deleteAccount google sign out skipped');
      }

      try {
        await _auth.signOut();
      } catch (e, stackTrace) {
        debugPrint('deleteAccount local sign out skipped: $e\n$stackTrace');
      }
    } finally {
      _isDeletingAccount = false;
    }
  }

  bool _isAppleUser(User user) => user.providerData.any(
    (info) => info.providerId == AppleAuthProvider.PROVIDER_ID,
  );

  Future<void> _revokeAppleToken() async {
    final AuthorizationCredentialAppleID appleCredential;
    try {
      appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: const [],
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw AuthCancelledException('Account deletion was cancelled.');
      }
      throw AuthException('Could not verify your Apple ID. Please try again.');
    }

    try {
      await _auth.revokeTokenWithAuthorizationCode(
        appleCredential.authorizationCode,
      );
    } catch (e, stackTrace) {
      debugPrint('deleteAccount apple revoke skipped: $e\n$stackTrace');
    }
  }

  Map<String, dynamic>? _decodeBody(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _requestAccountDeletion(User user) async {
    final client = HttpClient()..connectionTimeout = AppApi.connectTimeout;
    try {
      final token = await user.getIdToken();
      final request = await client.deleteUrl(AppApi.uri(AppApi.account));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');

      final response = await request.close().timeout(
        AppApi.accountDeleteTimeout,
      );
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode == HttpStatus.ok) return;

      debugPrint('deleteAccount rejected: ${response.statusCode} $body');

      final json = _decodeBody(body);
      if (json == null) {
        throw AuthException(
          'Our server is having trouble right now. '
          'Please try again in a moment.',
        );
      }

      final error = json['error'];
      throw AuthException(
        (error is Map<String, dynamic> ? error['message'] as String? : null) ??
            'Could not delete your account. Please try again.',
      );
    } on AuthException {
      rethrow;
    } on TimeoutException {
      throw AuthException(
        'This is taking too long. Check your connection and try again.',
      );
    } on IOException {
      throw AuthException('No connection. Check your internet and try again.');
    } catch (e, stackTrace) {
      debugPrint('deleteAccount request failed: $e\n$stackTrace');
      throw AuthException('Could not delete your account. Please try again.');
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _clearLocalData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e, stackTrace) {
      debugPrint('deleteAccount prefs cleanup skipped: $e\n$stackTrace');
    }
    await AvatarCacheService.instance.retainOnly(null);
  }

  Future<void> _removeFcmToken(String uid) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await _usersCollection.doc(uid).update({
        'fcmToken': FieldValue.arrayRemove([token]),
      });
    } catch (_) {
      debugPrint('deleteAccount token cleanup skipped');
    }
  }

  Future<({AuthCredential credential, String displayName})>
  _googleCredential() async {
    await _ensureGoogleSignIn();
    final GoogleSignInAccount googleUser;
    try {
      googleUser = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (_isGoogleCancel(e.code)) {
        throw AuthCancelledException('Sign in was cancelled.');
      }
      rethrow;
    }
    final idToken = googleUser.authentication.idToken;
    if (idToken == null) {
      throw AuthException('Could not sign in with Google. Please try again.');
    }
    return (
      credential: GoogleAuthProvider.credential(idToken: idToken),
      displayName: googleUser.displayName ?? '',
    );
  }

  Future<({AuthCredential credential, String displayName})>
  _appleCredential() async {
    if (!await SignInWithApple.isAvailable()) {
      throw AuthException(
        'Sign in with Apple is not available on this device.',
      );
    }

    final rawNonce = generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final AuthorizationCredentialAppleID appleCredential;
    try {
      appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw AuthCancelledException('Sign in was cancelled.');
      }
      rethrow;
    }

    final identityToken = appleCredential.identityToken;
    if (identityToken == null) {
      throw AuthException('Could not sign in with Apple. Please try again.');
    }

    return (
      credential: AppleAuthProvider.credentialWithIDToken(
        identityToken,
        rawNonce,
        AppleFullPersonName(
          givenName: appleCredential.givenName,
          familyName: appleCredential.familyName,
        ),
      ),
      displayName:
          '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'
              .trim(),
    );
  }

  Future<void> registerFcmToken(String uid) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;

      await _usersCollection.doc(uid).update({
        'fcmToken': FieldValue.arrayUnion([token]),
      });
    } catch (_) {
      return;
    }
  }

  Future<void> syncDeviceClock(String uid) async {
    try {
      await _usersCollection.doc(uid).update({
        'utcOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
      });
    } catch (e) {
      debugPrint('syncDeviceClock skipped: $e');
    }
  }

  Future<UserModel> _findOrCreateUser(
    User firebaseUser, {
    required AuthProvider provider,
    required String displayName,
  }) async {
    final docRef = _usersCollection.doc(firebaseUser.uid);
    final doc = await docRef.get();
    final now = DateTime.now();

    if (!doc.exists) {
      final user = UserModel(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: displayName.isNotEmpty
            ? displayName
            : (firebaseUser.displayName ?? ''),
        avatarUrl: firebaseUser.photoURL,
        provider: provider,
        mode: AppThemeMode.flow,
        onboardingCompleted: false,
        answersSubmitted: false,
        createdAt: now,
        updatedAt: now,
        lastLoginAt: now,
      );
      await docRef.set(user.toJson());
      return user;
    }

    final resolvedName = displayName.isNotEmpty
        ? displayName
        : (firebaseUser.displayName ?? '');
    final storedName = doc.data()?['displayName'] as String?;
    final updatedFields = {
      'lastLoginAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
      if ((storedName == null || storedName.isEmpty) && resolvedName.isNotEmpty)
        'displayName': resolvedName,
    };
    await docRef.update(updatedFields);
    return UserModel.fromJson({...doc.data()!, ...updatedFields});
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email sign in is not enabled yet.';
      case 'requires-recent-login':
        return 'Please sign in again before deleting your account.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
