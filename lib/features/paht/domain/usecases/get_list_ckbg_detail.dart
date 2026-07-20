import 'package:citizen_app/core/usecases/usecase.dart';
import 'package:citizen_app/features/paht/data/models/ckbg_detail_model.dart';
import 'package:citizen_app/features/paht/domain/entities/entities.dart';
import 'package:citizen_app/features/paht/domain/repositories/repositories.dart';

class GetCKBGDetail implements UseCase<StatusEntity, int> {
  final PahtRepository repository;

  GetCKBGDetail(this.repository);

  @override
  Future<List<CKBGDetailModel>> call(int id) async {
    return await repository.getListCKBGDetail(id);
  }
}
