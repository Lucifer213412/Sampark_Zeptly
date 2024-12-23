import 'package:zapitly_store_at_door/common/enums/data_source_enum.dart';
import 'package:zapitly_store_at_door/interfaces/repository_interface.dart';

abstract class FlashSaleRepositoryInterface<T> implements RepositoryInterface {
  Future<dynamic> getFlashSale({required DataSourceEnum source});
  Future<dynamic> getFlashSaleWithId(int id, int offset);
}
