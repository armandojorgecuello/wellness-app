import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import 'error_handler.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel?> getUserData(String userId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.getUserData', e, stackTrace);
      return null;
    }
  }

  Future<UserCredential?> registerWithEmail(
    String email,
    String password,
    String name,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      try {
        await _firestore.collection('users').doc(result.user!.uid).set({
          'name': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'onboardingCompleted': false,
        });
      } catch (e, stackTrace) {
        // Si falla la escritura en Firestore, eliminamos el usuario creado en Auth
        ErrorHandler.logError('AuthService.registerWithEmail (Firestore)', e, stackTrace);
        await result.user?.delete();
        throw ErrorHandler.handleGenericException(e);
      }

      return result;
    } on FirebaseAuthException catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.registerWithEmail', e, stackTrace);
      throw ErrorHandler.handleAuthException(e);
    } catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.registerWithEmail', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<UserCredential?> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.signInWithEmail', e, stackTrace);
      throw ErrorHandler.handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.resetPassword', e, stackTrace);
      throw ErrorHandler.handleAuthException(e);
    }
  }

  Future<void> updateProfile({String? name, String? customEmergencyNumber}) async {
    try {
      if (currentUser != null) {
        final updates = <String, dynamic>{};
        if (name != null) {
          updates['name'] = name;
        }
        if (customEmergencyNumber != null) {
          updates['customEmergencyNumber'] = customEmergencyNumber;
        }
        if (updates.isNotEmpty) {
          await _firestore.collection('users').doc(currentUser!.uid).update(updates);
        }
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.updateProfile', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> updateCustomEmergencyNumber(String? number) async {
    try {
      if (currentUser != null) {
        await _firestore.collection('users').doc(currentUser!.uid).update({
          'customEmergencyNumber': number,
        });
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.updateCustomEmergencyNumber', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> deleteAccount(String password) async {
    try {
      final user = currentUser;
      if (user == null) throw 'No hay usuario autenticado';

      // Reautenticar al usuario antes de eliminar
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);

      // Eliminar cuenta de Firebase Auth
      await user.delete();
    } on FirebaseAuthException catch (e, stackTrace) {
      ErrorHandler.logError('AuthService.deleteAccount', e, stackTrace);
      throw ErrorHandler.handleAuthException(e);
    }
  }
}
