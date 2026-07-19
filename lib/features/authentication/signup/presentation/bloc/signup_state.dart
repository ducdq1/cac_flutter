import 'package:citizen_app/features/authentication/signin/domain/entities/auth_entity.dart';
import 'package:citizen_app/features/authentication/signup/domain/entities/signup_entity.dart';

abstract class SignUpState {
  final SignUpEntity? entity;

  SignUpState({this.entity});
}

class SignUpInitState extends SignUpState {
  SignUpInitState({SignUpEntity? entity}) : super(entity: entity);
}

class SignUpUpdatedFieldsState extends SignUpState {
  SignUpUpdatedFieldsState({SignUpEntity? entity}) : super(entity: entity);
}

class RegisteringAccountState extends SignUpState {
  RegisteringAccountState({SignUpEntity? entity}) : super(entity: entity);
}

class RegisterAccountSucceedState extends SignUpState {
  final AuthEntity? auth;

  RegisterAccountSucceedState({this.auth});
}

class RegisterAccountFaildState extends SignUpState {
  final String? message;

  RegisterAccountFaildState({this.message, SignUpEntity? entity})
      : super(entity: entity);
}
