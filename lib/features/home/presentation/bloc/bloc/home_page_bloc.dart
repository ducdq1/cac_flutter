import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/features/home/data/models/models.dart';
import 'package:citizen_app/features/home/domain/usecases/app_module_usecase.dart';
import 'package:equatable/equatable.dart';

part 'home_page_event.dart';
part 'home_page_state.dart';

class HomePageBloc extends Bloc<HomePageEvent, HomePageState> {
  final GetListAppModulesUseCase getAppModulesUseCase;
  HomePageBloc({required this.getAppModulesUseCase})
      : super(HomePageInitial()) {
    on<HomePageEvent>(_onEvent);
  }

  Future<void> _onEvent(HomePageEvent event, Emitter<HomePageState> emit) async {
    if (event is AppModulesFetched) {
      emit(HomePageLoading());
      try {
        // await Future.delayed(Duration(milliseconds: 200));
        final appModules = await getAppModulesUseCase(AppModuleParams(
            provinceId: event.provinceId, userId: event.userId));
        //print('listAppModules: $appModules');
        emit(HomePageSuccess(appModules: appModules));
      } catch (error) {
        await Future.delayed(Duration(milliseconds: 200));
        emit(HomePageFailure(error: (error as dynamic).message?.toString()));
      }
    }
  }
}
