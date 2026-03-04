

// lib/data/local/db_helper.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
//import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // For BLOB support
import 'package:path/path.dart';
import '../models/tree_model.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;
  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'trees_db.db');

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE trees (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      serverId TEXT,
      userId TEXT,
      species TEXT NOT NULL,
      age TEXT,
      condition TEXT,
      notes TEXT,
      latitude REAL NOT NULL,
      longitude REAL NOT NULL,
      photoPath TEXT,
      photoBlob BLOB,
      photoUrl TEXT,
      diameter REAL,
      height REAL,
      locationName TEXT,
      health TEXT,
      status TEXT DEFAULT 'pending',
      createdAt TEXT NOT NULL,
      updatedAt TEXT,
      UNIQUE(serverId) ON CONFLICT REPLACE
    )
    ''');
    print('✅ Database created with BLOB support');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('🔄 Upgrading database from version $oldVersion to $newVersion');

    if (oldVersion < 2) {
      try { await db.execute("ALTER TABLE trees ADD COLUMN serverId TEXT"); print('✅ Added serverId'); } catch (e) {}
      try { await db.execute("ALTER TABLE trees ADD COLUMN userId TEXT"); print('✅ Added userId'); } catch (e) {}
    }

    if (oldVersion < 3) {
      try { await db.execute("ALTER TABLE trees ADD COLUMN status TEXT DEFAULT 'pending'"); print('✅ Added status TEXT'); } catch (e) {}
    }

    if (oldVersion < 4) {
      try { await db.execute("ALTER TABLE trees ADD COLUMN diameter REAL"); print('✅ Added diameter'); } catch (e) {}
      try { await db.execute("ALTER TABLE trees ADD COLUMN height REAL"); print('✅ Added height'); } catch (e) {}
      try { await db.execute("ALTER TABLE trees ADD COLUMN locationName TEXT"); print('✅ Added locationName'); } catch (e) {}
      try { await db.execute("ALTER TABLE trees ADD COLUMN health TEXT"); print('✅ Added health'); } catch (e) {}
    }

    if (oldVersion < 5) {
      try { await db.execute("ALTER TABLE trees ADD COLUMN photoBlob BLOB"); print('✅ Added photoBlob BLOB'); } catch (e) {}
      try { await db.execute("ALTER TABLE trees ADD COLUMN photoUrl TEXT"); print('✅ Added photoUrl TEXT'); } catch (e) {}
    }
  }

  Future<int> insertTree(TreeModel tree) async {
    final db = await database;
    print('DB path for insert: ${db.path}');

    // ✅ FIXED: Safe null handling for toMapForDB()
    final treeMap = tree.toMapForDB();
    treeMap['createdAt'] = treeMap['createdAt'] ?? DateTime.now().toIso8601String();
    treeMap['updatedAt'] = treeMap['updatedAt'] ?? DateTime.now().toIso8601String();

    print('📝 Inserting tree: ${treeMap['species']}');
    return await db.insert('trees', treeMap);
  }



  Future<void> upsertTree(TreeModel tree) async {
    final db = await database;

    Uint8List? photoBlob;
    String? photoUrlShort;

    if (tree.photoUrl != null && tree.photoUrl!.startsWith('data:image')) {
      try {
        final base64Data = tree.photoUrl!.split(',')[1];
        photoBlob = base64Decode(base64Data);
        photoUrlShort = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        print('Photo converted to BLOB: ${photoBlob.lengthInBytes} bytes');
      } catch (e) {
        print('Photo decode failed $e');
        photoUrlShort = tree.photoUrl;
      }
    } else {
      photoUrlShort = tree.photoUrl;
    }

    final treeMap = {
      'serverId': tree.serverId,
      'userId': tree.userId,
      'species': tree.species,
      'age': tree.age,
      'condition': tree.condition,
      'notes': tree.notes,
      'latitude': tree.latitude,
      'longitude': tree.longitude,
      'photoPath': tree.photoPath,
      'photoBlob': photoBlob,
      'photoUrl': photoUrlShort,
      'diameter': tree.diameter,
      'height': tree.height,
      'locationName': tree.locationName,
      'health': tree.health,
      'status': tree.status.toString().split('.').last,
      'createdAt': tree.createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': tree.updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };

    await db.insert(
      'trees',
      treeMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    print('upsertTree server tree id${tree.serverId} species${tree.species} '
        'photoUrl.length=${photoUrlShort?.length ?? 0}');
  }

  Future<void> debugPrintAllStatuses() async {
  final db = await database;
  final rows = await db.rawQuery('SELECT id, species, status FROM trees');
  print('🔎 DB STATUS DUMP: ${rows.length} rows');
  for (final r in rows) {
    print('   id=${r['id']} species=${r['species']} status=${r['status']}');
  }
}


  //atharwa sync
  Future<List<TreeModel>> getAllTrees({int limit = 50, int offset = 0}) async {
  final db = await database;
  try {
    print('🔍 === DB getAllTrees START === limit=$limit offset=$offset');
    print('🔍 DB path: ${db.path}');

    final result = await db.rawQuery('''
      SELECT 
        id,
        serverId,
        userId,
        species,
        age,
        condition,
        notes,
        latitude,
        longitude,
        photoPath,
        /* DO NOT select photoBlob here */
        /* Trim photoUrl to a small string */
        substr(photoUrl, 1, 255) AS photoUrl,
        diameter,
        height,
        locationName,
        health,
        status,
        createdAt,
        updatedAt
      FROM trees
      ORDER BY datetime(createdAt) DESC
      LIMIT ? OFFSET ?
    ''', [limit, offset]);

    print('📊 getAllTrees rows.length=${result.length}');
    final trees = result.map((m) => TreeModel.fromMapDB(m)).toList();
    for (final t in trees) {
      print('🌿 getAllTrees row id=${t.id} species=${t.species} status=${t.status}');
    }
    return trees;
  } catch (e) {
    print('💥 getAllTrees TOTAL CRASH: $e');
    return [];
  }
}


  Future<void> shrinkTreesTableOnce() async {
  final db = await database;
  print('✂️ shrinkTreesTableOnce START');
  await db.rawUpdate('UPDATE trees SET photoBlob = NULL');          // ensure no BLOBs
  await db.rawUpdate('UPDATE trees SET photoUrl = substr(photoUrl, 1, 255)');
  await db.rawUpdate('UPDATE trees SET notes = substr(notes, 1, 1000)');
  print('✂️ shrinkTreesTableOnce DONE');
}





  Future<List<TreeModel>> getPendingTrees() async {
    final db = await database;
    try {
      final maps = await db.query(
        'trees',
        where: 'status = ?',
        whereArgs: ['pending'],
      );
      return maps.map((m) => TreeModel.fromMapDB(m)).toList();
    } catch (e) {
      print('❌ Error getting pending trees: $e');
      return [];
    }
  }

  Future<int> updateTree(TreeModel tree) async {
    final db = await database;

    // ✅ FIXED: Safe null handling
    final treeMap = tree.toMapForDB();
    treeMap['updatedAt'] = treeMap['updatedAt'] ?? DateTime.now().toIso8601String();

    return await db.update(
      'trees',
      treeMap,
      where: 'id = ?',
      whereArgs: [tree.id],
    );
  }

  Future<int> deleteTree(int id) async {
    final db = await database;
    return await db.delete('trees', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> resetDatabase() async {
    try {
      Directory documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, 'trees_db.db');
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        print('🗑️ Database file deleted');
      }
      _database = null;
      _database = await initDB();
      print('🆕 Fresh database created');
    } catch (e) {
      print('❌ Error resetting database: $e');
    }
  }

  // ✅ DIAGNOSTIC
  Future<void> checkDatabaseSchema() async {
    final db = await database;
    try {
      final result = await db.rawQuery("PRAGMA table_info(trees)");
      print('📊 Current database schema:');
      for (final column in result) {
        print('  - ${column['name']}: ${column['type']}');
      }
    } catch (e) {
      print('❌ Error checking schema: $e');
    }
  }
  
  Future<List<TreeModel>> getSyncedTrees({int limit = 50, int offset = 0}) async {
  final db = await database;
  try {
    final maps = await db.rawQuery('''
      SELECT
        id, serverId, userId, species, age, condition, notes,
        latitude, longitude, photoPath,
        substr(photoUrl, 1, 255) AS photoUrl,
        diameter, height, locationName, health,
        status, createdAt, updatedAt
      FROM trees
      WHERE status = ?
      ORDER BY datetime(createdAt) DESC
      LIMIT ? OFFSET ?
    ''', ['synced', limit, offset]);
    return maps.map((m) => TreeModel.fromMapDB(m)).toList();
  } catch (e) {
    print('❌ Error getting synced trees: $e');
    return [];
  }
}

}
