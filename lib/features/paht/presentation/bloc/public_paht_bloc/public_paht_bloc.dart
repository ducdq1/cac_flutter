import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/features/customer/presentation/bloc/productCategory/product_category_bloc.dart';
import 'package:citizen_app/features/paht/data/models/ckbg_model.dart';
import 'package:citizen_app/features/paht/data/models/paht_model.dart';
import 'package:citizen_app/features/paht/data/models/product_model.dart';
import 'package:citizen_app/features/paht/data/models/search_product_model.dart';
import 'package:citizen_app/features/paht/data/repositories/paht_repository_impl.dart';
import 'package:citizen_app/features/paht/domain/usecases/search_product.dart';
import 'package:citizen_app/features/paht/domain/usecases/usecases.dart';
import 'package:citizen_app/injection_container.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizen_app/features/paht/presentation/pages/paht_detail_page.dart';

part 'public_paht_event.dart';

part 'public_paht_state.dart';

class PublicPahtBloc extends Bloc<PublicPahtEvent, PublicPahtState> {
  final GetListPublicPaht getListPublicPaht;
  final SearchProduct searchProduct;
  final DeletePaht deletePaht;

  PublicPahtBloc(
      {required this.getListPublicPaht,
      required this.deletePaht,
      required this.searchProduct})
      : super(PublicPahtInitial()) {
    on<PublicPahtEvent>(_onEvent);
  }

  bool _hasReachedMax(PublicPahtState state) =>
      state is PublicPahtSuccess && (state.hasReachedMax ?? false);

  bool _hasReachedMaxCKBG(PublicPahtState state) =>
      state is ListCKBGSuccess && (state.hasReachedMax ?? false);

  Future<void> _onEvent(
      PublicPahtEvent event, Emitter<PublicPahtState> emit) async {
    final currentState = state;
    final prefs = singleton<SharedPreferences>();
    final userName = prefs.get('token').toString();

    if (event is ListProductFetchingEvent) {

      try {
        if (event.offset == 0 || currentState is SearchProducttFailure ||
          currentState is PublicPahtInitial ) {
          emit(PublicPahtLoading());
        await Future.delayed(Duration(milliseconds: 1000));
        SearchProductModel listPublicPaht = await searchProduct(
            SearchProductParam(
                productCode: event.search,
                limit: event.limit,
                offset: 0,
                type: event.type,
                isAgent: event.isAgent ?? false,
                code: event.code,
                searchType: event.selectType,
                isGetPromotionProduct: event.isGetPromotionProduct));
        emit(SearchProductSuccess(
          lstProduct: listPublicPaht.lstProduct,
          offset: 0,
          hasReachedMax: (listPublicPaht.lstProduct ?? []).length  < (event.limit ?? 0) ? true : false,
        ));
        return;
      } else if (currentState is SearchProductSuccess &&
            !(currentState.hasReachedMax ?? false)) {
        //load more
          emit(SearchProductLoadMore(
            lstProduct: currentState.lstProduct,
            offset: currentState.offset,
            hasReachedMax: false,
          ));
        int nextOffset = (currentState.offset ?? 0) + 1;
        await Future.delayed(Duration(milliseconds: 1000));
        SearchProductModel listPublicPaht = await searchProduct(
            SearchProductParam(
                productCode: event.search,
                limit: event.limit,
                offset: nextOffset,
                type: event.type,
                isAgent: event.isAgent ?? false,
                code: event.code,
                searchType: event.selectType,
                isGetPromotionProduct: event.isGetPromotionProduct));

          emit((listPublicPaht.lstProduct ?? []).isEmpty
              ? currentState.copyWith(
                  hasReachedMax: true, offset: currentState.offset)
              : SearchProductSuccess(
            lstProduct: (currentState.lstProduct ?? []) + (listPublicPaht.lstProduct ?? []),
                  offset: nextOffset,
                  hasReachedMax: (listPublicPaht.lstProduct ?? []).length  < (event.limit ?? 0) ? true : false,
              ));
        } else if (currentState is SearchProductSuccess &&
              (currentState.hasReachedMax ?? false)) {
            emit(SearchProductSuccess(
              lstProduct: currentState.lstProduct,
              offset: currentState.offset,
              hasReachedMax:true,
            ));
          return;
        }
      } catch (error) {
        if(currentState is SearchProductSuccess){
          emit(SearchProductSuccess(
            lstProduct: currentState.lstProduct,
            offset: currentState.offset,
            hasReachedMax: false,
          ));

        }else {
          emit(SearchProducttFailure(error: (error as dynamic).message?.toString()));
        }
      }
      return;
    }

    if (event is SearchPublicButtonPressedEvent) {
      emit(PublicPahtLoading());

      List<PahtModel> listPublicPaht = (await getListPublicPaht(PahtParams(
          limit: 10,
          offset: 0,
          status: 0,
          userName: userName,
          search: event.search,
          isApproveAble: event.isApproveAble))).cast<PahtModel>();
      emit(PublicPahtSuccess(
          paht: listPublicPaht, offset: 0, hasReachedMax: true));
      return;
    }

    if (event is ListPublicPahtFetchedEvent) {
      if (event.error != null) {
        emit(PublicPahtFailure(error: event.error));
        return;
      }

      emit(PublicPahtSuccess(
          paht: event.paht,
          offset: event.offset,
          hasReachedMax: (event.paht ?? []).length < 10 ? true : false,
          error: event.error));
      return;
    }

    if (event is ListPublicPahtFetchingEvent) {
      if (currentState is PublicPahtFailure ||
          currentState is PublicPahtSuccess && (currentState.paht == null)) {
        emit(PublicPahtLoading());
      }

      try {
        if (currentState is PublicPahtFailure ||
            currentState is DeletePersonalPahtFailure ||
            currentState is PublicPahtInitial &&
                !_hasReachedMax(currentState)) {
          await Future.delayed(Duration(milliseconds: 500));
          getListPublicPaht(PahtParams(
                  limit: 10,
                  offset: 0,
                  status: 0,
                  userName: userName,
                  isApproveAble: event.isApproveAble,
                  isSaled: event.isSaled))
              .then((value) {
            add(ListPublicPahtFetchedEvent(offset: 0, paht: value.cast<PahtModel>()));
          }).catchError((err) {
            add(ListPublicPahtFetchedEvent(
                offset: 0, paht: [], error: (err as dynamic).message?.toString()));
          });
        } else if (currentState is PublicPahtSuccess &&
            !_hasReachedMax(currentState)) {
          int nextOffset = (currentState.offset ?? 0) + 1;
          List<PahtModel> listPublicPaht = (await getListPublicPaht(PahtParams(
              limit: 10,
              offset: nextOffset,
              status: 0,
              userName: userName,
              isApproveAble: event.isApproveAble,
              isSaled: event.isSaled))).cast<PahtModel>();

          emit(listPublicPaht.isEmpty
              ? currentState.copyWith(
                  hasReachedMax: true, offset: currentState.offset)
              : PublicPahtSuccess(
                  paht: (currentState.paht ?? []) + listPublicPaht,
                  offset: nextOffset,
                  hasReachedMax:
                      listPublicPaht.isNotEmpty && listPublicPaht.length == 10
                          ? false
                          : true,
                ));
        } else {
          if (currentState is PublicPahtSuccess &&
              _hasReachedMax(currentState)) {
            emit(PublicPahtSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
            ));
            return;
          }
        }
      } catch (error) {
        if (currentState is PublicPahtSuccess) {
          emit(PublicPahtSuccess(
            paht: currentState.paht,
            offset: currentState.offset,
            hasReachedMax: true,
          ));
        } else if (currentState is PublicPahtRefreshSuccess) {
          emit(PublicPahtSuccess(
            paht: currentState.paht,
            offset: currentState.offset,
            hasReachedMax: true,
          ));
        } else
          emit(PublicPahtFailure(error: (error as dynamic).message?.toString()));
      }
    }


    if (event is PublicPahtRefreshRequestedEvent) {
      if (event.type == 1) {
        emit(PublicPahtLoading());
      }

      try {
        List<PahtModel> listPublicPaht = (await getListPublicPaht(PahtParams(
            limit: 10,
            offset: 0,
            status: 0,
            userName: userName,
            isApproveAble: event.isApproveAble,
            isSaled: event.isSaled))).cast<PahtModel>();

        emit(PublicPahtRefreshSuccess(
            paht: listPublicPaht,
            offset: 0,
            hasReachedMax: listPublicPaht.length < 10 ? true : false));

        emit(PublicPahtSuccess(
            paht: listPublicPaht,
            offset: 0,
            hasReachedMax: listPublicPaht.length < 10 ? true : false));
        return;
      } catch (error) {
        if (currentState is PublicPahtSuccess) {
          emit(PublicPahtSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
              error: (error as dynamic).message?.toString()));
        } else if (currentState is PublicPahtRefreshSuccess) {
          emit(PublicPahtSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
              error: (error as dynamic).message?.toString()));
        } else {
          print(error);
          emit(PublicPahtFailure(error: (error as dynamic).message?.toString()));
        }
      }
    }

    if (event is DeleteButtonEvent) {
      try {
        await deletePaht(event.id ?? "");
        emit(DeletePersonalPahtSuccess());
        List<PahtModel> results = (await getListPublicPaht(PahtParams(offset: 0, limit: 10, status: 0, userName: userName))).cast<PahtModel>();

        emit(PublicPahtSuccess(
            offset: 0,
            paht: results,
            hasReachedMax: results.length < 10 ? true : false));
      } catch (error) {
        emit(DeletePersonalPahtFailure(error: (error as dynamic).message?.toString()));
      }
    }

    if (event is ReloadListEvent) {
      try {
        emit(DeletePersonalPahtSuccess());
        List<PahtModel> results = (await getListPublicPaht(PahtParams(
            offset: 0,
            limit: 10,
            status: 0,
            userName: userName,
            isApproveAble: event.isApproveAble,
            isSaled: event.isSaled))).cast<PahtModel>();

        emit(PublicPahtSuccess(
            offset: 0,
            paht: results,
            hasReachedMax: results.length < 10 ? true : false));
      } catch (error) {
        emit(DeletePersonalPahtFailure(error: error));
      }
    }


    if (event is ListCKBGFetchedEvent) {
      if (event.error != null) {
        emit(PublicPahtFailure(error: event.error));
        return;
      }

      emit(ListCKBGSuccess(
          paht: event.paht,
          offset: event.offset,
          hasReachedMax: (event.paht ?? []).length < 100 ? true : false,
          error: event.error));
      return;
    }

    if (event is ListCKBGFetchingEvent) {
      if (currentState is PublicPahtFailure ||
          currentState is ListCKBGSuccess && (currentState.paht == null)) {
        emit(PublicPahtLoading());
      }

      try {
        PahtRepositoryImpl repo = PahtRepositoryImpl(localDataSource: singleton(),
          networkInfo: singleton(),
          remoteDataSource: singleton(),);
        if (currentState is PublicPahtFailure ||
            currentState is DeletePersonalPahtFailure ||
            currentState is PublicPahtInitial &&
                !_hasReachedMaxCKBG(currentState)) {
          await Future.delayed(Duration(milliseconds: 200));

          repo.getListCKBG(PahtParams(
              limit: 100,
              offset: 0,
              status: 0,
              userName: userName, ))
              .then((value) {
            add(ListCKBGFetchedEvent(offset: 0, paht: value.cast<CKBGModel>()));
          }).catchError((err) {
            add(ListCKBGFetchedEvent(
                offset: 0, paht: [], error: (err as dynamic).message?.toString()));
          });
        } else if (currentState is ListCKBGSuccess  &&
            !_hasReachedMaxCKBG(currentState)) {
          int nextOffset = (currentState.offset ?? 0) + 1;
          List<CKBGModel> listPublicPaht = (await repo.getListCKBG(PahtParams(
              limit: 100,
              offset: nextOffset,
              status: 0,
              userName: userName))).cast<CKBGModel>();

          emit(listPublicPaht.isEmpty
              ? currentState.copyWith(
              hasReachedMax: true, offset: currentState.offset)
              : ListCKBGSuccess(
            paht: (currentState.paht ?? []) + listPublicPaht,
            offset: nextOffset,
            hasReachedMax:
            listPublicPaht.isNotEmpty && listPublicPaht.length == 100
                ? false
                : true,
          ));
        } else {
          if (currentState is ListCKBGSuccess &&
              _hasReachedMaxCKBG(currentState)) {
            emit(ListCKBGSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
            ));
            return;
          }
        }
      } catch (error) {
        if (currentState is ListCKBGSuccess) {
          emit(ListCKBGSuccess(
            paht: currentState.paht,
            offset: currentState.offset,
            hasReachedMax: true,
          ));
        } else if (currentState is CKBGRefreshSuccess) {
          emit(ListCKBGSuccess(
            paht: currentState.paht,
            offset: currentState.offset,
            hasReachedMax: true,
          ));
        } else
          emit(PublicPahtFailure(error: (error as dynamic).message?.toString()));
      }
    }

    if (event is CKBGRefreshRequestedEvent) {
      if (event.type == 1) {
        emit(PublicPahtLoading());
      }

      PahtRepositoryImpl repo = PahtRepositoryImpl(localDataSource: singleton(),
        networkInfo: singleton(),
        remoteDataSource: singleton(),);

      try {
        List<CKBGModel> listPublicPaht = (await repo.getListCKBG(PahtParams(
            limit: 100,
            offset: 0,
            status: 0,
            userName: userName))).cast<CKBGModel>();

        emit(CKBGRefreshSuccess(
            paht: listPublicPaht,
            offset: 0,
            hasReachedMax: listPublicPaht.length < 100 ? true : false));

        emit(ListCKBGSuccess(
            paht: listPublicPaht,
            offset: 0,
            hasReachedMax: listPublicPaht.length < 100 ? true : false));
        return;
      } catch (error) {
        if (currentState is ListCKBGSuccess) {
          emit(ListCKBGSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
              error: (error as dynamic).message?.toString()));
        } else if (currentState is CKBGRefreshSuccess) {
          emit(ListCKBGSuccess(
              paht: currentState.paht,
              offset: currentState.offset,
              hasReachedMax: true,
              error: (error as dynamic).message?.toString()));
        } else {
          print(error);
          emit(PublicPahtFailure(error: (error as dynamic).message?.toString()));
        }
      }
    }

    if (event is DeleteCKBGEvent) {
      try {
        PahtRepositoryImpl repo = PahtRepositoryImpl(localDataSource: singleton(),
          networkInfo: singleton(),
          remoteDataSource: singleton(),);
        await repo.deleteCKBG(event.id ?? 0);
        emit(DeletePersonalPahtSuccess());
        List<CKBGModel> results = (await repo.getListCKBG(PahtParams(offset: 0, limit: 100, status: 0, userName: userName))).cast<CKBGModel>();

        emit(ListCKBGSuccess(
            offset: 0,
            paht: results,
            hasReachedMax: results.length < 100 ? true : false));
      } catch (error) {
        emit(DeletePersonalPahtFailure(error: (error as dynamic).message?.toString()));
      }
    }

  }
}
