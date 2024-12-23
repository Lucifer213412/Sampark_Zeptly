import 'package:zapitly_store_at_door/common/enums/data_source_enum.dart';
import 'package:zapitly_store_at_door/features/home/domain/models/advertisement_model.dart';
import 'package:zapitly_store_at_door/interfaces/repository_interface.dart';

abstract class AdvertisementRepositoryInterface extends RepositoryInterface {
  @override
  Future<List<AdvertisementModel>?> getList(
      {int? offset, DataSourceEnum source = DataSourceEnum.client});
}
