import 'package:citizen_app/features/profile/data/repositories/update_profile_repository_impl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'update_profile_event.dart';
import 'update_profile_state.dart';

class UpdateProfileBloc extends Bloc<UpdateProfileEvent, UpdateProfileState> {
  UpdateProfileBloc() : super(UpdateProfileInitState()) {
    on<UpdateProfileEvent>(_onEvent);
  }

  Future<void> _onEvent(
      UpdateProfileEvent event, Emitter<UpdateProfileState> emit) async {
    if (event is FetchingProfileEvent) {
      emit(FetchProfileProcessingState());
      try {
        final repo = UpdateProfileRepositoryImpl();
        final profile = await repo.getProfile(userId: event.userId);
        emit(FetchProfileSucceedState(profile: profile));
      } catch (e) {
        emit(FetchProfileFaildState(message: (e as dynamic).message?.toString()));
      }
    } else if (event is UpdatingProfileEvent) {
      emit(UpdateProfileProcessingState());
      try {
        final repo = UpdateProfileRepositoryImpl();
        await repo.updateProfile(profile: event.profile);
        emit(UpdateProfileSucceedState());
      } catch (e) {
        emit(UpdateProfileFaildState(message: (e as dynamic).message?.toString()));
      }
    }
  }
}
