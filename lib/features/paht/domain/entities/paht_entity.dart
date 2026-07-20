import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class PahtEntity extends Equatable {
  int? quotationID;
  String? quotationNumber;
  String? cusName;
  String? cusAddress;
  String? cusPhone;
  String? createUserCode;
  int? type;
  int? status;
  int? totalPrice;
  String? modifyDate;
  String? quotationDate;
  String? createUserFullName;
  String? fileName;
  String? saledDate;
  String? note;
  bool? isInvalid;
  String? quotationUserName;
  PahtEntity(
      {this.quotationID,
      this.quotationNumber,
      this.cusName,
      this.cusAddress,
      this.cusPhone,
      this.createUserCode,
      this.status,
      this.totalPrice,
      this.type,
      this.modifyDate,
      this.createUserFullName,
      this.fileName,
        this.quotationDate,
      this.saledDate,
      this.note,
      this.isInvalid,
      this.quotationUserName });

  Map<String, dynamic> toJson() {
    return {};
  }

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
