import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class ImageEntity extends Equatable {
  int? attachId;
  String? path;
  String? name;
  ImageEntity({this.attachId, this.path,this.name});

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
