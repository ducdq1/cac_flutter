import 'package:citizen_app/features/authentication/signup/data/repositories/active_account_repository_impl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'active_account_event.dart';
import 'active_account_state.dart';

class ActiveAccountBloc extends Bloc<ActiveAccountEvent, ActiveAccountState> {
  ActiveAccountBloc() : super(ActiveAccountInitState()) {
    on<ActiveAccountEvent>(_onEvent);
  }

  Future<void> _onEvent(
      ActiveAccountEvent event, Emitter<ActiveAccountState> emit) async {
    if (state is ActiveAccountOtpState && event is ResendOtpCodeEvent) {
      add(OtpRequestCodeEvent(phone: (state as ActiveAccountOtpState).phone));
    }

    if (event is OtpRequestCodeEvent) {
      emit(ActiveAccountOtpState(phone: event.phone));
      final otpRepo = ActiveAccountRepositoryImpl();
      try {
        await otpRepo.otp(phone: event.phone);
      } catch (e) {
        print(e);
      }
    } else if (event is ActiveAccountByOtpEvent) {
      emit(ActiveAccountLoadingState());
      final otpRepo = ActiveAccountRepositoryImpl();
      try {
        await otpRepo.active(
          username: event.phone,
          otp: event.otp,
        );
        emit(ActiveAccountSucceedState());
      } catch (e) {
        emit(ActiveAccountFaildState(message: (e as dynamic).message?.toString()));
      }
    }
  }
}
