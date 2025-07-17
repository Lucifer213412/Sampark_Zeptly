import 'package:zapitly_store_at_door/features/search/domain/models/popular_categories_model.dart';
import 'package:zapitly_store_at_door/features/search/domain/models/search_suggestion_model.dart';
import 'package:zapitly_store_at_door/interfaces/repository_interface.dart';

abstract class SearchRepositoryInterface extends RepositoryInterface {
  Future<bool> saveSearchHistory(List<String> searchHistories);
  List<String> getSearchAddress();
  Future<bool> clearSearchHistory();
  @override
  Future getList(
      {int? offset,
      String? query,
      bool? isStore,
      var storeid, // 👈 add this line

      bool isSuggestedItems = false});
  Future<SearchSuggestionModel?> getSearchSuggestions(String searchText,
      {String? usenewapi, storeid});
  Future<List<PopularCategoryModel?>?> getPopularCategories();
}
