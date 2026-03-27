import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

/// 認証リポジトリ
class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// 現在のFirebase Userストリーム
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// 現在のFirebase User
  User? get currentUser => _auth.currentUser;

  /// 匿名ログイン → Firestoreにユーザードキュメント作成
  Future<AppUser> signInAnonymously() async {
    final credential = await _auth.signInAnonymously();
    final uid = credential.user!.uid;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      final user = AppUser.anonymous(uid);
      await _firestore.collection('users').doc(uid).set(user.toFirestore());
      return user;
    }
    return AppUser.fromFirestore(doc);
  }

  /// Firestoreからユーザー情報取得
  Future<AppUser?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  /// ログイン日時更新
  Future<void> updateLastLogin(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'lastLoginAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// ログアウト
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
