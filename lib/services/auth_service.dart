import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;
  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;

  // Streams tiện theo dõi trạng thái
  Stream<User?> get authState => _auth.authStateChanges();
  Stream<User?> get userChanges => _auth.userChanges();
  Stream<User?> get idTokenChanges => _auth.idTokenChanges();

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
      return cred;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ---- Account ops ----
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
