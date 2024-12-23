import 'package:zapitly_store_at_door/common/enums/data_source_enum.dart';
import 'package:zapitly_store_at_door/features/brands/domain/models/brands_model.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';

abstract class BrandsServiceInterface {
  Future<List<BrandModel>?> getBrandList(DataSourceEnum source);
  Future<ItemModel?> getBrandItemList({required int brandId, int? offset});
}
