import 'package:citizen_app/features/authentication/signup/data/models/signup_model.dart';
import 'package:citizen_app/features/authentication/signup/data/repositories/signup_repository_impl.dart';
import 'package:citizen_app/features/authentication/signup/presentation/bloc/signup_event.dart';
import 'package:citizen_app/features/authentication/signup/presentation/bloc/signup_state.dart';
import 'package:citizen_app/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc() : super(SignUpInitState(entity: SignUpModel())) {
    on<SignUpEvent>(_onEvent);
  }

  Future<void> _onEvent(SignUpEvent event, Emitter<SignUpState> emit) async {
    if (event is SignUpUpdateFieldsEvent) {
      final newEntity = state.entity?.copyWith(event.entity);
      print(newEntity);
      emit(SignUpUpdatedFieldsState(entity: newEntity));
    } else if (event is RegisterAccountEvent) {
      if (event.entity == null) {
        emit(RegisteringAccountState(entity: state.entity));
        try {
          final signUpRepo = SignUpRepositoryImpl();
          print(state.entity);
          final auth = await signUpRepo.signUp(entity: state.entity);
          final prefs = singleton<SharedPreferences>();
          print('token: ${auth.access_token}');
          await prefs.setString('token', auth.access_token ?? '');
          emit(RegisterAccountSucceedState(auth: auth));
        } catch (e) {
          print(e);
          emit(RegisterAccountFaildState(
            message: (e as dynamic).message?.toString(),
            entity: state.entity,
          ));
        }
      }
    } else if(event is SignUpClearEvent) {
      emit(SignUpInitState(entity: SignUpModel()));
    }
  }
}
