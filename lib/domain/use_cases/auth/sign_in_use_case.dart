import '../../repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository repository;
  
  SignInUseCase(this.repository);
  
  Future<bool> call(String email, String password) async {
    try {
      await repository.signInWithEmail(email, password);
      return true;
    } catch (e) {
      return false;
    }
  }
}
