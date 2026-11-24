import '../../../subscriptions/data/models/subscription_model.dart';
import '../../../transactions/data/models/transaction_model.dart';

class DashboardSummaryModel {
  final int month;
  final int year;
  final double totalIncome;
  final double totalExpense;
  final double netBalance;
  final int activeSubscriptionsCount;
  final double estimatedMonthlySubscriptionCost;
  final List<SubscriptionModel> upcomingSubscriptions;
  final List<TransactionModel> recentTransactions;

  DashboardSummaryModel({
    required this.month,
    required this.year,
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.activeSubscriptionsCount,
    required this.estimatedMonthlySubscriptionCost,
    required this.upcomingSubscriptions,
    required this.recentTransactions,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final period = json['period'] as Map<String, dynamic>? ?? {};
    final upcomingRaw = json['upcoming_subscriptions'] as List? ?? [];
    final recentRaw = json['recent_transactions'] as List? ?? [];

    return DashboardSummaryModel(
      month: period['month'] is int ? period['month'] : int.tryParse(period['month']?.toString() ?? '11') ?? 11,
      year: period['year'] is int ? period['year'] : int.tryParse(period['year']?.toString() ?? '2026') ?? 2026,
      totalIncome: double.tryParse(json['total_income']?.toString() ?? '0') ?? 0.0,
      totalExpense: double.tryParse(json['total_expense']?.toString() ?? '0') ?? 0.0,
      netBalance: double.tryParse(json['net_balance']?.toString() ?? '0') ?? 0.0,
      activeSubscriptionsCount: int.tryParse(json['active_subscriptions_count']?.toString() ?? '0') ?? 0,
      estimatedMonthlySubscriptionCost: double.tryParse(json['estimated_monthly_subscription_cost']?.toString() ?? '0') ?? 0.0,
      upcomingSubscriptions: upcomingRaw.map((e) => SubscriptionModel.fromJson(e)).toList(),
      recentTransactions: recentRaw.map((e) => TransactionModel.fromJson(e)).toList(),
    );
  }
}

class ExpenseTrendModel {
  final String month;
  final String label;
  final double income;
  final double expense;

  ExpenseTrendModel({
    required this.month,
    required this.label,
    required this.income,
    required this.expense,
  });

  factory ExpenseTrendModel.fromJson(Map<String, dynamic> json) {
    return ExpenseTrendModel(
      month: json['month'] ?? '',
      label: json['label'] ?? '',
      income: double.tryParse(json['income']?.toString() ?? '0') ?? 0.0,
      expense: double.tryParse(json['expense']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class CategoryDistributionModel {
  final int categoryId;
  final String name;
  final String color;
  final double total;
  final double percentage;

  CategoryDistributionModel({
    required this.categoryId,
    required this.name,
    required this.color,
    required this.total,
    required this.percentage,
  });

  factory CategoryDistributionModel.fromJson(Map<String, dynamic> json) {
    return CategoryDistributionModel(
      categoryId: int.tryParse(json['category_id']?.toString() ?? '0') ?? 0,
      name: json['name'] ?? '',
      color: json['color'] ?? '#2563EB',
      total: double.tryParse(json['total']?.toString() ?? '0') ?? 0.0,
      percentage: double.tryParse(json['percentage']?.toString() ?? '0') ?? 0.0,
    );
  }
}
