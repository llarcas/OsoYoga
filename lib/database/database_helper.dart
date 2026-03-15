import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'wardrobe.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE clothing_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category INTEGER NOT NULL,
        color TEXT NOT NULL,
        size TEXT,
        brand TEXT,
        imagePath TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE outfits (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        clothingItemIds TEXT NOT NULL,
        notes TEXT,
        occasion TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // ─── Clothing Items ───────────────────────────────────────────────────────

  Future<void> insertClothingItem(ClothingItem item) async {
    final db = await database;
    await db.insert(
      'clothing_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateClothingItem(ClothingItem item) async {
    final db = await database;
    await db.update(
      'clothing_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteClothingItem(String id) async {
    final db = await database;
    await db.delete('clothing_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ClothingItem>> getAllClothingItems() async {
    final db = await database;
    final maps = await db.query('clothing_items', orderBy: 'createdAt DESC');
    return maps.map((m) => ClothingItem.fromMap(m)).toList();
  }

  Future<List<ClothingItem>> getClothingItemsByCategory(
      ClothingCategory category) async {
    final db = await database;
    final maps = await db.query(
      'clothing_items',
      where: 'category = ?',
      whereArgs: [category.index],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => ClothingItem.fromMap(m)).toList();
  }

  // ─── Outfits ──────────────────────────────────────────────────────────────

  Future<void> insertOutfit(Outfit outfit) async {
    final db = await database;
    await db.insert(
      'outfits',
      outfit.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateOutfit(Outfit outfit) async {
    final db = await database;
    await db.update(
      'outfits',
      outfit.toMap(),
      where: 'id = ?',
      whereArgs: [outfit.id],
    );
  }

  Future<void> deleteOutfit(String id) async {
    final db = await database;
    await db.delete('outfits', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Outfit>> getAllOutfits() async {
    final db = await database;
    final maps = await db.query('outfits', orderBy: 'createdAt DESC');
    return maps.map((m) => Outfit.fromMap(m)).toList();
  }
}
