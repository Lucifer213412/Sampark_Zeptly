import 'package:zapitly_store_at_door/interfaces/repository_interface.dart';
import 'package:zapitly_store_at_door/util/html_type.dart';

abstract class HtmlRepositoryInterface extends RepositoryInterface {
  Future<dynamic> getHtmlText(HtmlType htmlType);
}
