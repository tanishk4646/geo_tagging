
import 'package:flutter/material.dart';
import '../../data/local/db_helper.dart';
import '../../data/models/tree_model.dart';
import 'api_client.dart';

class TreeProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient(); //atharwa
  List<TreeModel> _trees = [];
  bool _loading = false;

  List<TreeModel> get trees => _trees;
  bool get isLoading => _loading;
  set isLoading(bool value) => _loading = value; // ✅ FIXED: Add setter

  TreeProvider() {
    //refresh();
    _init();
  }

  Future<void> _init() async {
  print('🌱 TreeProvider._init START');
  await DBHelper.instance.checkDatabaseSchema();
  // await DBHelper.instance.shrinkTreesTableOnce();
  await loadTreesFromDB(); // purely local
  await DBHelper.instance.debugPrintAllStatuses();
  print('🌱 TreeProvider._init END _trees.length=${_trees.length}');
}


  //atharwa
  Future<void> fetchMyTrees() async {
    try {
      print('🌳 TreeProvider: Fetching trees from backend...');
      _trees = await _apiClient.fetchMyTrees(limit: 1000);
      print('🌳 TreeProvider: Loaded ${_trees.length} trees');
      notifyListeners();
    } catch (e) {
      print('🌳 TreeProvider: Fetch failed: $e');
      _trees = [];
      notifyListeners();
    }
  }

Future<void> refresh() async {
  print('🔄 TreeProvider.refresh() START');
  _loading = true;
  notifyListeners();

  try {
    final trees = await DBHelper.instance.getPendingTrees(); // ✅ only pending [file:13]
    print('📊 TreeProvider.refresh got ${trees.length} pending trees from DB');
    _trees = trees;
    _trees.sort((a, b) => (b.createdAt ?? DateTime(1970))
        .compareTo(a.createdAt ?? DateTime(1970)));
    print('✅ TreeProvider.refresh final _trees.length=${_trees.length}');
  } catch (e) {
    print('❌ TreeProvider.refresh ERROR: $e');
    _trees = [];
  } finally {
    _loading = false;
    notifyListeners();
    print('🔄 TreeProvider.refresh() END');
  }
}


  // ✅ FIXED: Safe null handling + LIMIT
  Future<void> loadTreesFromDB() async {
    print('📦 TreeProvider.loadTreesFromDB() START');
    try {
      _loading = true;  // ✅ FIXED: Direct field access
      notifyListeners();

      final trees = await DBHelper.instance.getAllTrees(limit: 50);
      print('📊 TreeProvider.loadTreesFromDB got ${trees.length} trees');

      _trees = trees;
      _trees.sort((a, b) => (b.createdAt ?? DateTime(1970))
          .compareTo(a.createdAt ?? DateTime(1970)));

      print('✅ TreeProvider.loadTreesFromDB final _trees.length=${_trees.length}');
      notifyListeners();
    } catch (e) {
      print('❌ loadTreesFromDB error: $e');
      _trees = [];
    } finally {
      _loading = false;
      notifyListeners();
      print('📦 TreeProvider.loadTreesFromDB() END');
    }
  }

  Future<void> addTree(TreeModel tree) async {
    tree.createdAt ??= DateTime.now();  // ✅ Safe null handling
    tree.status = SyncStatus.pending;
    await DBHelper.instance.insertTree(tree);
    await refresh();
  }

  Future<void> updateTree(TreeModel tree) async {
    tree.updatedAt ??= DateTime.now();  // ✅ Safe null handling
    await DBHelper.instance.updateTree(tree);
    await refresh();
  }

  Future<void> deleteTree(int id) async {
    await DBHelper.instance.deleteTree(id);
    await refresh();
  }

  Future<List<TreeModel>> getPendingTrees() async {
    return DBHelper.instance.getPendingTrees();
  }

  Future<void> markAsSynced(int localId, {dynamic serverId}) async {
    try {
      final tree = _trees.firstWhere((t) => t.id == localId);
      tree.serverId = serverId?.toString();
      tree.status = SyncStatus.synced;
      tree.updatedAt ??= DateTime.now();  // ✅ Safe null handling
      await DBHelper.instance.updateTree(tree);
      await refresh();
    } catch (e) {
      debugPrint("Error marking tree as synced: $e");
    }
  }

  // ✅ FIXED: Perfect sync with safe null handling
  // Future<void> syncTreesFromServer() async {
  //   print('🔄 === syncTreesFromServer START ===');
  //   _loading = true;
  //   notifyListeners();
  //
  //   try {
  //     final api = ApiClient();
  //     final serverTrees = await api.fetchMyTrees(limit: 100);
  //     print('📡 syncTreesFromServer: got ${serverTrees.length} server trees');
  //
  //     final pendingTrees = await DBHelper.instance.getPendingTrees();
  //     print('📱 syncTreesFromServer: got ${pendingTrees.length} pending trees');
  //
  //     // Save server trees to DB (BLOB conversion in upsertTree)
  //     for (final sTree in serverTrees) {
  //       sTree.status = SyncStatus.synced;
  //       sTree.createdAt ??= DateTime.now();  // ✅ Safe null handling
  //       print('💾 upsertTree server tree id=${sTree.serverId} species=${sTree.species}');
  //       await DBHelper.instance.upsertTree(sTree);
  //     }
  //
  //     // ✅ CRITICAL: Load from DB with LIMIT
  //     final dbTrees = await DBHelper.instance.getAllTrees(limit: 50);
  //     print('📊 DBHelper.getAllTrees() returned ${dbTrees.length} rows');
  //
  //     _trees = dbTrees
  //       ..sort((a, b) => (b.createdAt ?? DateTime(1970))
  //           .compareTo(a.createdAt ?? DateTime(1970)));
  //
  //     print('✅ syncTreesFromServer final _trees.length=${_trees.length}');
  //     notifyListeners();
  //   } catch (e, st) {
  //     print('💥 syncTreesFromServer ERROR: $e');
  //     print('💥 stack: $st');
  //     await loadTreesFromDB();  // Fallback
  //   } finally {
  //     _loading = false;
  //     notifyListeners();
  //     print('🔄 === syncTreesFromServer END ===');
  //   }
  // }
  


  // Future<void> syncTreesFromServer() async {
  //   print('🔄 === syncTreesFromServer START ===');
  //   _loading = true;
  //   notifyListeners();
  //
  //   try {
  //     final api = ApiClient();
  //     final serverTrees = await api.fetchMyTrees(limit: 100);
  //     print('📡 Got ${serverTrees.length} server trees');
  //
  //     // Save server trees
  //     for (final sTree in serverTrees) {
  //       sTree.status = SyncStatus.synced;
  //       sTree.createdAt ??= DateTime.now();
  //       print('💾 upserting: ${sTree.species}');
  //       await DBHelper.instance.upsertTree(sTree);
  //     }
  //
  //     // ✅ CRITICAL: Wait + reload
  //     await Future.delayed(Duration(milliseconds: 500));
  //
  //     // ✅ RELOAD WITH DEBUG
  //     final dbTrees = await DBHelper.instance.getAllTrees(limit: 50);
  //     print('📊 === LOADED ${dbTrees.length} FROM DB ===');
  //
  //     _trees = dbTrees
  //       ..sort((a, b) => (b.createdAt ?? DateTime(1970)).compareTo(a.createdAt ?? DateTime(1970)));
  //
  //     print('✅ FINAL _trees.length=${_trees.length}');
  //     notifyListeners();
  //   } catch (e, st) {
  //     print('💥 syncTreesFromServer ERROR: $e');
  //     print('💥 Stack: $st');
  //     await loadTreesFromDB();  // Fallback
  //   } finally {
  //     _loading = false;
  //     notifyListeners();
  //     print('🔄 === syncTreesFromServer END ===');
  //   }
  // }
  Future<void> syncTreesFromServer() async {
    print('🔄 === syncTreesFromServer START ===');
    _loading = true;
    notifyListeners();

    try {
      final api = ApiClient();
      final serverTrees = await api.fetchMyTrees(limit: 100);
      print('📡 Got ${serverTrees.length} server trees');

      for (final sTree in serverTrees) {
        sTree.status = SyncStatus.synced;
        sTree.createdAt ??= DateTime.now();
        print('💾 upserting: ${sTree.species}');
        await DBHelper.instance.upsertTree(sTree);
      }

      await refresh();                     // <-- single place to load + sort from DB
    } catch (e, st) {
      print('💥 syncTreesFromServer ERROR: $e');
      print('💥 Stack: $st');
      await loadTreesFromDB();
    } finally {
      _loading = false;
      notifyListeners();
      print('🔄 === syncTreesFromServer END ===');
    }
  }



  Future<void> addOrUpdateTree(TreeModel tree) async {
    if (tree.id != null) {
      await updateTree(tree);
    } else {
      await addTree(tree);
    }
  }

  Future<void> updateTreeOnServer(TreeModel tree) async {
    final api = ApiClient();
    if (tree.serverId == null) throw Exception('No server ID for update');
    await api.updateTree(tree.serverId!, tree);
  }

  Future<void> updateTreeLocally(TreeModel tree) async {
    tree.updatedAt ??= DateTime.now();  // ✅ Safe null handling
    await DBHelper.instance.updateTree(tree);
    await refresh();
  }



  Future<void> loadSyncedFromDB() async {
  print('📦 TreeProvider.loadSyncedFromDB START');
  _loading = true;
  notifyListeners();
  try {
    final trees = await DBHelper.instance.getSyncedTrees(limit: 50);
    print('📦 loadSyncedFromDB got ${trees.length} synced trees');
    _trees = trees;
    _trees.sort((a, b) => (b.createdAt ?? DateTime(1970))
        .compareTo(a.createdAt ?? DateTime(1970)));
  } catch (e) {
    print('❌ loadSyncedFromDB error: $e');
    _trees = [];
  } finally {
    _loading = false;
    notifyListeners();
    print('📦 TreeProvider.loadSyncedFromDB END');
  }
}

}
