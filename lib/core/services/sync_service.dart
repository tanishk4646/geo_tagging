
// lib/core/services/sync_service.dart
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/local/db_helper.dart';
import '../../data/models/tree_model.dart';
import 'api_client.dart';
import 'tree_provider.dart';

class SyncService extends ChangeNotifier {
  static final SyncService instance = SyncService._internal();
  SyncService._internal();

  final ApiClient _apiClient = ApiClient();

  bool _isSyncing = false;
  int _syncProgress = 0;
  int _totalItems = 0;
  bool _backgroundSync = true;

  bool get isSyncing => _isSyncing;
  int get syncProgress => _syncProgress;
  int get totalItems => _totalItems;
  bool get backgroundSync => _backgroundSync;

  /// Set background sync setting
  void setBackgroundSync(bool enabled) async {
    _backgroundSync = enabled;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('background_sync', enabled);

    print('Background sync ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Load background sync setting
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _backgroundSync = prefs.getBool('background_sync') ?? true;
      notifyListeners();
    } catch (e) {
      print('Error loading sync settings: $e');
    }
  }

  /// Sync all pending trees to server
  Future<Map<String, int>> syncPendingTrees(TreeProvider treeProvider) async {
    int synced = 0;
    int failed = 0;

    try {
      _isSyncing = true;
      notifyListeners();

      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        _isSyncing = false;
        notifyListeners();
        return {'synced': 0, 'failed': 0, 'offline': 1};
      }

      final pendingTrees = await DBHelper.instance.getPendingTrees();
      _totalItems = pendingTrees.length;

      for (int i = 0; i < pendingTrees.length; i++) {
        final tree = pendingTrees[i];
        _syncProgress = i + 1;
        notifyListeners();

        final result = await syncSingleTree(tree, treeProvider);
        if (result['success'] == true) {
          synced++;
        } else {
          failed++;
          debugPrint('Sync failed for tree ${tree.id}: ${result['error']}');
        }
      }
    } catch (e) {
      print('Sync service error: $e');
      failed++;
    } finally {
      _isSyncing = false;
      _syncProgress = 0;
      _totalItems = 0;
      notifyListeners();
    }

    return {'synced': synced, 'failed': failed};
  }

  /// Sync a single tree with comprehensive error handling
  Future<Map<String, dynamic>> syncSingleTree(TreeModel tree, TreeProvider treeProvider) async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        return {
          'success': false,
          'error': 'No internet connection available',
        };
      }

      if (tree.status == SyncStatus.synced) {
        return {
          'success': true,
          'message': 'Tree is already synced',
          'serverId': tree.serverId,
        };
      }

      print('📤 Syncing tree: ${tree.species} (ID: ${tree.id})');

      final response = await _apiClient.uploadTreesync(tree);

      if (response.containsKey('id') || response.containsKey('serverId') || response.containsKey('tree_id')) {
        final serverId = response['id']?.toString() ??
            response['serverId']?.toString() ??
            response['tree_id']?.toString();

        if (serverId != null) {
          print('✅ Tree uploaded successfully. Server ID: $serverId');

          await treeProvider.markAsSynced(
            tree.id!,
            serverId: int.tryParse(serverId),
          );

          return {
            'success': true,
            'serverId': serverId,
            'message': 'Tree synced successfully',
          };
        } else {
          print('⚠️ Server response missing ID field');
          return {
            'success': false,
            'error': 'Server response missing ID field',
          };
        }
      } else {
        print('❌ Invalid server response: $response');
        return {
          'success': false,
          'error': 'Invalid server response format',
        };
      }
    } on DioException catch (e) {
      print('🌐 Network error syncing tree: ${e.message}');

      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final responseData = e.response!.data;

        switch (statusCode) {
          case 401:
            return {
              'success': false,
              'error': 'Authentication failed. Please login again.',
            };
          case 403:
            return {
              'success': false,
              'error': 'Permission denied. Check your access rights.',
            };
          case 413:
            return {
              'success': false,
              'error': 'File too large. Please use a smaller image.',
            };
          case 422:
            return {
              'success': false,
              'error': 'Invalid data format. ${responseData?['message'] ?? ''}',
            };
          case 500:
            return {
              'success': false,
              'error': 'Server error. Please try again later.',
            };
          default:
            return {
              'success': false,
              'error': 'HTTP $statusCode: ${e.message}',
            };
        }
      } else {
        return {
          'success': false,
          'error': 'Network error: ${e.message ?? 'Connection failed'}',
        };
      }
    } catch (e) {
      print('💥 Unexpected error syncing tree: $e');
      return {
        'success': false,
        'error': 'Sync failed: ${e.toString()}',
      };
    }
  }

  /// Batch sync multiple trees
  Future<Map<String, dynamic>> syncMultipleTrees(
      List<TreeModel> trees,
      TreeProvider treeProvider, {
        Function(int current, int total)? onProgress,
      }) async {
    int synced = 0;
    int failed = 0;
    List<String> errors = [];

    _isSyncing = true;
    _totalItems = trees.length;
    notifyListeners();

    try {
      for (int i = 0; i < trees.length; i++) {
        final tree = trees[i];
        _syncProgress = i + 1;
        notifyListeners();

        onProgress?.call(i + 1, trees.length);

        final result = await syncSingleTree(tree, treeProvider);
        if (result['success'] == true) {
          synced++;
        } else {
          failed++;
          errors.add('${tree.species}: ${result['error']}');
        }
      }
    } finally {
      _isSyncing = false;
      _syncProgress = 0;
      _totalItems = 0;
      notifyListeners();
    }

    return {
      'synced': synced,
      'failed': failed,
      'errors': errors,
      'success': failed == 0,
    };
  }

  /// Check if device is online
  Future<bool> isOnline() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      return connectivity != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  /// Get sync statistics
  Future<Map<String, int>> getSyncStats() async {
    try {
      final allTrees = await DBHelper.instance.getAllTrees();
      final syncedCount =
          allTrees.where((t) => t.status == SyncStatus.synced).length;
      final pendingCount =
          allTrees.where((t) => t.status == SyncStatus.pending).length;

      return {
        'total': allTrees.length,
        'synced': syncedCount,
        'pending': pendingCount,
      };
    } catch (e) {
      print('Error getting sync stats: $e');
      return {'total': 0, 'synced': 0, 'pending': 0};
    }
  }

  /// Force sync with error details
  Future<Map<String, dynamic>> forceSyncWithDetails(
      TreeProvider treeProvider) async {
    try {
      final result = await syncPendingTrees(treeProvider);
      return {
        'success': true,
        'synced': result['synced'] ?? 0,
        'failed': result['failed'] ?? 0,
        'message': 'Sync completed successfully'
      };
    } catch (e) {
      return {
        'success': false,
        'synced': 0,
        'failed': 1,
        'error': e.toString(),
        'message': 'Sync failed with error'
      };
    }
  }


  Future<Map<String, int>> syncPending() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        return {'synced': 0, 'failed': 0, 'offline': 1};
      }

      final pendingTrees = await DBHelper.instance.getPendingTrees();
      print('Found ${pendingTrees.length} pending trees');

      // Return counts without syncing; if you want syncing, use syncPendingTrees(...)
      return {'synced': 0, 'failed': 0, 'pending': pendingTrees.length};
    } catch (e) {
      print('Error in syncPending: $e');
      return {'synced': 0, 'failed': 1};
    }
  }

  Future<Map<String, dynamic>> syncPendingWithDetails() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        return {
          'synced': 0,
          'failed': 0,
          'offline': 1,
          'error': 'No internet connection'
        };
      }

      final pendingTrees = await DBHelper.instance.getPendingTrees();
      print('Found ${pendingTrees.length} pending trees');

      return {
        'synced': 0,
        'failed': 0,
        'pending': pendingTrees.length,
        'message': 'Check completed successfully'
      };
    } catch (e) {
      print('Error in syncPendingWithDetails: $e');
      return {
        'synced': 0,
        'failed': 1,
        'error': e.toString()
      };
    }
  }

  //not working capture
  Future<void> addOrUploadTree(TreeModel tree, TreeProvider treeProvider) async {
    final hasInternet = await Connectivity().checkConnectivity() != ConnectivityResult.none;

    if (hasInternet) {
      try {
        final response = await ApiClient().uploadTree(tree);
        if (response['id'] != null) {
          tree.serverId = response['id'].toString();
          tree.status = SyncStatus.synced;
          if (tree.id == null) {
            await DBHelper.instance.insertTree(tree);
          } else {
            await DBHelper.instance.updateTree(tree);
          }
        } else {
          tree.status = SyncStatus.pending;
          await DBHelper.instance.insertTree(tree);
        }
      } catch (e) {
        tree.status = SyncStatus.pending;
        await DBHelper.instance.insertTree(tree);
      }
    } else {
      tree.status = SyncStatus.pending;
      await DBHelper.instance.insertTree(tree);
    }

    await treeProvider.refresh();
  }




}

