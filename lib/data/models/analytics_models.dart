
class AnalyticsOverview {
  final int totalTrees;
  final int treesThisWeek;
  final int treesThisMonth;
  final double avgTreesPerWeek;
  final String? favoriteSpecies;
  final String? mostCommonHealth;
  final DateTime? firstSurveyDate;
  final DateTime? lastSurveyDate;
  final int totalSurveyDays;

  AnalyticsOverview({
    required this.totalTrees,
    required this.treesThisWeek,
    required this.treesThisMonth,
    required this.avgTreesPerWeek,
    this.favoriteSpecies,
    this.mostCommonHealth,
    this.firstSurveyDate,
    this.lastSurveyDate,
    required this.totalSurveyDays,
  });

  factory AnalyticsOverview.fromJson(Map<String, dynamic> json) {
    return AnalyticsOverview(
      totalTrees: json['total_trees'] ?? 0,
      treesThisWeek: json['trees_this_week'] ?? 0,
      treesThisMonth: json['trees_this_month'] ?? 0,
      avgTreesPerWeek: (json['avg_trees_per_week'] ?? 0).toDouble(),
      favoriteSpecies: json['favorite_species'],
      mostCommonHealth: json['most_common_health'],
      firstSurveyDate: json['first_survey_date'] != null
          ? DateTime.parse(json['first_survey_date'])
          : null,
      lastSurveyDate: json['last_survey_date'] != null
          ? DateTime.parse(json['last_survey_date'])
          : null,
      totalSurveyDays: json['total_survey_days'] ?? 0,
    );
  }
}

class TotalTreesAnalytics {
  final int totalTreesSurveyed;
  final int treesToday;
  final int treesThisWeek;
  final int treesThisMonth;
  final int treesThisYear;
  final double dailyAverage;
  final double weeklyAverage;
  final double monthlyAverage;
  final double growthRateWeekly;
  final double growthRateMonthly;
  final int rankAmongSurveyors;
  final int totalSurveyors;

  TotalTreesAnalytics({
    required this.totalTreesSurveyed,
    required this.treesToday,
    required this.treesThisWeek,
    required this.treesThisMonth,
    required this.treesThisYear,
    required this.dailyAverage,
    required this.weeklyAverage,
    required this.monthlyAverage,
    required this.growthRateWeekly,
    required this.growthRateMonthly,
    required this.rankAmongSurveyors,
    required this.totalSurveyors,
  });

  factory TotalTreesAnalytics.fromJson(Map<String, dynamic> json) {
    return TotalTreesAnalytics(
      totalTreesSurveyed: json['total_trees_surveyed'] ?? 0,
      treesToday: json['trees_today'] ?? 0,
      treesThisWeek: json['trees_this_week'] ?? 0,
      treesThisMonth: json['trees_this_month'] ?? 0,
      treesThisYear: json['trees_this_year'] ?? 0,
      dailyAverage: (json['daily_average'] ?? 0).toDouble(),
      weeklyAverage: (json['weekly_average'] ?? 0).toDouble(),
      monthlyAverage: (json['monthly_average'] ?? 0).toDouble(),
      growthRateWeekly: (json['growth_rate_weekly'] ?? 0).toDouble(),
      growthRateMonthly: (json['growth_rate_monthly'] ?? 0).toDouble(),
      rankAmongSurveyors: json['rank_among_surveyors'] ?? 0,
      totalSurveyors: json['total_surveyors'] ?? 0,
    );
  }
}

class HealthDistribution {
  final String healthStatus;
  final int count;
  final double percentage;
  final double trend7Days;
  final double trend30Days;
  final String? comparisonToAverage;
  final String? mostCommonSpeciesForHealth;
  final int locationsWithThisHealth;

  HealthDistribution({
    required this.healthStatus,
    required this.count,
    required this.percentage,
    required this.trend7Days,
    required this.trend30Days,
    this.comparisonToAverage,
    this.mostCommonSpeciesForHealth,
    required this.locationsWithThisHealth,
  });

  factory HealthDistribution.fromJson(Map<String, dynamic> json) {
    return HealthDistribution(
      healthStatus: json['health_status'] ?? '',
      count: json['count'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
      trend7Days: (json['trend_7_days'] ?? 0).toDouble(),
      trend30Days: (json['trend_30_days'] ?? 0).toDouble(),
      comparisonToAverage: json['comparison_to_average'],
      mostCommonSpeciesForHealth: json['most_common_species_for_health'],
      locationsWithThisHealth: json['locations_with_this_health'] ?? 0,
    );
  }
}

class MonthlyProgress {
  final String currentMonth;
  final int currentMonthNumber;
  final int currentYear;
  final int treesThisMonth;
  final int targetThisMonth;
  final double progressPercentage;
  final double dailyAverageThisMonth;
  final int daysRemaining;
  final int projectedMonthEndTotal;
  final int comparisonToLastMonth;
  final String? bestMonthEver;
  final int bestMonthCount;
  final List<Map<String, dynamic>> monthlyBreakdownCurrentYear;
  final List<Map<String, dynamic>> weeklyBreakdownCurrentMonth;

  MonthlyProgress({
    required this.currentMonth,
    required this.currentMonthNumber,
    required this.currentYear,
    required this.treesThisMonth,
    required this.targetThisMonth,
    required this.progressPercentage,
    required this.dailyAverageThisMonth,
    required this.daysRemaining,
    required this.projectedMonthEndTotal,
    required this.comparisonToLastMonth,
    this.bestMonthEver,
    required this.bestMonthCount,
    required this.monthlyBreakdownCurrentYear,
    required this.weeklyBreakdownCurrentMonth,
  });

  factory MonthlyProgress.fromJson(Map<String, dynamic> json) {
    return MonthlyProgress(
      currentMonth: json['current_month'] ?? '',
      currentMonthNumber: json['current_month_number'] ?? 0,
      currentYear: json['current_year'] ?? 0,
      treesThisMonth: json['trees_this_month'] ?? 0,
      targetThisMonth: json['target_this_month'] ?? 0,
      progressPercentage: (json['progress_percentage'] ?? 0).toDouble(),
      dailyAverageThisMonth: (json['daily_average_this_month'] ?? 0).toDouble(),
      daysRemaining: json['days_remaining'] ?? 0,
      projectedMonthEndTotal: json['projected_month_end_total'] ?? 0,
      comparisonToLastMonth: json['comparison_to_last_month'] ?? 0,
      bestMonthEver: json['best_month_ever'],
      bestMonthCount: json['best_month_count'] ?? 0,
      monthlyBreakdownCurrentYear: (json['monthly_breakdown_current_year'] as List?)?.cast<Map<String, dynamic>>() ?? [],
      weeklyBreakdownCurrentMonth: (json['weekly_breakdown_current_month'] as List?)?.cast<Map<String, dynamic>>() ?? [],
    );
  }
}

class ActivityTimeline {
  final String date;
  final int treesSurveyed;
  final int totalTreesToDate;

  ActivityTimeline({
    required this.date,
    required this.treesSurveyed,
    required this.totalTreesToDate,
  });

  factory ActivityTimeline.fromJson(Map<String, dynamic> json) {
    return ActivityTimeline(
      date: json['date'] ?? '',
      treesSurveyed: json['trees_surveyed'] ?? 0,
      totalTreesToDate: json['total_trees_to_date'] ?? 0,
    );
  }
}

class ProductivityMetrics {
  final double surveysPerDay;
  final String? mostProductiveDay;
  final String? mostProductiveTime;
  final int streakCurrent;
  final int streakBest;
  final double efficiencyScore;

  ProductivityMetrics({
    required this.surveysPerDay,
    this.mostProductiveDay,
    this.mostProductiveTime,
    required this.streakCurrent,
    required this.streakBest,
    required this.efficiencyScore,
  });

  factory ProductivityMetrics.fromJson(Map<String, dynamic> json) {
    return ProductivityMetrics(
      surveysPerDay: (json['surveys_per_day'] ?? 0).toDouble(),
      mostProductiveDay: json['most_productive_day'],
      mostProductiveTime: json['most_productive_time'],
      streakCurrent: json['streak_current'] ?? 0,
      streakBest: json['streak_best'] ?? 0,
      efficiencyScore: (json['efficiency_score'] ?? 0).toDouble(),
    );
  }
}

class SpeciesBreakdown {
  final String species;
  final int count;
  final double percentage;
  final double avgAge;
  final String? mostCommonHealth;

  SpeciesBreakdown({
    required this.species,
    required this.count,
    required this.percentage,
    required this.avgAge,
    this.mostCommonHealth,
  });

  factory SpeciesBreakdown.fromJson(Map<String, dynamic> json) {
    return SpeciesBreakdown(
      species: json['species'] ?? '',
      count: json['count'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
      avgAge: (json['avg_age'] ?? 0).toDouble(),
      mostCommonHealth: json['most_common_health'],
    );
  }
}

class LocationHeatmap {
  final String locationName;
  final double latitude;
  final double longitude;
  final int treeCount;
  final Map<String, int> healthDistribution;

  LocationHeatmap({
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.treeCount,
    required this.healthDistribution,
  });

  factory LocationHeatmap.fromJson(Map<String, dynamic> json) {
    return LocationHeatmap(
      locationName: json['location_name'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      treeCount: json['tree_count'] ?? 0,
      healthDistribution: Map<String, int>.from(json['health_distribution'] ?? {}),
    );
  }
}

class PersonalGoals {
  final int monthlyTarget;
  final int monthlyProgress;
  final double monthlyPercentage;
  final List<String> achievements;
  final List<String> badgesEarned;

  PersonalGoals({
    required this.monthlyTarget,
    required this.monthlyProgress,
    required this.monthlyPercentage,
    required this.achievements,
    required this.badgesEarned,
  });

  factory PersonalGoals.fromJson(Map<String, dynamic> json) {
    return PersonalGoals(
      monthlyTarget: json['monthly_target'] ?? 0,
      monthlyProgress: json['monthly_progress'] ?? 0,
      monthlyPercentage: (json['monthly_percentage'] ?? 0).toDouble(),
      achievements: List<String>.from(json['achievements'] ?? []),
      badgesEarned: List<String>.from(json['badges_earned'] ?? []),
    );
  }
}

class RecentActivity {
  final String id;
  final String species;
  final int age;
  final String condition;
  final String health;
  final String? notes;
  final String latitude;
  final String longitude;
  final String? photoUrl;
  final String surveyorId;
  final DateTime createdAt;
  final double? diameter;
  final double? height;
  final String? locationName;
  final String? status;
  final DateTime? lastUpdated;

  RecentActivity({
    required this.id,
    required this.species,
    required this.age,
    required this.condition,
    required this.health,
    this.notes,
    required this.latitude,
    required this.longitude,
    this.photoUrl,
    required this.surveyorId,
    required this.createdAt,
    this.diameter,
    this.height,
    this.locationName,
    this.status,
    this.lastUpdated,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      id: json['id'] ?? '',
      species: json['species'] ?? '',
      age: json['age'] ?? 0,
      condition: json['condition'] ?? '',
      health: json['health'] ?? '',
      notes: json['notes'],
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      photoUrl: json['photo_url'],
      surveyorId: json['surveyor_id'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      diameter: json['diameter']?.toDouble(),
      height: json['height']?.toDouble(),
      locationName: json['location_name'],
      status: json['status'],
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'])
          : null,
    );
  }
}