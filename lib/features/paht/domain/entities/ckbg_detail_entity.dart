import 'package:citizen_app/features/paht/domain/entities/image_entity.dart';
import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class CKBGDetailEntity extends Equatable {
  int? ckbgId;
  int? ckbgDetailId;
  int? productId;
  String? productName;
  String? productCode;
  int? price;
  double? value;
  double? amount;
  int? attachId;
  ImageEntity? image;
  String? note;
  String? unit;
  int? percent;
  DateTime? pickDate;
  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();

  CKBGDetailEntity({
      this.ckbgId,
      this.ckbgDetailId,
      this.productId,
      this.productName,
      this.productCode,
      this.price,
      this.value,
      this.amount,
      this.attachId,
      this.image,
      this.note,
      this.unit,
      this.pickDate,
  this.percent});
}
