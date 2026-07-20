import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'bottom_navigation_event.dart';
part 'bottom_navigation_state.dart';

class BottomNavigationBloc
    extends Bloc<BottomNavigationEvent, BottomNavigationState> {
  BottomNavigationBloc() : super(BottomNavigationInitial()) {
    on<BottomNavigationEvent>(_onEvent);
  }
  int currentIndex = 0;

  Future<void> _onEvent(
    BottomNavigationEvent event,
    Emitter<BottomNavigationState> emit,
  ) async {
    if (event is TabStarted) {
      add(TabTapped(index: this.currentIndex));
    }
    if (event is TabTapped) {
      this.currentIndex = event.index;
      emit(CurrentIndexChanged(currentIndex: this.currentIndex));
      emit(PageLoading());

      if (this.currentIndex == 0) {
        emit(FirstTabLoaded());
      }
      if (this.currentIndex == 1) {
        emit(SecondTabLoaded());
      }
      if(this.currentIndex == 2){
        emit(Tab3Loaded());
      }
      if(this.currentIndex == 3){
        emit(Tab4Loaded());
      }
    }
  }
}
