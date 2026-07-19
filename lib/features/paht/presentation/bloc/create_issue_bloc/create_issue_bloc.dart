import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/features/paht/data/models/quotation_detail_model.dart';
import 'package:citizen_app/features/paht/domain/usecases/get_list_quotation_detail.dart';
import 'package:citizen_app/features/paht/domain/usecases/usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
// import 'package:rxdart/rxdart.dart';

part 'create_issue_event.dart';
part 'create_issue_state.dart';

class CreateIssueBloc extends Bloc<CreateIssueEvent, CreateIssueState> {
  final CreateIssuePaht createIssuePaht;
  final GetQuotationDetail getQuotationDetailPaht;
  final UpdatePaht updatePaht;
  CreateIssueBloc({required this.createIssuePaht, required this.updatePaht,required this.getQuotationDetailPaht})
      : super(CreateIssueInitial()) {
    on<CreateIssueEvent>(_onEvent);
  }

  Future<void> _onEvent(
      CreateIssueEvent event, Emitter<CreateIssueState> emit) async {
    if (event is CreateIssueButtonPresseEvent) {
      emit(CreateIssueLoading());
      try {
        // if (event.type == 0) {
        String result = await createIssuePaht(event.quotationParams!);

        emit(CreateIssueSuccess(fileName: result));
      } catch (error) {
        emit(CreateIssueFailure(error: error));
      }
    }

    if (event is UpdateSaleDateEvent) {
      emit(CreateIssueLoading());
      try {
        // if (event.type == 0) {
        String result = await createIssuePaht(event.quotationParams!);

        emit(CreateIssueSuccess(fileName: result));
      } catch (error) {
        emit(CreateIssueFailure(error: error));
      }
    }

    if(event is GetListQuotationDetailEvent){
      try {
        emit(GetListQuotationDetailLoading());
        List<QuotationDetailModel>  listQuotationDetailModel=   await getQuotationDetailPaht(event.id ?? 0);
        emit(GetListQuotationDetailSuccess(listQuotationDetailModel :listQuotationDetailModel));
      } catch (error) {
        emit(CreateIssueFailure(error: error));
      }
    }
  }
}
