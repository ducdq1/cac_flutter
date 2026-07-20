import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/features/paht/data/repositories/paht_repository_impl.dart';
import 'package:equatable/equatable.dart';

import '../../../../../injection_container.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class   NotificationBloc
    extends Bloc<BaseNotificationEvent, NotificationState> {
  NotificationBloc() : super(NotificationInitial()) {
    on<BaseNotificationEvent>(_onEvent);
  }
  int currentIndex = 0;

  Future<void> _onEvent(
      BaseNotificationEvent event,
      Emitter<NotificationState> emit,
  ) async {
    if(event is NotificationEvent){
      emit(NotificationInitial());
      print('NotificationChange');
      Future.delayed(Duration(milliseconds: 300));
      //yield PageLoading();
      emit(NotificationChange(event.value));
      // yield NotificationChanged(event.value);
    }
    if(event is LoginEvent) {
      PahtRepositoryImpl repo = PahtRepositoryImpl(localDataSource: singleton(),
        networkInfo: singleton(),
        remoteDataSource: singleton(),);
      repo.updateLastLogin(event.id ?? '');
    }

  }
}
