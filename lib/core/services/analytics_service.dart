
// lib/services/analytics_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/analytics_models.dart';

class AnalyticsService {
  static const String baseUrl = 'https://geo-tree-backend.onrender.com/api/v1';

  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<AnalyticsOverview?> getOverview() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/overview'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return AnalyticsOverview.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error fetching overview: $e');
      return null;
    }
  }

  Future<TotalTreesAnalytics?> getTotalTrees() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/total-trees'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return TotalTreesAnalytics.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error fetching total trees: $e');
      return null;
    }
  }

  Future<List<HealthDistribution>> getHealthDistribution() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/health-distribution'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => HealthDistribution.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching health distribution: $e');
      return [];
    }
  }

  Future<MonthlyProgress?> getMonthlyProgress({int targetThisMonth = 50}) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/monthly-progress?target_this_month=$targetThisMonth'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return MonthlyProgress.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error fetching monthly progress: $e');
      return null;
    }
  }

  Future<List<ActivityTimeline>> getActivityTimeline({int days = 30}) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/activity-timeline?days=$days'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => ActivityTimeline.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching activity timeline: $e');
      return [];
    }
  }

  Future<ProductivityMetrics?> getProductivity() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/productivity'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return ProductivityMetrics.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error fetching productivity: $e');
      return null;
    }
  }

  //new
  Future<List<SpeciesBreakdown>> getSpeciesBreakdown() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/species-breakdown'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => SpeciesBreakdown.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching species breakdown: $e');
      return [];
    }
  }

  Future<List<LocationHeatmap>> getLocationHeatmap() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/location-heatmap'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => LocationHeatmap.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching location heatmap: $e');
      return [];
    }
  }

  Future<PersonalGoals?> getPersonalGoals({int monthlyTarget = 50}) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/goals?monthly_target=$monthlyTarget'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return PersonalGoals.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error fetching personal goals: $e');
      return null;
    }
  }

  Future<List<RecentActivity>> getRecentActivity({int limit = 10}) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/recent-activity?limit=$limit'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => RecentActivity.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching recent activity: $e');
      return [];
    }
  }

}