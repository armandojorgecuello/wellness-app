import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final bool onboardingCompleted;
  final String? customEmergencyNumber; // Número de emergencia personalizado del usuario
  
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.onboardingCompleted = false,
    this.customEmergencyNumber,
  });
  
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      onboardingCompleted: data['onboardingCompleted'] ?? false,
      customEmergencyNumber: data['customEmergencyNumber'],
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
      'onboardingCompleted': onboardingCompleted,
      'customEmergencyNumber': customEmergencyNumber,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
    bool? onboardingCompleted,
    String? customEmergencyNumber,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      customEmergencyNumber: customEmergencyNumber ?? this.customEmergencyNumber,
    );
  }
}
