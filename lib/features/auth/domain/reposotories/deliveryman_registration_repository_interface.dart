import 'package:zapitly_store_at_door/api/api_client.dart';
import 'package:zapitly_store_at_door/features/auth/domain/models/delivery_man_body.dart';
import 'package:zapitly_store_at_door/interfaces/repository_interface.dart';

abstract class DeliverymanRegistrationRepositoryInterface
    extends RepositoryInterface {
  @override
  Future getList(
      {int? offset, int? zoneId, bool isZone = true, bool isVehicle = false});
  Future<bool> registerDeliveryMan(
      DeliveryManBody deliveryManBody, List<MultipartBody> multiParts);
}
