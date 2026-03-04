
import 'dart:convert';
import 'package:http/http.dart' as http;

class ProfileService {
  static const String baseUrl = 'https://geo-tree-backend.onrender.com/api/v1';

  /// Get user profile from backend
  ///
  /// Returns profile data including:
  /// - id: User ID (UUID)
  /// - email: User email address
  /// - role: User role (string)
  /// - created_at: Account creation timestamp (ISO 8601)
  static Future<Map<String, dynamic>> getUserProfile(
      String userId,
      String token,
      ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/profile/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Request timeout - Please check your internet connection');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data as Map<String, dynamic>;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized - Please login again');
      } else if (response.statusCode == 404) {
        throw Exception('User profile not found');
      } else if (response.statusCode == 422) {
        final error = json.decode(response.body);
        throw Exception('Validation error: ${error['detail']}');
      } else {
        throw Exception('Failed to load profile (${response.statusCode})');
      }
    } on http.ClientException {
      throw Exception('Network error - Please check your connection');
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Unexpected error: ${e.toString()}');
    }
  }

  /// Update user profile (if your backend supports PUT/PATCH)
  ///
  /// Note: This endpoint may not be available in your current backend
  /// Add this only if you implement profile update functionality
  static Future<bool> updateProfile(
      String userId,
      Map<String, dynamic> profileData,
      String token,
      ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/profile/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(profileData),
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Helper method to format date from ISO 8601
  static String formatDate(String? isoDate) {
    if (isoDate == null || isoDate == 'N/A') {
      return 'N/A';
    }

    try {
      final date = DateTime.parse(isoDate);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays < 1) {
        return 'Today';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else if (difference.inDays < 30) {
        final weeks = (difference.inDays / 7).floor();
        return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
      } else if (difference.inDays < 365) {
        final months = (difference.inDays / 30).floor();
        return '$months ${months == 1 ? 'month' : 'months'} ago';
      } else {
        final years = (difference.inDays / 365).floor();
        return '$years ${years == 1 ? 'year' : 'years'} ago';
      }
    } catch (e) {
      return isoDate;
    }
  }

  /// Extract display name from email
  static String getDisplayNameFromEmail(String email) {
    try {
      final name = email.split('@').first;
      final parts = name.replaceAll('.', ' ').replaceAll('_', ' ').split(' ');
      return parts
          .map((word) => word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase())
          .join(' ');
    } catch (e) {
      return 'User';
    }
  }

  /// Validate email format
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Get role display name with icon
  static Map<String, dynamic> getRoleInfo(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return {
          'displayName': 'Administrator',
          'icon': 'shield',
          'color': '0xFFD32F2F',
        };
      case 'surveyor':
        return {
          'displayName': 'Field Surveyor',
          'icon': 'person',
          'color': '0xFF2E7D32',
        };
      case 'manager':
        return {
          'displayName': 'Manager',
          'icon': 'business',
          'color': '0xFF1976D2',
        };
      default:
        return {
          'displayName': role,
          'icon': 'person',
          'color': '0xFF757575',
        };
    }
  }
}