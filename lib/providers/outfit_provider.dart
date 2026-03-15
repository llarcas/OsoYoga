import 'package:flutter/material.dart';
import '../models/outfit.dart';
import '../database/database_helper.dart';

class OutfitProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Outfit> _outfits = [];
  bool _isLoading = false;

  List<Outfit> get outfits => _outfits;
  bool get isLoading => _isLoading;

  Future<void> loadOutfits() async {
    _isLoading = true;
    notifyListeners();

    _outfits = await _db.getAllOutfits();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addOutfit(Outfit outfit) async {
    await _db.insertOutfit(outfit);
    _outfits.insert(0, outfit);
    notifyListeners();
  }

  Future<void> updateOutfit(Outfit outfit) async {
    await _db.updateOutfit(outfit);
    final index = _outfits.indexWhere((o) => o.id == outfit.id);
    if (index != -1) {
      _outfits[index] = outfit;
      notifyListeners();
    }
  }

  Future<void> deleteOutfit(String id) async {
    await _db.deleteOutfit(id);
    _outfits.removeWhere((o) => o.id == id);
    notifyListeners();
  }

  /// Remove references to a deleted clothing item from all outfits
  Future<void> removeItemFromOutfits(String clothingItemId) async {
    for (final outfit in _outfits) {
      if (outfit.clothingItemIds.contains(clothingItemId)) {
        final updated = outfit.copyWith(
          clothingItemIds: outfit.clothingItemIds
              .where((id) => id != clothingItemId)
              .toList(),
        );
        await _db.updateOutfit(updated);
        final index = _outfits.indexWhere((o) => o.id == outfit.id);
        if (index != -1) _outfits[index] = updated;
      }
    }
    notifyListeners();
  }
}
