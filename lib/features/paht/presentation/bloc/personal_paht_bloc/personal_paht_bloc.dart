import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/features/paht/data/models/models.dart';
import 'package:citizen_app/features/paht/data/models/paht_model.dart';
import 'package:citizen_app/features/paht/domain/usecases/usecases.dart';
import 'package:citizen_app/injection_container.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'personal_paht_event.dart';
part 'personal_paht_state.dart';

class PersonalPahtBloc extends Bloc<PersonalPahtEvent, PersonalPahtState> {
  final GetListPersonalPaht getListPersonalPaht;
  final DeletePaht deletePaht;

  PersonalPahtBloc(
      {required this.getListPersonalPaht, required this.deletePaht})
      : super(PersonalPahtInitial()) {
    on<PersonalPahtEvent>(_onEvent);
  }

  bool _hasReachedMax(PersonalPahtState state) =>
      state is PersonalPahtSuccess && (state.hasReachedMax ?? false);

  // @override
  // Stream<Transition<PersonalPahtEvent, PersonalPahtState>> transformEvents(
  //     Stream<PersonalPahtEvent> events,
  //     TransitionFunction<PersonalPahtEvent, PersonalPahtState> transitionFn,
  //     ) {
  //   return super.transformEvents(
  //     events.distinct(),
  //     transitionFn,
  //   );
  // }

  Future<void> _onEvent(
      PersonalPahtEvent event, Emitter<PersonalPahtState> emit) async {
    final currentState = state;
    final prefs = singleton<SharedPreferences>();
    final userName = prefs.get('token').toString();
    if (event is SearchPersonalButtonPressedEvent) {
      emit(PersonalPahtLoading());

      List<PahtModel> listPublicPaht = (await getListPersonalPaht(PahtParams(
          limit: 10,
          offset: 0,
          search: event.search,
          status: 1,
          userName: userName, isSaled: event.isSaled))).cast<PahtModel>();

      emit(PersonalPahtSuccess(
          paht: listPublicPaht,
          offset: 0,
          hasReachedMax: listPublicPaht.length < 10 ? true : false));
      return;
    }

    if (event is FilterPersonalButtonPressedEvent) {
      emit(PersonalPahtLoading());
      List<PahtModel> listPublicPaht = (await getListPersonalPaht(PahtParams(
          limit: 10,
          offset: 0,
          search: event.search != null ? '=${event.search}' : null,
          status: 1,
          userName: userName, isSaled: event.isSaled,

           ))).cast<PahtModel>();
      emit(PersonalPahtSuccess(
          paht: listPublicPaht,
          offset: 0,
          hasReachedMax: listPublicPaht.length < 10 ? true : false));
      return;
    }

    if (event is ListPersonalPahtFetchedEvent) {
      if (event.error != null) {
        emit(PersonalPahtFailure(error: event.error));
        return;
      }

      emit(PersonalPahtSuccess(
          paht: event.paht,
          offset: event.offset,
          hasReachedMax: (event.paht ?? []).length < 10 ? true : false,
          error: event.error));
      return;
    }

    if (event is ListPersonalPahtFetchingEvent) {
      if (currentState is PersonalPahtInitial ||
          currentState is PersonalPahtFailure) {
        emit(PersonalPahtLoading());
      }

      try {
        if (currentState is PersonalPahtFailure || currentState is PersonalPahtInitial &&
                !_hasReachedMax(
                    currentState) //||state is PersonalPahtLoading && !_hasReachedMax(currentState)
            ) {
          await Future.delayed(Duration(milliseconds: 500));

          getListPersonalPaht(PahtParams(
                  limit: 10,
                  offset: 0,
                  search: event.search != null ? '=${event.search}' : null,
                  status: 1,
              userName: userName, isSaled: event.isSaled))
              .then((value) {
            add(ListPersonalPahtFetchedEvent(offset: 0, paht: value.cast<PahtModel>()));
            return;
          }).catchError((error) {
            add(ListPersonalPahtFetchedEvent(
                offset: 0, paht: [], error: (error as dynamic).message?.toString()));
          });
        } else if (currentState is PersonalPahtSuccess &&
            !_hasReachedMax(currentState)) {
          int nextOffset = (currentState.offset ?? 0) + 1;
          print('nextOffset ' + nextOffset.toString());
          // emit(PersonalPahtLoadmore());
          emit(PersonalPahtLoadmore(
            paht: currentState.paht,
            offset: currentState.offset,
            hasReachedMax: false,
          ));

          List<PahtModel> listPersonalPaht = (await getListPersonalPaht(
              PahtParams(
                  limit: 10,
                  offset: nextOffset,
                  search: event.search != null ? '=${event.search}' : null,
                  status: 1,
                  userName: userName, isSaled: event.isSaled))).cast<PahtModel>();

          print(" yield PersonalPahtSuccess...");

          emit(listPersonalPaht.isEmpty
              ? currentState.copyWith(
                  hasReachedMax: true, offset: currentState.offset)
              : PersonalPahtSuccess(
                  paht: (currentState.paht ?? []) + listPersonalPaht,
                  offset: nextOffset,
                  hasReachedMax: listPersonalPaht.isNotEmpty &&
                          listPersonalPaht.length == 10
                      ? false
                      : true,
                ));

          return;
        } else {
          if (currentState is PersonalPahtSuccess) {
            emit(PersonalPahtSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
            ));
          }
          return;
        }
      } catch (error) {
        if (currentState is PersonalPahtSuccess) {
          emit(PersonalPahtSuccess(
            paht: currentState.paht,
            offset: currentState.offset,
            hasReachedMax: true,
          ));
        } else if (currentState is PersonalPahtRefreshSuccess) {
          emit(PersonalPahtSuccess(
            paht: currentState.paht,
            offset: currentState.offset,
            hasReachedMax: true,
          ));
        } else
          emit(PersonalPahtFailure(error: (error as dynamic).message?.toString()));
      }
    }
    if (event is PersonalPahtRefreshRequestedEvent) {
      if (event.type == 1) {
        emit(PersonalPahtLoading());
      }
      try {
        List<PahtModel> listPersonalPaht = (await getListPersonalPaht(PahtParams(
            limit: 10,
            offset: 0,
            search: event.search != null ? '=${event.search}' : null,
           status: 1,
            userName: userName, isSaled: event.isSaled))).cast<PahtModel>();

        emit(PersonalPahtRefreshSuccess(
            paht: listPersonalPaht,
            offset:0,
            hasReachedMax: listPersonalPaht.length < 10 ? true : false));
        emit(PersonalPahtSuccess(
            paht: listPersonalPaht,
            offset: 0,
            hasReachedMax: listPersonalPaht.length < 10 ? true : false));
        return;
      } catch (error) {
        if (currentState is PersonalPahtSuccess) {
          emit(PersonalPahtSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
              error: (error as dynamic).message?.toString()));
        } else if (currentState is PersonalPahtRefreshSuccess) {
          emit(PersonalPahtSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
              error: (error as dynamic).message?.toString()));
        } else {
          emit(PersonalPahtFailure(error: (error as dynamic).message?.toString()));
        }
      }
    }
    if (event is DeleteButtonPressedEvent) {
      try {
        await deletePaht(event.id ?? "");
        emit(DeletePersonalPahtSuccess());
        List<PahtModel> results = (await getListPersonalPaht(PahtParams(
            offset: 0,
            limit: 10,
            status: 1,
            search: '',
            userName: userName, isSaled: event.isSaled))).cast<PahtModel>();

        emit(PersonalPahtSuccess(
            paht: results, hasReachedMax: results.length < 10 ? true : false));
      } catch (error) {
        emit(DeletePersonalPahtFailure(error: error));
      }
    }
  }
}
