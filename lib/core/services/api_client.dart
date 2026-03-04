
import 'dart:io';
import 'dart:convert'; // <-- Necessary for base64Encode
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../data/models/tree_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  late Dio dio;

  ApiClient._internal() {
    dio = Dio(BaseOptions(
      baseUrl: 'https://geo-tree-backend.onrender.com/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
      },
    ));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            print('🔑 Added token: Bearer ${token.substring(0, 20)}...');
          }
          print('🚀 ${options.method} ${options.baseUrl}${options.path}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          print('📥 Response ${response.statusCode}: ${response.data}');
          handler.next(response);
        },
        onError: (error, handler) async {
          print('❌ Request failed: ${error.message}');
          if (error.response != null) {
            print('📄 Error response: ${error.response?.data}');
            print('📊 Status code: ${error.response?.statusCode}');
            if (error.response?.statusCode == 401) {
              await clearInvalidToken();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> clearInvalidToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    print('🗑️ Cleared invalid token');
  }


 Future<Response> login(
  String email,
  String password, {
  String? deviceId,
  String? deviceName,
}) async {
  try {
    final body = {
      'username': email,
      'password': password,
      'device_id': deviceId,
      'device_name': deviceName,
    };

    debugPrint('🌐 ApiClient.login request body: $body');

    final response = await dio.post(
      '/auth/login',
      data: body,
      options: Options(contentType: Headers.jsonContentType),
    );

    debugPrint('🌐 ApiClient.login status: ${response.statusCode}');
    debugPrint('🌐 ApiClient.login raw data: ${response.data}');

    return response;
  } catch (e) {
    debugPrint('💥 ApiClient.login error: $e');
    rethrow;
  }
}





  Future<Response> refreshToken(String refreshToken, String deviceId) async {
    try {
      final response = await dio.post('/auth/refresh',
          data: {
            'refresh_token': refreshToken,
            'device_id': deviceId,
          },
          options: Options(contentType: Headers.jsonContentType));
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> uploadTree(TreeModel tree) async {
    return await uploadTreeWithExtras(
      tree: tree,
      health: (tree.condition.isNotEmpty) ? tree.condition : 'good',
      diameter: null,
      height: null,
      locationName: null,
    );
  }

  /// Method to upload a tree with all parameters
  Future<Map<String, dynamic>> uploadTreeWithExtras({
    required TreeModel tree,
    required String health,
    double? diameter,
    double? height,
    String? locationName,
  }) async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token. Please login again.');
      }

      if (tree.serverId != null) {
        // update existing tree
        final formData = FormData.fromMap({
          'species': tree.species,
          'age': int.tryParse(tree.age),
          'condition': (tree.condition.isEmpty) ? null : tree.condition,
          'health': health,
          'notes': (tree.notes.isEmpty) ? null : tree.notes,
          'latitude': tree.latitude,
          'longitude': tree.longitude,
          'diameter': diameter,
          'height': height,
          'location_name': locationName,
        });
        final response =
            await dio.put('/trees/${tree.serverId}/', data: formData);
        return response.data as Map<String, dynamic>;
      } else {
        String filename = tree.photoPath.split('/').last;
        final formData = FormData.fromMap({
          'species': tree.species,
          'age': int.tryParse(tree.age),
          'condition': (tree.condition.isEmpty) ? null : tree.condition,
          'health': health,
          'notes': (tree.notes.isEmpty) ? null : tree.notes,
          'latitude': tree.latitude,
          'longitude': tree.longitude,
          'photo':
              await MultipartFile.fromFile(tree.photoPath, filename: filename),
          'diameter': diameter,
          'height': height,
          'location_name': locationName,
        });
        final resp = await dio.post('/trees/', data: formData);
        return resp.data as Map<String, dynamic>;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final errorDetail = e.response?.data?['detail'];
        throw Exception('Validation failed: ${errorDetail ?? 'Invalid data'}');
      } else if (e.response?.statusCode == 401) {
        await clearInvalidToken();
        throw Exception('Authentication failed. Token expired.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> approveTree(String serverId,
      {bool approve = true}) async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Authentication required');
      }
      print(
          '🎯 ${approve ? 'Approving' : 'Rejecting'} tree with server ID: $serverId');
      final resp = await dio
          .patch('/trees/$serverId/approve/', data: {'approved': approve});
      return resp.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteTree(String serverId) async {
    try {
      final token = await getToken();
      if (token == null) throw Exception('Authentication required');
      print('🗑️ Deleting tree with server ID: $serverId');
      final resp = await dio.delete('/trees/$serverId/');
      return resp.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAllTrees() async {
    try {
      final resp = await dio.get('/trees/');
      if (resp.data is List) {
        return (resp.data as List).cast<Map<String, dynamic>>();
      } else {
        return [];
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getMyTrees() async {
    try {
      final resp = await dio.get('/trees/my');
      if (resp.data is List) {
        return (resp.data as List).cast<Map<String, dynamic>>();
      } else {
        return [];
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> signup(
      String name, String email, String password, String role) async {
    try {
      print('📝 Attempting signup for: $email');

      final data = {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      };

      final response = await dio.post(
        '/auth/signup',
        data: data,
        options: Options(contentType: Headers.jsonContentType),
      );

      print('✅ Signup successful: ${response.data}');
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> testAuth() async {
    try {
      final response = await dio.get('/trees/my');
      return response.statusCode == 200;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    try {
      final resp = await dio.get('/auth/profile/$userId');
      return resp.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }


  Future<List<TreeModel>> fetchMyTrees({int limit = 100}) async {
  try {
    // Make sure limit is clamped to the allowed range 1–100
    final safeLimit = limit.clamp(1, 100);
    print('🌐 fetchMyTrees: limit=$safeLimit');

    final params = {'limit': safeLimit};
    final resp = await dio.get('/trees/my', queryParameters: params);

    print('📥 fetchMyTrees status: ${resp.statusCode}');
    print('📥 fetchMyTrees data runtimeType: ${resp.data.runtimeType}');
    print('📥 fetchMyTrees raw data: ${resp.data}');

    if (resp.statusCode == 200 && resp.data is List) {
      final list = resp.data as List;
      print('✅ fetchMyTrees mapping ${list.length} items');
      return list.map((json) {
        final m = json as Map<String, dynamic>;
        print('   🌳 server tree json: $m');
        return TreeModel(
          species: m['species'] ?? '',
          age: m['age']?.toString() ?? '',
          condition: m['condition'] ?? '',
          notes: m['notes'] ?? '',
          latitude: double.tryParse(m['latitude']?.toString() ?? '0') ?? 0.0,
          longitude: double.tryParse(m['longitude']?.toString() ?? '0') ?? 0.0,
          photoPath: m['photo_url'] ?? '',
          userId: m['surveyor_id']?.toString(),
          serverId: m['id']?.toString(),
          createdAt: m['created_at'] != null
              ? DateTime.parse(m['created_at'])
              : null,
          updatedAt: m['last_updated'] != null
              ? DateTime.parse(m['last_updated'])
              : null,
          status: SyncStatus.synced,
        );
      }).toList();
    } else {
      print('⚠️ fetchMyTrees: non-200 or non-List data');
      return [];
    }
  } catch (e, st) {
    print('❌ fetchMyTrees error: $e');
    print('❌ stack: $st');
    return [];
  }
}


Future<Map<String, dynamic>> syncSingleTree(TreeModel tree) async {
  try {
    if (tree.photoPath.isEmpty) {
      throw Exception('No photoPath set for this tree');
    }

    final file = File(tree.photoPath);
    if (!await file.exists()) {
      throw Exception('Photo file not found at ${tree.photoPath}');
    }

    final formData = FormData.fromMap({
      'species': tree.species,
      'age': int.tryParse(tree.age),            // nullable int
      'condition': tree.condition.isEmpty ? null : tree.condition,
      'health': tree.health ?? tree.condition,  // or null
      'notes': tree.notes.isEmpty ? null : tree.notes,
      'latitude': tree.latitude,
      'longitude': tree.longitude,
      'diameter': tree.diameter,
      'height': tree.height,
      'location_name': tree.locationName,
      'photo': await MultipartFile.fromFile(
        tree.photoPath,
        filename: file.path.split('/').last,
      ),
    });

    final resp = await dio.post(
      '/trees/sync',
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );

    return resp.data as Map<String, dynamic>;
  } on DioException catch (e) {
    // reuse your existing error mapping style
    final status = e.response?.statusCode;
    final data = e.response?.data;
    if (status == 422) {
      throw Exception('Validation error: ${data?['detail'] ?? ''}');
    }
    throw Exception('HTTP $status: ${e.message}');
  } catch (e) {
    throw Exception('Sync failed: $e');
  }
}




  Future<Map<String, dynamic>> uploadTreesync(TreeModel tree) async {
    if (tree.photoPath.isEmpty) {
      throw Exception('No local photoPath for tree ${tree.id}');
    }

    final file = File(tree.photoPath);
    if (!await file.exists()) {
      throw Exception('Photo file not found at ${file.path}');
    }

    final formData = FormData.fromMap({
      'species': tree.species,
      'age': tree.age.isEmpty ? null : int.tryParse(tree.age),
      'condition': tree.condition.isEmpty ? null : tree.condition,
      'health': (tree.health == null || tree.health!.isEmpty)
          ? 'good'
          : tree.health,
      'notes': tree.notes,
      'latitude': tree.latitude,
      'longitude': tree.longitude,
      'diameter': tree.diameter,          // can be null
      'height': tree.height,              // can be null
      'location_name': tree.locationName, // can be null
      'photo': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
    });

    final resp = await dio.post(
      '/api/v1/trees/sync',               // matches docs
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );

    if (resp.data is Map<String, dynamic>) {
      return resp.data as Map<String, dynamic>;
    }
    throw Exception('Unexpected response format from sync endpoint');
  }

  updateTree(String s, TreeModel tree) {}
}
