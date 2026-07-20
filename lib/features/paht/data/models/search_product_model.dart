import 'package:citizen_app/features/paht/data/models/product_model.dart';
import 'package:citizen_app/features/paht/data/models/tonkho_model.dart';

class SearchProductModel {
  List<ProductModel>? lstProduct;
  TonKhoModel? tonKhoModel;

  SearchProductModel({this.lstProduct, this.tonKhoModel});

  factory SearchProductModel.fromJson(Map json) {
    return SearchProductModel(
     tonKhoModel: json['tonKho'] ==null ? TonKhoModel() : TonKhoModel.fromJson(json['tonKho']),
      lstProduct : json['lstProduct'] == null
          ? []
          : json['lstProduct'].map<ProductModel>((item) {
        ProductModel model = ProductModel.fromJson(item);
        return model;
      }).toList(),
    );
  }
}
