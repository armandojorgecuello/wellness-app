import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../../services/auth_service.dart';
import '../mappers/user_mapper.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService;
  
  AuthRepositoryImpl(this._authService);
  
  @override
  Stream<User?> get authStateChanges => _authService.authStateChanges;
  
  @override
  User? get currentUser => _authService.currentUser;
  
  @override
  Future<UserEntity?> getUserData(String userId) async {
    final model = await _authService.getUserData(userId);
    return model != null ? UserMapper.toEntity(model) : null;
  }
  
  @override
  Future<UserCredential?> registerWithEmail(String email, String password, String name) async {
    return await _authService.registerWithEmail(email, password, name);
  }
  
  @override
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    return await _authService.signInWithEmail(email, password);
  }
  
  @override
  Future<void> signOut() async {
    await _authService.signOut();
  }
  
  @override
  Future<void> resetPassword(String email) async {
    await _authService.resetPassword(email);
  }
  
  @override
  Future<void> updateProfile({String? name}) async {
    await _authService.updateProfile(name: name);
  }

  @override
  Future<void> deleteAccount(String password) async {
    await _authService.deleteAccount(password);
  }
}
