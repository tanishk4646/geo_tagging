import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class ProfileRepository {
  final String apiBaseUrl;

  ProfileRepository({required this.apiBaseUrl});

  /// Fetch profile data from backend by userId and token
  Future<UserModel> fetchProfile(String userId, String token) async {
    final url = Uri.parse('$apiBaseUrl/users/$userId');
    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return UserModel.fromJson(jsonData);
    } else {
      throw Exception('Failed to fetch profile');
    }
  }

  /// Update profile info
  Future<bool> updateProfile(
      String userId, String token, UserModel updatedProfile) async {
    final url = Uri.parse('$apiBaseUrl/users/$userId');
    final response = await http.put(url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(updatedProfile.toJson()));

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      return false;
    }
  }

  // TODO: Implement local caching/get from local DB methods if required
}
