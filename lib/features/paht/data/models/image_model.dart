import 'package:citizen_app/features/paht/domain/entities/image_entity.dart';

// ignore: must_be_immutable
class ImageModel extends ImageEntity {
  ImageModel({int? attachId, String? path,String? name})
      : super(attachId: attachId, path: path,name: name);

  factory ImageModel.fromJson(Map json) {
    //MediaModel mediaJson = MediaModel.fromJson(json['mediaUrls']);
    return ImageModel(
      attachId: json['attachId'],
      path: json['attachPath'].toString().endsWith("/") ? json['attachPath'] : json['attachPath'].toString() +"_",
      name: json['attachName'] ,
    );
  }
}
