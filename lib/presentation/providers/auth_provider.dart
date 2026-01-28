import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/local/services/local_database_service.dart';
import '../../domain/entities/user_entity.dart';
import 'repositories_provider.dart';

part 'auth_provider.g.dart';

@riverpod
Stream<User?> authStateChanges(Ref ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AuthState> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final userStream = repository.authStateChanges;
    
    final user = await userStream.first;
    if (user == null) {
      return const AuthState(
        user: null,
        userEntity: null,
        isLoading: false,
      );
    }
    
    final userEntity = await repository.getUserData(user.uid);
    return AuthState(
      user: user,
      userEntity: userEntity,
      isLoading: false,
    );
  }
  
  Future<bool> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      await repository.signInWithEmail(email, password);
      final user = repository.currentUser;
      if (user != null) {
        final userEntity = await repository.getUserData(user.uid);
        return AuthState(
          user: user,
          userEntity: userEntity,
          isLoading: false,
        );
      }
      throw Exception('Error al iniciar sesión');
    });
    return !state.hasError;
  }
  
  Future<bool> register(String email, String password, String name) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      await repository.registerWithEmail(email, password, name);
      final user = repository.currentUser;
      if (user != null) {
        final userEntity = await repository.getUserData(user.uid);
        return AuthState(
          user: user,
          userEntity: userEntity,
          isLoading: false,
        );
      }
      throw Exception('Error al registrar');
    });
    return !state.hasError;
  }
  
  Future<void> signOut() async {
    final repository = ref.read(authRepositoryProvider);
    await repository.signOut();

    // Limpiar datos locales al cerrar sesión
    try {
      await LocalDatabaseService.instance.clearAllData();
    } catch (_) {
      // Ignorar errores de limpieza
    }

    state = const AsyncValue.data(AuthState(
      user: null,
      userEntity: null,
      isLoading: false,
    ));
  }
  
  Future<bool> resetPassword(String email) async {
    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.resetPassword(email);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> deleteAccount(String password) async {
    final repository = ref.read(authRepositoryProvider);
    await repository.deleteAccount(password);
    state = const AsyncValue.data(AuthState(
      user: null,
      userEntity: null,
      isLoading: false,
    ));
  }
}

class AuthState {
  final User? user;
  final UserEntity? userEntity;
  final bool isLoading;
  final String? errorMessage;
  
  const AuthState({
    this.user,
    this.userEntity,
    this.isLoading = false,
    this.errorMessage,
  });
  
  bool get isAuthenticated => user != null;
}
