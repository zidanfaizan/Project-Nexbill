import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/notification_service.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';
import '../../data/models/subscription_model.dart';

class SubscriptionsState {
  final List<SubscriptionModel> subscriptions;
  final bool isLoading;
  final String? errorMessage;

  const SubscriptionsState({
    this.subscriptions = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  double get totalMonthlyEstimatedCost {
    return subscriptions
        .where((s) => s.isActive)
        .fold(0.0, (sum, item) => sum + item.normalizedMonthlyCost);
  }

  int get activeCount => subscriptions.where((s) => s.isActive).length;

  SubscriptionsState copyWith({
    List<SubscriptionModel>? subscriptions,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SubscriptionsState(
      subscriptions: subscriptions ?? this.subscriptions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class SubscriptionsNotifier extends StateNotifier<SubscriptionsState> {
  final Ref _ref;
  final ApiClient _apiClient = ApiClient();

  SubscriptionsNotifier(this._ref) : super(const SubscriptionsState()) {
    loadSubscriptions();
  }

  Future<void> loadSubscriptions() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _apiClient.dio.get('/v1/subscriptions');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final rawList = response.data['data'] as List? ?? [];
        final list = rawList.map((e) => SubscriptionModel.fromJson(e)).toList();
        state = state.copyWith(subscriptions: list, isLoading: false);
        NotificationService().syncSubscriptionsReminders(list);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiClient.extractErrorMessage(e),
      );
    }
  }

  Future<bool> addSubscription({
    required int categoryId,
    required String name,
    required double cost,
    required String billingCycle,
    required String startDate,
    String? nextBillingDate,
    int reminderDaysBefore = 3,
    String? notes,
  }) async {
    try {
      final response = await _apiClient.dio.post('/v1/subscriptions', data: {
        'category_id': categoryId,
        'name': name.trim(),
        'cost': cost,
        'billing_cycle': billingCycle,
        'start_date': startDate,
        'next_billing_date': nextBillingDate ?? startDate,
        'reminder_days_before': reminderDaysBefore,
        'notes': notes?.trim(),
      });

      if (response.statusCode == 201 && response.data['success'] == true) {
        await Future.wait([
          loadSubscriptions(),
          _ref.read(dashboardProvider.notifier).refresh(),
        ]);
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> markAsPaid(int subscriptionId, {String? paymentMethod}) async {
    try {
      final now = DateTime.now();
      final localDate =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final response = await _apiClient.dio.post('/v1/subscriptions/$subscriptionId/pay', data: {
        'payment_date': localDate,
        'payment_method': paymentMethod ?? 'Transfer',
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        await Future.wait([
          loadSubscriptions(),
          _ref.read(transactionsProvider.notifier).loadTransactions(),
          _ref.read(dashboardProvider.notifier).refresh(),
        ]);
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> deleteSubscription(int id) async {
    try {
      final response = await _apiClient.dio.delete('/v1/subscriptions/$id');
      if (response.statusCode == 200) {
        NotificationService().cancel(id);
        state = state.copyWith(
          subscriptions: state.subscriptions.where((s) => s.id != id).toList(),
        );
        await _ref.read(dashboardProvider.notifier).refresh();
        return true;
      }
    } catch (_) {}
    return false;
  }
}

final subscriptionsProvider = StateNotifierProvider<SubscriptionsNotifier, SubscriptionsState>((ref) {
  return SubscriptionsNotifier(ref);
});
