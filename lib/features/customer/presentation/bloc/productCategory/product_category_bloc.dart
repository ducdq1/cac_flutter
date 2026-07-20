import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:citizen_app/features/customer/data/models/product_category_model.dart';
import 'package:citizen_app/features/customer/domain/usecases/get_list_product_category.dart';
import 'package:equatable/equatable.dart';

part 'product_category_event.dart';
part 'product_category_state.dart';

class ProductCategoryBloc extends Bloc<ProductCategoryEvent, ProductCategoryState> {
  final GetListProductCategory getListProductCategory;
  ProductCategoryBloc({required this.getListProductCategory})
      : super(ProductCategoryInitial()) {
    on<ProductCategoryEvent>(_onEvent);
  }

  Future<void> _onEvent(ProductCategoryEvent event, Emitter<ProductCategoryState> emit) async {
    if (event is ListProductCategoriesFetching) {
      try {
        emit(ProductCategoryLoading());
        List<ProductCategoryModel> listCategories =
            (await getListProductCategory(event.type ?? 0)).cast<ProductCategoryModel>();
        emit(ProductCategorySuccess(listCategories: listCategories));
      } catch (error) {
        print(error);
        emit(ProductCategoryFailure(error: (error as dynamic).message?.toString()));
      }
    }
  }
}
