import 'package:get/get_connect/http/src/response/response.dart';
import 'package:zapitly_store_at_door/interfaces/repository_interface.dart';

abstract class LoyaltyRepositoryInterface extends RepositoryInterface {
  Future<Response> pointToWallet({int? point});
}
