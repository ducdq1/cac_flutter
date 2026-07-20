import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/features/customer/data/models/promotion_model.dart';
import 'package:citizen_app/features/customer/domain/usecases/get_list_promotion.dart';
import 'package:equatable/equatable.dart';

part 'promotion_event.dart';

part 'promotion_state.dart';

class PromotionBloc extends Bloc<PromotionEvent, PromotionState> {
  final GetListPromotion getListPromotion;

  PromotionBloc({required this.getListPromotion}) : super(PromotionInitial()) {
    on<PromotionEvent>(_onEvent);
  }

  Future<void> _onEvent(PromotionEvent event, Emitter<PromotionState> emit) async {
    if (event is ListPromotionFetching) {
      try {
        emit(PromotionLoading());
        List<PromotionModel> listCategories = (await getListPromotion('')).cast<PromotionModel>();
        emit(PromotionSuccess(listPromotion: listCategories));
      } catch (error) {
        print(error);
        emit(PromotionFailure(error: (error as dynamic).message?.toString()));
      }
    }
  }
}
