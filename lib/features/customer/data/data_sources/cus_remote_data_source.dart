import 'dart:async';
import 'dart:convert';

import 'package:citizen_app/core/error/exceptions.dart';
import 'package:citizen_app/core/network/network_request.dart';
import 'package:citizen_app/core/resources/resources.dart';
import 'package:citizen_app/features/customer/data/models/product_category_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:citizen_app/features/customer/data/models/promotion_model.dart';
abstract class CusRemoteDataSource {
  Future<List<PromotionModel>> fetchListPromotions(String name);
  Future<List<ProductCategoryModel>> fetchListProductCategory(int type);

}

class CusRemoteDataSourceImpl implements CusRemoteDataSource {
  final http.Client client;
  final NetworkRequest networkRequest;
  final SharedPreferences? sharedPreferences;

  CusRemoteDataSourceImpl(
      {required this.client,
      required this.networkRequest,
      required this.sharedPreferences});

  @override
  Future<List<ProductCategoryModel>> fetchListProductCategory(type) async{
    try {
      // List<ProductCategoryModel> pros =[];
      // pros.add(ProductCategoryModel(id: 1,
      //     name: "Thiết bị nội thất",
      //     imageUrl: "http://getbehome.com/wp-content/uploads/2017/12/GACH-MEN-OP-LAT.jpg",
      //     type: 0,
      //     description: "Hơn 500 mẫu mã đến từ 20 nhà cung cấp thiết bị hàng đầu thế giới"));
      //
      // pros.add(ProductCategoryModel(id: 1,
      //     name: "Gạch men cao cấp ",
      //     imageUrl: "http://getbehome.com/wp-content/uploads/2017/12/GACH-MEN-OP-LAT.jpg",
      //     type: 1,
      //     description: "Mẫu mã đa dạng, phù hợp với mọi loại thiết kế"));
      //
      // return pros;
      var body = jsonEncode({
      'type' : type});

      final response = await networkRequest.postRequest(
          url: '$base_cus_url_api/productCategory/search', body: body.toString());

      var responseJson = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        //final data = responseJson['data'];

        final listCategories = responseJson['datas'];
        List<ProductCategoryModel> result = listCategories.map<ProductCategoryModel>((item) {
          return ProductCategoryModel.fromJson(item);
        }).toList();

        return result;
      } else {
        throw Exception(responseJson['message']);
      }
    } catch (error) {
      print(error);
      return handleException(error);
    }
  }

  @override
  Future<List<PromotionModel>> fetchListPromotions(String name) async {
    try {
      // List<PromotionModel> pros =[];
      // for(int i=0;i<=20;i++) {
      //   pros.add(PromotionModel(id: 1,
      //       name: "Khuyến mãi đặc biệt",
      //       imageUrl: "",
      //       numberSaleOff: '20%',
      //       description: "Chương tình khuyến mãi từ 10/6 - 12/6 \nGiảm giá 20% thiết bị vệ sinh\nGiảm 100 Gạch men"));
      // }
      // return pros;
      var body = jsonEncode({
        'name': name});
      final response = await networkRequest.postRequest(
          url: '$base_cus_url_api/promotions/search', body: body);
      //print('$vtmaps_baseUrl/place/v1/categories');

      var responseJson = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        //final data = responseJson['datas'];

        final listCategories = responseJson['datas'];
        List<PromotionModel> result = listCategories.map<PromotionModel>((item) {
          return PromotionModel.fromJson(item);
        }).toList();

        return result;
      } else {
        throw Exception(responseJson['message']);
      }
    } catch (error) {
      print(error);
      return handleException(error);
    }
  }
}
