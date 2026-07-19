
import 'package:citizen_app/features/address_picker/data/datasources/address_remote_data_source.dart';
import 'package:citizen_app/features/address_picker/domain/entities/address_entity.dart';

import 'interface_address_command.dart';

class DistrictCommand extends InterfaceAddressCommand {
  late AddressRemoteDataSource provider;

  DistrictCommand({required this.provider});

  @override
  Future<List<AddressEntity>> execute(int parentId) async {
    return await provider.fetchDistricts(parentId);
  }
}
