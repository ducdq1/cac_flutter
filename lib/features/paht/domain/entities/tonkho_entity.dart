import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class TonKhoEntity extends Equatable {
  String? sError;
  double? so_luong;
  String? dvt;
  String? ten_vt;

  TonKhoEntity({this.sError, this.so_luong,this.dvt,this.ten_vt});

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
