import 'package:citizen_app/features/profile/data/models/change_password_model.dart';
import 'package:citizen_app/features/profile/data/repositories/change_password_repository_impl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'change_password_event.dart';
import 'change_password_state.dart';

class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  ChangePasswordBloc() : super(ChangePasswordInitState()) {
    on<ChangePasswordEvent>(_onEvent);
  }

  Future<void> _onEvent(
      ChangePasswordEvent event, Emitter<ChangePasswordState> emit) async {
    if (event is StartChangingPasswordEvent) {
      try {
        emit(ChangePasswordProcessingState());
        final repo = ChangePasswordRepositoryImpl();
        final changePasswordEntity = ChangePasswordModel();
        changePasswordEntity.newPassword = event.newPassword;
        changePasswordEntity.oldPassword = event.oldPassword;
        changePasswordEntity.username = event.username;
        print(changePasswordEntity.toJson());
        await repo.changePassword(changePasswordEntity: changePasswordEntity);
        emit(ChangePasswordSucceedState());
      } catch (e) {
        emit(ChangePasswordFaildState(message: (e as dynamic).message?.toString()));
      }
    }
  }
}
