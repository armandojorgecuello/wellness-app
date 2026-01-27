import '../../domain/entities/user_entity.dart';
import '../../models/user_model.dart';

class UserMapper {
  static UserEntity toEntity(UserModel model) {
    return UserEntity(
      id: model.id,
      name: model.name,
      email: model.email,
      createdAt: model.createdAt,
      onboardingCompleted: model.onboardingCompleted,
    );
  }
  
  static UserModel toModel(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      createdAt: entity.createdAt,
      onboardingCompleted: entity.onboardingCompleted,
    );
  }
}
