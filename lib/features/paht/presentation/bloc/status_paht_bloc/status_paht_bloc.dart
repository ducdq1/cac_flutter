import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/core/usecases/usecase.dart';
import 'package:citizen_app/features/paht/data/models/models.dart';
import 'package:citizen_app/features/paht/domain/usecases/usecases.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

part 'status_paht_event.dart';
part 'status_paht_state.dart';

class StatusPahtBloc extends Bloc<StatusPahtEvent, StatusPahtState> {
  final GetListStatusPersonal getListStatusPersonal;
  final GetListStatusPublic getListStatusPublic;

  StatusPahtBloc(
      {required this.getListStatusPublic,
      required this.getListStatusPersonal})
      : super(StatusPahtInitial()) {
    on<StatusPahtEvent>(_onEvent);
  }

  Future<void> _onEvent(
      StatusPahtEvent event, Emitter<StatusPahtState> emit) async {
    if (event is ListStatusPublicFetched) {
      emit(StatusPahtLoading());
      try {
        List<StatusModel> listStatus = (await getListStatusPublic(NoParams())).cast<StatusModel>();
        emit(StatusPahtSuccess(listStatus: listStatus));
      } catch (error) {
        emit(StatusPahtFailure(error: (error as dynamic).message?.toString()));
      }
    }
    if (event is ListStatusPersonalFetched) {
      emit(StatusPahtLoading());
      try {
        List<StatusModel> listStatus = (await getListStatusPersonal(NoParams())).cast<StatusModel>();
        emit(StatusPahtSuccess(listStatus: listStatus));
      } catch (error) {
        emit(StatusPahtFailure(error: (error as dynamic).message?.toString()));
      }
    }
  }
}
