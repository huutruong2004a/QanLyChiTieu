import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import '../models/user_model.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  User? get currentUser => _auth.currentUser;

  // Streams tiện theo dõi trạng thái
  Stream<User?> get authState => _auth.authStateChanges();
  Stream<User?> get userChanges => _auth.userChanges();
  Stream<User?> get idTokenChanges => _auth.idTokenChanges();

  /// Watch current user profile từ Firestore
  Stream<UserModel?> watchCurrentUser() {
    final uid = currentUser?.uid;
    if (uid == null) {
      return const Stream<UserModel?>.empty();
    }
    return _db.collection('users').doc(uid).snapshots().map((snap) {
      if (!snap.exists) return null;
      return UserModel.fromDoc(snap);
    });
  }

  // ---- Sign in / Sign up ----
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (displayName != null && displayName.isNotEmpty) {
        await cred.user?.updateDisplayName(displayName);
      }
      await cred.user?.sendEmailVerification();
      await cred.user?.reload();

      // Tạo document user trong Firestore với initialBalance = null
      if (cred.user != null) {
        await _db.collection('users').doc(cred.user!.uid).set({
          'email': email,
          'displayName': displayName ?? '',
          'createdAt': DateTime.now(),
          'initialBalance': null,
        });
      }

      return cred;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<void> signOut() async {
    try {
      // Đăng xuất từ Google nếu đã đăng nhập bằng Google
      await GoogleSignIn().signOut();
    } catch (e) {
      // Bỏ qua nếu chưa đăng nhập Google
    }

    try {
      // Đăng xuất từ Facebook nếu đã đăng nhập bằng Facebook
      await FacebookAuth.instance.logOut();
    } catch (e) {
      // Bỏ qua nếu chưa đăng nhập Facebook
    }

    // Đăng xuất từ Firebase
    await _auth.signOut();
  }

  /// Đăng nhập bằng Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        throw 'Đăng nhập Google bị hủy';
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);

      // Tạo hoặc cập nhật user document trong Firestore
      if (userCred.user != null) {
        final userDoc = _db.collection('users').doc(userCred.user!.uid);
        final docSnap = await userDoc.get();

        if (!docSnap.exists) {
          await userDoc.set({
            'email': userCred.user!.email ?? '',
            'displayName': userCred.user!.displayName ?? '',
            'photoUrl': userCred.user!.photoURL ?? '',
            'createdAt': DateTime.now(),
            'initialBalance': null,
          });
        }
      }

      return userCred;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } catch (e) {
      throw 'Lỗi đăng nhập Google: $e';
    }
  }

  /// Đăng nhập bằng Facebook
  Future<UserCredential> signInWithFacebook() async {
    try {
      // Bước 1: Đăng nhập với Facebook
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      // Nếu người dùng hủy đăng nhập
      if (result.status == LoginStatus.cancelled) {
        throw 'Đăng nhập Facebook bị hủy';
      }

      // Nếu có lỗi
      if (result.status == LoginStatus.failed) {
        throw 'Đăng nhập Facebook thất bại: ${result.message}';
      }

      // Bước 2: Lấy access token
      final AccessToken? accessToken = result.accessToken;
      if (accessToken == null) {
        throw 'Không lấy được access token từ Facebook';
      }

      // Bước 3: Tạo Firebase credential từ Facebook access token
      final credential = FacebookAuthProvider.credential(
        accessToken.tokenString,
      );

      // Bước 4: Đăng nhập vào Firebase với credential
      final userCred = await _auth.signInWithCredential(credential);

      // Bước 5: Tạo hoặc cập nhật user document trong Firestore
      if (userCred.user != null) {
        final userDoc = _db.collection('users').doc(userCred.user!.uid);
        final docSnap = await userDoc.get();

        if (!docSnap.exists) {
          // Lấy thông tin cơ bản từ Facebook
          final userData = await FacebookAuth.instance.getUserData(
            fields: 'email, name, picture.width(200).height(200)',
          );

          await userDoc.set({
            'email': userCred.user!.email ?? userData['email'] ?? '',
            'displayName': userCred.user!.displayName ?? userData['name'] ?? '',
            'photoUrl':
                userCred.user!.photoURL ??
                userData['picture']?['data']?['url'] ??
                '',
            'createdAt': DateTime.now(),
            'initialBalance': null,
            'loginProvider': 'facebook',
          });
        }
      }

      return userCred;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } catch (e) {
      throw 'Lỗi đăng nhập Facebook: $e';
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<void> updateDisplayName(String name) async {
    final u = _auth.currentUser;
    if (u == null) throw 'Chưa đăng nhập';
    await u.updateDisplayName(name);
    await u.reload();
  }

  /// Đổi mật khẩu (cần re-auth để tránh lỗi requires-recent-login)
  Future<void> changePasswordWithReauth({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    final u = _auth.currentUser;
    if (u == null) throw 'Chưa đăng nhập';

    final cred = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await u.reauthenticateWithCredential(cred);
    await u.updatePassword(newPassword);
    await u.reload();
  }

  Future<void> deleteAccount({
    required String email,
    required String password,
  }) async {
    final u = _auth.currentUser;
    if (u == null) throw 'Chưa đăng nhập';

    final cred = EmailAuthProvider.credential(email: email, password: password);
    await u.reauthenticateWithCredential(cred);
    await u.delete();
  }

  // ---- Helpers ----
  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email không hợp lệ.';
      case 'user-disabled':
        return 'Tài khoản đã bị vô hiệu hóa.';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản.';
      case 'wrong-password':
        return 'Mật khẩu không đúng.';
      case 'email-already-in-use':
        return 'Email đã được sử dụng.';
      case 'weak-password':
        return 'Mật khẩu quá yếu.';
      case 'too-many-requests':
        return 'Thử lại sau ít phút.';
      default:
        return 'Lỗi xác thực: ${e.message ?? e.code}';
    }
  }
}
