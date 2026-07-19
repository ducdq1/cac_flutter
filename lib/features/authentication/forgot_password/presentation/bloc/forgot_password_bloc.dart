import 'package:citizen_app/features/authentication/forgot_password/data/repositories/forgot_password_repository_impl.dart';
import 'package:citizen_app/features/authentication/forgot_password/presentation/bloc/forgot_password_event.dart';
import 'package:citizen_app/features/authentication/forgot_password/presentation/bloc/forgot_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  ForgotPasswordBloc() : super(ForgotPasswordInitState()) {
    on<ForgotPasswordEvent>(_onEvent);
  }

  Future<void> _onEvent(
      ForgotPasswordEvent event, Emitter<ForgotPasswordState> emit) async {
    if (event is FetchSecretCodeEvent) {
      emit(FetchSecretCodeProcessingState());
      try {
        final repo = ForgotPasswordRepositoryImpl();
        await repo.getSecretCode(
          phone: event.phone,
          captchaId: event.captchaId,
          captch: event.captcha,
        );
        emit(FetchSecretCodeSucceedState());
      } catch (e) {
        emit(FetchSecretCodeFaildState(message: (e as dynamic).message?.toString()));
      }
    } else if (event is ResetPasswordEvent) {
      emit(ResetPasswordProcessingState());
      try {
        final repo = ForgotPasswordRepositoryImpl();
        await repo.resetPassword(
          phone: event.phone,
          secretCode: event.secretCode,
          newPassword: event.newPassword,
        );
        emit(ResetPasswordSucceedState());
      } catch (e) {
        emit(ResetPasswordFaildState(message: (e as dynamic).message?.toString()));
      }
    }
  }
}
