
import 'package:citizen_app/core/error/exceptions.dart';
import 'package:citizen_app/core/network/network_request.dart';
import 'package:citizen_app/features/home/data/models/models.dart';
import 'package:http/http.dart' as http;

abstract class AppModuleRemoteDataSource {
  Future<AppModuleModel> getAppModules({int? provinceId, int? userId});
}

class AppModuleRemoteDataSourceImpl implements AppModuleRemoteDataSource {
  final http.Client client;
  final NetworkRequest? networkRequest;
  AppModuleRemoteDataSourceImpl(
      {required this.client, required this.networkRequest});

  @override
  Future<AppModuleModel> getAppModules({int? provinceId, int? userId}) async {
    try {

        List<AppHeaderModel> headers = [
          AppHeaderModel(id: 10,image: 'https://files.viettelmaps.vn/images/pois_collection_app/banner.png',name: 'xin chào, \nMít tờ lép 11 ',link: '',isActive: '1'),
        ];
        List<AppServiceModel> services  = [
          AppServiceModel(id: 1,name: 'Quét mã',isActive: '1',icon: '/icons/icon_menu_bds.png',serviceType: 'PAHT'),
          AppServiceModel(id: 1,name: 'Báo giá',isActive: '1',icon: '/icons/icon_menu_bds.png',serviceType: 'PAHT'),
        ];
        List<AppFooterModel> footers = <AppFooterModel>[];

        AppModuleModel result = AppModuleModel(headers: headers,services: services,footers: footers);

        return result;

    } catch (error) {
      print(error);
      return handleException(error);
    }
  }
}
