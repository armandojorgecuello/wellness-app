import '../../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;
  
  RegisterUseCase(this.repository);
  
  Future<bool> call(String email, String password, String name) async {
    try {
      await repository.registerWithEmail(email, password, name);
      return true;
    } catch (e) {
      return false;
    }
  }
}
