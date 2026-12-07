import 'package:flutter/foundation.dart';
import '../../data/local_repository.dart';
import '../../data/menu.dart';

enum MenuSort { featured, price, rating }

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this.repo) : favorites = repo.favorites;
  final LocalRepository repo;
  final List<String> categories = ['All', 'Combos', 'Sliders', 'Classic'];
  int selectedCategoryIndex = 0;
  String query = '';
  MenuSort sort = MenuSort.featured;
  Set<String> favorites;
  List<Burger> products(bool savedOnly) {
    final results = menu
        .where(
          (b) => savedOnly
              ? favorites.contains(b.id)
              : (selectedCategoryIndex == 0 ||
                        b.category == categories[selectedCategoryIndex]) &&
                    '${b.name} ${b.variety}'.toLowerCase().contains(
                      query.toLowerCase().trim(),
                    ),
        )
        .toList();
    if (sort == MenuSort.price) {
      results.sort((a, b) => a.cents.compareTo(b.cents));
    }
    if (sort == MenuSort.rating) {
      results.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return results;
  }

  void changeCategory(int index) {
    selectedCategoryIndex = index;
    notifyListeners();
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }

  void changeSort(MenuSort value) {
    sort = value;
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final updated = {...favorites};
    if (!updated.remove(id)) updated.add(id);
    favorites = updated;
    notifyListeners();
    await repo.saveFavorites(updated);
  }
}
