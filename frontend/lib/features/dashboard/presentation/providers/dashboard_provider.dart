import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/dashboard_models.dart';

class DashboardState {
  final DashboardSummaryModel? summary;
  final List<ExpenseTrendModel> trends;
  final List<CategoryDistributionModel> categoryDistribution;
  final bool isLoading;
  final String? errorMessage;

  const DashboardState({
    this.summary,
    this.trends = const [],
    this.categoryDistribution = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  DashboardState copyWith({
    DashboardSummaryModel? summary,
    List<ExpenseTrendModel>? trends,
    List<CategoryDistributionModel>? categoryDistribution,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DashboardState(
      summary: summary ?? this.summary,
      trends: trends ?? this.trends,
      categoryDistribution: categoryDistribution ?? this.categoryDistribution,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final ApiClient _apiClient = ApiClient();

  DashboardNotifier() : super(const DashboardState()) {
    loadDashboard();
  }

  Future<void> loadDashboard({int? month, int? year}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final now = DateTime.now();
      final targetMonth = month ?? now.month;
      final targetYear = year ?? now.year;

      final periodParams = {
        'month': targetMonth.toString(),
        'year': targetYear.toString(),
      };
      final qStr = '?${Uri(queryParameters: periodParams).query}';
      final trendQuery = '?${Uri(queryParameters: {'months': '6', ...periodParams}).query}';

      // Parallel API calls dengan periode bulan/tahun lokal perangkat agar sinkron
      final summaryFuture = _apiClient.dio.get('/v1/dashboard$qStr');
      final trendFuture = _apiClient.dio.get('/v1/analytics/expenses$trendQuery');
      final catFuture = _apiClient.dio.get('/v1/analytics/categories$qStr');

      final results = await Future.wait([summaryFuture, trendFuture, catFuture]);

      DashboardSummaryModel? summary;
      if (results[0].statusCode == 200 && results[0].data['success'] == true) {
        summary = DashboardSummaryModel.fromJson(results[0].data['data']);
      }

      List<ExpenseTrendModel> trends = [];
      if (results[1].statusCode == 200 && results[1].data['success'] == true) {
        final raw = results[1].data['data'] as List? ?? [];
        trends = raw.map((e) => ExpenseTrendModel.fromJson(e)).toList();
      }

      List<CategoryDistributionModel> distribution = [];
      if (results[2].statusCode == 200 && results[2].data['success'] == true) {
        final raw = results[2].data['data'] as List? ?? [];
        distribution = raw.map((e) => CategoryDistributionModel.fromJson(e)).toList();
      }

      state = state.copyWith(
        summary: summary,
        trends: trends,
        categoryDistribution: distribution,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiClient.extractErrorMessage(e),
      );
    }
  }

  Future<void> refresh() async {
    await loadDashboard();
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
