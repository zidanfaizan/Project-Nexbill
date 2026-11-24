import '../../../categories/data/models/category_model.dart';

class SubscriptionModel {
  final int id;
  final int userId;
  final int categoryId;
  final String name;
  final double cost;
  final String billingCycle; // weekly, monthly, quarterly, yearly
  final double normalizedMonthlyCost;
  final String? startDate;
  final String? nextBillingDate;
  final int? daysRemaining;
  final int reminderDaysBefore;
  final bool autoRenew;
  final String status; // active, paused, cancelled
  final String? notes;
  final CategoryModel? category;

  SubscriptionModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.name,
    required this.cost,
    required this.billingCycle,
    required this.normalizedMonthlyCost,
    this.startDate,
    this.nextBillingDate,
    this.daysRemaining,
    required this.reminderDaysBefore,
    required this.autoRenew,
    required this.status,
    this.notes,
    this.category,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      categoryId: json['category_id'] is int ? json['category_id'] : int.parse(json['category_id'].toString()),
      name: json['name'] ?? '',
      cost: double.tryParse(json['cost'].toString()) ?? 0.0,
      billingCycle: json['billing_cycle'] ?? 'monthly',
      normalizedMonthlyCost: double.tryParse(json['normalized_monthly_cost']?.toString() ?? '0') ?? 0.0,
      startDate: json['start_date'],
      nextBillingDate: json['next_billing_date'],
      daysRemaining: json['days_remaining'] != null ? int.tryParse(json['days_remaining'].toString()) : null,
      reminderDaysBefore: int.tryParse(json['reminder_days_before']?.toString() ?? '3') ?? 3,
      autoRenew: json['auto_renew'] == true,
      status: json['status'] ?? 'active',
      notes: json['notes'],
      category: json['category'] != null ? CategoryModel.fromJson(json['category']) : null,
    );
  }

  bool get isActive => status == 'active';
  bool get isPaused => status == 'paused';
  bool get isCancelled => status == 'cancelled';

  String get billingCycleLabel {
    switch (billingCycle) {
      case 'weekly':
        return 'Mingguan';
      case 'monthly':
        return 'Bulanan';
      case 'quarterly':
        return '3 Bulan (Kuartalan)';
      case 'yearly':
        return 'Tahunan';
      default:
        return billingCycle;
    }
  }
}
