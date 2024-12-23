import 'package:zapitly_store_at_door/common/enums/data_source_enum.dart';
import 'package:zapitly_store_at_door/interfaces/repository_interface.dart';

abstract class CampaignRepositoryInterface implements RepositoryInterface {
  @override
  Future getList(
      {int? offset,
      bool isBasicCampaign = false,
      bool isItemCampaign = false,
      DataSourceEnum source});
}
