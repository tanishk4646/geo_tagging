
import 'dart:io';
import '../../data/models/tree_model.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../../data/models/user_model.dart';
import 'api_client.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  String? _refreshToken;
  String? _userId;
  UserModel? _user;
  DateTime? _tokenExpiry;

  List<dynamic>? activeDevices;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoggedIn => _token != null && !_isTokenExpired();
  String? get token => _token;
  String? get refreshTokenValue => _refreshToken;
  String? get userId => _userId;
  UserModel? get user => _user;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final Dio _dio = ApiClient().dio;
  final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();

  bool _isTokenExpired() {
    if (_tokenExpiry == null) return false;
    return DateTime.now().isAfter(_tokenExpiry!);
  }

  Future<String> _getDeviceId() async {
  try {
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await _deviceInfoPlugin.androidInfo;
      final id = androidInfo.id ?? "unknown-android-device";
      debugPrint('📱 _getDeviceId (Android): $id');
      return id;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await _deviceInfoPlugin.iosInfo;
      final id = iosInfo.identifierForVendor ?? "unknown-ios-device";
      debugPrint('📱 _getDeviceId (iOS): $id');
      return id;
    } else {
      debugPrint('📱 _getDeviceId: unknown-device (other platform)');
      return "unknown-device";
    }
  } catch (e) {
    debugPrint('⚠️ _getDeviceId error: $e');
    return "unknown-device";
  }
}

Future<String> _getDeviceName() async {
  try {
    if (Platform.isAndroid) {
      final android = await _deviceInfoPlugin.androidInfo;
      final name = '${android.manufacturer} ${android.model}'.trim();
      debugPrint('📱 _getDeviceName (Android): $name');
      return name;
    } else if (Platform.isIOS) {
      final ios = await _deviceInfoPlugin.iosInfo;
      final name = ios.utsname.machine ?? 'iOS device';
      debugPrint('📱 _getDeviceName (iOS): $name');
      return name;
    } else {
      debugPrint('📱 _getDeviceName: Unknown device (other platform)');
      return 'Unknown device';
    }
  } catch (e) {
    debugPrint('⚠️ _getDeviceName error: $e');
    return 'Unknown device';
  }
}


  // //prfile picture
  // Future<bool> uploadProfilePhoto(String photoUrl) async {
  //   if (!isLoggedIn) return false;
  //   try {
  //     final tokenValid = await ensureValidToken();
  //     if (!tokenValid) return false;
  //     _setLoading(true);
  //     final response = await _dio.post(
  //       '/auth/profile/me/photo',
  //       data: {'photo_url': photoUrl},
  //       options: Options(headers: {'Authorization': 'Bearer $_token'}),
  //     );
  //     _setLoading(false);
  //     if (response.statusCode == 200 && response.data != null && response.data['photo_url'] != null) {
  //       _user = _user?.copyWith(profilePhoto: response.data['photo_url']);
  //       notifyListeners();
  //       return true;
  //     }
  //   } catch (e) {
  //     _setLoading(false);
  //     return false;
  //   }
  //   return false;
  // }
  // Future<bool> uploadProfilePhoto(String photoUrl) async {
  //   if (!isLoggedIn) return false;
  //   try {
  //     final tokenValid = await ensureValidToken();
  //     if (!tokenValid) return false;
  //     _setLoading(true);
  //     final response = await _dio.post(
  //       '/auth/profile/me/photo',
  //       data: {'photo_url': photoUrl},
  //       options: Options(headers: {'Authorization': 'Bearer $_token'}),
  //     );
  //     _setLoading(false);
  //     if (response.statusCode == 200 &&
  //         response.data != null &&
  //         response.data['photo_url'] != null) {
  //       // _user = _user?.copyWith(profilePhoto: response.data['photo_url']);
  //       // _user = _user?.copyWith(profileImageUrl: response.data['photo_url']);
  //       _user = _user?.copyWith(profileimage: response.data['photo_url']);
  //       notifyListeners();
  //       return true;
  //     }
  //   } catch (e) {
  //     _setLoading(false);
  //     return false;
  //   }
  //   return false;
  // }

  //cdn
  // Future<bool> uploadProfilePhoto(String photoUrl) async {
  //   if (!isLoggedIn) return false;
  //   try {
  //     final tokenValid = await ensureValidToken();
  //     if (!tokenValid) return false;

  //     _setLoading(true);
  //     final response = await _dio.post(
  //       '/auth/profile/me/photo',
  //       data: {'photo_url': photoUrl},
  //       options: Options(headers: {'Authorization': 'Bearer $_token'}),
  //     );
  //     _setLoading(false);

  //     if (response.statusCode == 200 &&
  //         response.data != null &&
  //         response.data['photo_url'] != null) {
  //       _user = _user?.copyWith(profilePhoto: response.data['photo_url']);
  //       notifyListeners();
  //       return true;
  //     }
  //   } catch (e) {
  //     _setLoading(false);
  //     return false;
  //   }
  //   return false;
  // }

  //atharwa
    Future<bool> uploadProfilePhoto(String photoBase64) async {
    if (!isLoggedIn) return false;
    try {
      final tokenValid = await ensureValidToken();
      if (!tokenValid) return false;

      _setLoading(true);
      final response = await _dio.post(
        '/auth/profile/me/photo',
        data: {'photo_base64': photoBase64},
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );
      _setLoading(false);

      if (response.statusCode == 200 &&
          response.data != null &&
          response.data['photo_base64'] != null) {
        _user = _user?.copyWith(profilePhoto: response.data['photo_base64']);
        notifyListeners();
        return true;
      }
    } catch (e) {
      _setLoading(false);
      return false;
    }
    return false;
  }


  Future<bool> fetchActiveDevices() async {
    if (!isLoggedIn) return false;
    try {
      final tokenValid = await ensureValidToken();
      if (!tokenValid) return false;

      _setLoading(true);

      final response = await _dio.get(
        '/auth/devices',
        options: Options(
          headers: {'Authorization': 'Bearer $_token'},
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        activeDevices = response.data as List<dynamic>;
        _setLoading(false);
        notifyListeners();
        return true;
      }
    } catch (e) {
      _setLoading(false);
      return false;
    }
    _setLoading(false);
    return false;
  }

  // Future<bool> login(String email, String password) async {
  //   final api = ApiClient();
  //
  //   try {
  //     final resp = await api.login(email, password);
  //     final data = resp.data;
  //
  //     if (data is Map) {
  //       final token = data['access_token']?.toString();
  //       final refreshToken = data['refresh_token']?.toString();
  //       final userId = data['user_id']?.toString();
  //       final role = data['role']?.toString() ?? "Surveyor";
  //       final name = data['name']?.toString();
  //
  //       if (token == null || userId == null) {
  //         throw Exception("Missing authentication data in response");
  //       }
  //
  //       _tokenExpiry = DateTime.now().add(Duration(hours: 1));
  //
  //       await setToken(
  //         token,
  //         refreshToken: refreshToken,
  //         email: email,
  //         userId: userId,
  //         role: role,
  //         name: name,
  //       );
  //
  //       _user = UserModel(email: email, role: role, name: name);
  //       notifyListeners();
  //       return true;
  //     } else {
  //       throw Exception("Invalid response format");
  //     }
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
  Future<bool> login(String email, String password) async {
    final api = ApiClient();

    try {
      final deviceId = await _getDeviceId();
      final deviceName = await _getDeviceName();
      debugPrint('🔐 AuthProvider.login -> deviceId=$deviceId, deviceName=$deviceName');

      final resp = await api.login(
        email,
        password,
        deviceId: deviceId,
        deviceName: deviceName,
      );
      debugPrint('📥 AuthProvider.login response status: ${resp.statusCode}');
    debugPrint('📄 AuthProvider.login response data: ${resp.data}');
      final data = resp.data;

      if (data is Map) {
        final token = data['access_token']?.toString();
        final refreshToken = data['refresh_token']?.toString();
        final userId = data['user_id']?.toString();
        final role = data['role']?.toString() ?? "Surveyor";
        final name = data['name']?.toString();

        if (token == null || userId == null) {
          throw Exception("Missing authentication data in response");
        }

        _tokenExpiry = DateTime.now().add(const Duration(hours: 1));

        await setToken(
          token,
          refreshToken: refreshToken,
          email: email,
          userId: userId,
          role: role,
          name: name,
        );

        _user = UserModel(email: email, role: role, name: name);
        notifyListeners();
        return true;
      } else {
        throw Exception("Invalid response format");
      }
    } catch (e) {
      rethrow;
    }
  }


  Future<void> setToken(String token,
      {String? refreshToken,
      String? email,
      String? userId,
      String? role,
      String? name}) async {
    _token = token;
    _refreshToken = refreshToken;
    _userId = userId;

    final prefs = await SharedPreferences.getInstance();
    if (_token != null) await prefs.setString('auth_token', _token!);
    if (_refreshToken != null)
      await prefs.setString('refresh_token', _refreshToken!);
    if (email != null) await prefs.setString('user_email', email);
    if (userId != null) await prefs.setString('user_id', userId);
    if (role != null) await prefs.setString('user_role', role);
    if (name != null) await prefs.setString('user_name', name);

    if (_tokenExpiry != null) {
      await prefs.setString('token_expiry', _tokenExpiry!.toIso8601String());
    }
    notifyListeners();
  }

  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final refreshToken = prefs.getString('refresh_token');
    final email = prefs.getString('user_email');
    final userId = prefs.getString('user_id');
    final role = prefs.getString('user_role');
    final name = prefs.getString('user_name');
    final expiryStr = prefs.getString('token_expiry');

    if (expiryStr != null) _tokenExpiry = DateTime.tryParse(expiryStr);

    if (token != null &&
        email != null &&
        userId != null &&
        !_isTokenExpired()) {
      _token = token;
      _refreshToken = refreshToken;
      _userId = userId;
      _user = UserModel(email: email, role: role ?? "Surveyor", name: name);
    } else {
      await logout();
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _refreshToken = null;
    _userId = null;
    _user = null;
    _tokenExpiry = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }

  Future<bool> refreshUserToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedRefreshToken = prefs.getString('refresh_token');
      final deviceId = await _getDeviceId();

      if (storedRefreshToken == null) return false;

      final response = await ApiClient().dio.post('/auth/refresh', data: {
        'refresh_token': storedRefreshToken,
        'device_id': deviceId,
      });

      final data = response.data;
      if (data['access_token'] != null) {
        _token = data['access_token'].toString();
        _tokenExpiry = DateTime.now().add(Duration(hours: 1));

        if (_token != null) {
          await prefs.setString('auth_token', _token!);
        }
        if (_tokenExpiry != null) {
          await prefs.setString(
              'token_expiry', _tokenExpiry!.toIso8601String());
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      await logout();
      return false;
    }
  }

  Future<bool> ensureValidToken() async {
    if (!isLoggedIn) return false;

    if (_isTokenExpired()) {
      return await refreshUserToken();
    }
    return true;
  }

  Future<bool> updateProfile({
    String? name,
    String? phoneNumber,
    String? bio,
    String? organization,
    String? location,
  }) async {
    if (!isLoggedIn) {
      _setError('Not authenticated');
      return false;
    }

    final tokenValid = await ensureValidToken();
    if (!tokenValid) {
      _setError('Session expired. Please login again.');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final Map<String, dynamic> body = {};

      if (name != null && name.trim().isNotEmpty) {
        body['name'] = name.trim();
      }
      if (phoneNumber != null && phoneNumber.trim().isNotEmpty) {
        body['phone_number'] = phoneNumber.trim();
      }
      if (bio != null && bio.trim().isNotEmpty) {
        body['bio'] = bio.trim();
      }
      if (organization != null && organization.trim().isNotEmpty) {
        body['organization'] = organization.trim();
      }
      if (location != null && location.trim().isNotEmpty) {
        body['location'] = location.trim();
      }

      if (body.isEmpty) {
        _setError('No changes to update');
        _setLoading(false);
        return false;
      }

      final api = ApiClient();
      final response = await api.dio.put(
        '/auth/profile/me',
        data: body,
        options: Options(
          headers: {'Authorization': 'Bearer $_token'},
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        _user = UserModel.fromJson(response.data);

        final prefs = await SharedPreferences.getInstance();
        if (_user?.name != null) {
          await prefs.setString('user_name', _user!.name!);
        }

        _setLoading(false);
        return true;
      } else {
        throw Exception('Failed to update profile');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        _setError('Unauthorized. Please login again.');
        await logout();
      } else if (e.response?.statusCode == 422) {
        final errorData = e.response?.data;
        if (errorData != null && errorData['detail'] != null) {
          _setError('Validation error: ${errorData['detail']}');
        } else {
          _setError('Validation error. Please check your input.');
        }
      } else {
        _setError('Failed to update profile: ${e.message}');
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Failed to update profile: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // ** Tanishk: Added changePassword() method for password update backend integration **
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!isLoggedIn) {
      _setError('Not authenticated');
      return false;
    }

    final tokenValid = await ensureValidToken();
    if (!tokenValid) {
      _setError('Session expired. Please login again.');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final response = await _dio.post(
        '/auth/profile/me/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {'Authorization': 'Bearer $_token'},
        ),
      );

      if (response.statusCode == 200) {
        _setLoading(false);
        return true;
      } else {
        _setError('Failed to change password');
        _setLoading(false);
        return false;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        _setError('Validation error: ${e.response?.data}');
      } else if (e.response?.statusCode == 401) {
        _setError('Unauthorized. Please login again.');
        await logout();
      } else {
        _setError('Failed to change password: ${e.message}');
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Failed to change password: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> logoutCurrentSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refresh_token');

      if (refreshToken == null || refreshToken.isEmpty) return false;

      final formData = FormData.fromMap({
        'refresh_token': refreshToken,
      });

      final response = await _dio.post(
        '/auth/logout',
        data: formData,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      if (response.statusCode == 200) {
        await logout();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> logoutAllSessions() async {
    try {
      final response = await _dio.post('/auth/logout-all');

      if (response.statusCode == 200) {
        await logout();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Tanishk: Deactivate account integration with backend
  Future<bool> deactivateAccount({required String password}) async {
    if (!isLoggedIn) {
      _setError('Not authenticated');
      return false;
    }

    final tokenValid = await ensureValidToken();
    if (!tokenValid) {
      _setError('Session expired. Please login again.');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final response = await _dio.post(
        '/auth/profile/me/deactivate',
        data: {
          'password': password,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {'Authorization': 'Bearer $_token'},
        ),
      );

      _setLoading(false);
      if (response.statusCode == 200) {
        await logout();
        return true;
      } else {
        _setError('Failed to deactivate account');
        return false;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        _setError('Validation error: ${e.response?.data}');
      } else if (e.response?.statusCode == 401) {
        _setError('Unauthorized. Please login again.');
        await logout();
      } else {
        _setError('Failed to deactivate account: ${e.message}');
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Failed to deactivate account: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

// // //mayuraddededit treebackend
  Future<bool> updateTree(TreeModel tree) async {
    try {
      final response = await _dio.patch(
        '/api/v1/trees/${tree.id}',
        data: {
          "species": tree.species,
          "age": int.tryParse(tree.age) ?? 0,
          "condition": tree.condition,
          "health": tree.health ?? '',
          "notes": tree.notes,
          "diameter": tree.diameter ?? 0,
          "height": tree.height ?? 0,
          "location_name": tree.locationName ?? '',
          "status": tree.status ?? '',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      // Log errors if needed
      return false;
    }
  }

//   Future<bool> fetchCurrentProfile() async {
//     if (!isLoggedIn) {
//       _setError('Not authenticated');
//       return false;
//     }

//     final tokenValid = await ensureValidToken();
//     if (!tokenValid) {
//       _setError('Session expired. Please login again.');
//       return false;
//     }

//     _setLoading(true);
//     _clearError();

//     try {
//       final response = await _dio.get(
//         '/auth/profile/me',
//         options: Options(
//           headers: {'Authorization': 'Bearer $_token'},
//         ),
//       );

//       if (response.statusCode == 200 && response.data != null) {
//         _user = UserModel.fromJson(response.data);

//         final prefs = await SharedPreferences.getInstance();
//         if (_user?.email != null) {
//           await prefs.setString('user_email', _user!.email);
//         }
//         if (_user?.role != null) {
//           await prefs.setString('user_role', _user!.role!);
//         }
//         if (_user?.name != null) {
//           await prefs.setString('user_name', _user!.name!);
//         }

//         _setLoading(false);
//         notifyListeners();
//         return true;
//       } else {
//         throw Exception('Failed to fetch profile');
//       }
//     } catch (e) {
//       _setError('Failed to fetch profile: ${e.toString()}');
//       _setLoading(false);
//       return false;
//     }
//   }

  // Future<bool> fetchCurrentProfile() async {
  //   if (!isLoggedIn) {
  //     _setError('Not authenticated');
  //     return false;
  //   }

  //   final tokenValid = await ensureValidToken();
  //   if (!tokenValid) {
  //     _setError('Session expired. Please login again.');
  //     return false;
  //   }

  //   _setLoading(true);
  //   _clearError();

  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final userId = prefs.getString('user_id');

  //     if (userId == null) {
  //       throw Exception('User ID not found in SharedPreferences');
  //     }

  //     final response = await _dio.get(
  //       '/auth/profile/$userId',
  //       options: Options(
  //         headers: {'Authorization': 'Bearer $_token'},
  //       ),
  //     );

  //     if (response.statusCode == 200 && response.data != null) {
  //       _user = UserModel.fromJson(response.data);

  //       final prefs = await SharedPreferences.getInstance();
  //       if (_user?.email != null) {
  //         await prefs.setString('user_email', _user!.email);
  //       }
  //       if (_user?.role != null) {
  //         await prefs.setString('user_role', _user!.role!);
  //       }
  //       if (_user?.name != null) {
  //         await prefs.setString('user_name', _user!.name!);
  //       }

  //       _setLoading(false);
  //       notifyListeners();
  //       return true;
  //     } else {
  //       throw Exception('Failed to fetch profile');
  //     }
  //   } catch (e) {
  //     _setError('Failed to fetch profile: ${e.toString()}');
  //     _setLoading(false);
  //     return false;
  //   }
  // }

  //atharwwa
  Future<bool> fetchCurrentProfile() async {
  if (!isLoggedIn) {
    _setError('Not authenticated');
    return false;
  }

  final tokenValid = await ensureValidToken();
  if (!tokenValid) {
    _setError('Session expired. Please login again.');
    return false;
  }

  _setLoading(true);
  _clearError();

  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    if (userId == null) {
      throw Exception('User ID not found in SharedPreferences');
    }

    final response = await _dio.get(
      '/auth/profile/$userId',
      options: Options(
        headers: {'Authorization': 'Bearer $_token'},
      ),
    );

    // LOG FULL RESPONSE HERE
    debugPrint('PROFILE API response: ${response.data}');

    if (response.statusCode == 200 && response.data != null) {
      _user = UserModel.fromJson(response.data);

      // LOG PARSED PHOTO HERE
      debugPrint('Parsed profilePhoto: ${_user?.profilePhoto}');

      final prefs = await SharedPreferences.getInstance();
      if (_user?.email != null) {
        await prefs.setString('user_email', _user!.email);
      }
      if (_user?.role != null) {
        await prefs.setString('user_role', _user!.role!);
      }
      if (_user?.name != null) {
        await prefs.setString('user_name', _user!.name!);
      }

      _setLoading(false);
      notifyListeners();
      return true;
    } else {
      throw Exception('Failed to fetch profile');
    }
  } catch (e) {
    _setError('Failed to fetch profile: ${e.toString()}');
    _setLoading(false);
    return false;
  }
}


  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
