import 'package:flutter/material.dart';
import '../models/clothing_item.dart';
import '../database/database_helper.dart';

class WardrobeProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<ClothingItem> _items = [];
  ClothingCategory? _selectedCategory;
  String _searchQuery = '';
  bool _isLoading = false;

  List<ClothingItem> get items => _filteredItems;
  List<ClothingItem> get allItems => _items;
  ClothingCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  List<ClothingItem> get _filteredItems {
    var result = _items;

    if (_selectedCategory != null) {
      result = result.where((i) => i.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((i) {
        return i.name.toLowerCase().contains(query) ||
            (i.brand?.toLowerCase().contains(query) ?? false) ||
            i.color.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  Map<ClothingCategory, int> get itemCountByCategory {
    final map = <ClothingCategory, int>{};
    for (final item in _items) {
      map[item.category] = (map[item.category] ?? 0) + 1;
    }
    return map;
  }

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    _items = await _db.getAllClothingItems();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem(ClothingItem item) async {
    await _db.insertClothingItem(item);
    _items.insert(0, item);
    notifyListeners();
  }

  Future<void> updateItem(ClothingItem item) async {
    await _db.updateClothingItem(item);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      notifyListeners();
    }
  }

  Future<void> deleteItem(String id) async {
    await _db.deleteClothingItem(id);
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void setCategory(ClothingCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  ClothingItem? getItemById(String id) {
    try {
      return _items.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }
}
