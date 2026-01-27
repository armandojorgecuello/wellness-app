import '../entities/user_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Stream<User?> get authStateChanges;
  User? get currentUser;
  
  Future<UserEntity?> getUserData(String userId);
  Future<UserCredential?> registerWithEmail(String email, String password, String name);
  Future<UserCredential?> signInWithEmail(String email, String password);
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<void> updateProfile({String? name});
  Future<void> deleteAccount(String password);
}
