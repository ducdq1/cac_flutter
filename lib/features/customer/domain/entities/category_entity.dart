import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class ProductCategoryEntity extends Equatable {
  int? id;
  String? name;
  String? description;
  String? imageUrl;
  int? type;
  String? code;
  int? selectType;
  ProductCategoryEntity({this.id, this.name, this.description, this.imageUrl,this.type,this.code, this.selectType});

  Map<String, dynamic> toJson() {
    return {};
  }

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
