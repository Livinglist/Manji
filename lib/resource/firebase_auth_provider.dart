import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kanji_dictionary/resource/firestore_provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

export 'package:firebase_auth/firebase_auth.dart';

enum SignInMethod { apple, google }

class FirebaseAuthProvider {
  FirebaseAuthProvider._();

  static final FirebaseAuthProvider instance = FirebaseAuthProvider._();

  User? get firebaseUser => FirebaseAuth.instance.currentUser;

  Stream<User?> get onAuthStateChanged =>
      FirebaseAuth.instance.authStateChanges();

  Future<void>? _googleInitialization;

  Future<void> checkForUpdates() async {
    if (firebaseUser != null &&
        await FirestoreProvider.instance.isUpgradable()) {
      await FirestoreProvider.instance.fetchAll();
    }
  }

  Future<void> uploadUser(User user) => FirebaseFirestore.instance
      .collection(usersKey)
      .doc(user.uid)
      .set(<String, Object?>{'email': user.email}, SetOptions(merge: true));

  Future<User> registerNewUser(String email, String password) async {
    final UserCredential result = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    final User user = result.user!;
    await user.sendEmailVerification();
    await uploadUser(user);
    FirestoreProvider.instance.uploadAll();
    return user;
  }

  Future<User> signInUser(String email, String password) async {
    final UserCredential result = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    await checkForUpdates();
    return result.user!;
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    if (_googleInitialization != null) {
      await GoogleSignIn.instance.signOut();
    }
  }

  Future<void> forgetPassword(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email);

  Future<User?> signInApple() async {
    if (!await SignInWithApple.isAvailable()) {
      throw UnsupportedError('Apple sign-in is unavailable on this device.');
    }
    final Random random = Random.secure();
    final String nonce = base64Url.encode(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    try {
      final AuthorizationCredentialAppleID appleCredential =
          await SignInWithApple.getAppleIDCredential(
            scopes: <AppleIDAuthorizationScopes>[
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
            nonce: sha256.convert(utf8.encode(nonce)).toString(),
          );
      final OAuthCredential credential = OAuthProvider('apple.com')
          .credential(idToken: appleCredential.identityToken, rawNonce: nonce);
      return await _signInWithCredential(credential);
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
  }

  Future<User?> signInGoogle() async {
    _googleInitialization ??= GoogleSignIn.instance.initialize();
    await _googleInitialization;
    try {
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
      return await _signInWithCredential(credential);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  Future<User?> _signInWithCredential(AuthCredential credential) async {
    final UserCredential result = await FirebaseAuth.instance
        .signInWithCredential(credential);
    final User? user = result.user;
    if (user == null) return null;
    await uploadUser(user);
    if (result.additionalUserInfo?.isNewUser ?? false) {
      FirestoreProvider.instance.uploadAll();
    } else {
      await checkForUpdates();
    }
    return user;
  }
}

const String usersKey = 'users';
const String emailKey = 'email';
const String passwordKey = 'password';
const String pwKey = 'password';
