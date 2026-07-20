import 'package:citizen_app/features/paht/domain/entities/tonkho_entity.dart';

// ignore: must_be_immutable
class TonKhoModel extends TonKhoEntity {
  TonKhoModel({
    String? sError,
    double? so_luong,
    String? dvt,
    String? ten_vt,
  }) : super(sError: sError, so_luong: so_luong, dvt: dvt, ten_vt: ten_vt);

  factory TonKhoModel.fromJson(Map json) {
    return TonKhoModel(
      sError: json['sError'],
      so_luong: json['so_luong'],
      dvt: json['dvt'],
      ten_vt: json['ten_vt'],
    );
  }
}
