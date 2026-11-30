import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../data/models/transaction_model.dart';

class TransactionsState {
  final List<TransactionModel> transactions;
  final bool isLoading;
  final String? errorMessage;
  final String? selectedType; // null = all, 'income', 'expense'
  final int? selectedCategoryId;
  final String searchQuery;

  const TransactionsState({
    this.transactions = const [],
    this.isLoading = false,
    this.errorMessage,
    this.selectedType,
    this.selectedCategoryId,
    this.searchQuery = '',
  });

  TransactionsState copyWith({
    List<TransactionModel>? transactions,
    bool? isLoading,
    String? errorMessage,
    String? selectedType,
    int? selectedCategoryId,
    String? searchQuery,
    bool clearType = false,
    bool clearCategory = false,
  }) {
    return TransactionsState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class TransactionsNotifier extends StateNotifier<TransactionsState> {
  final Ref _ref;
  final ApiClient _apiClient = ApiClient();

  TransactionsNotifier(this._ref) : super(const TransactionsState()) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final queryParams = <String, String>{};
      if (state.selectedType != null) queryParams['type'] = state.selectedType!;
      if (state.selectedCategoryId != null) queryParams['category_id'] = state.selectedCategoryId.toString();
      if (state.searchQuery.isNotEmpty) queryParams['search'] = state.searchQuery;

      final queryString = queryParams.isNotEmpty
          ? '?${Uri(queryParameters: queryParams).query}'
          : '';

      final response = await _apiClient.dio.get('/v1/transactions$queryString');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final rawList = response.data['data'] as List? ?? [];
        final list = rawList.map((e) => TransactionModel.fromJson(e)).toList();
        state = state.copyWith(transactions: list, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiClient.extractErrorMessage(e),
      );
    }
  }

  void setTypeFilter(String? type) {
    if (type == null) {
      state = state.copyWith(clearType: true);
    } else {
      state = state.copyWith(selectedType: type);
    }
    loadTransactions();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    loadTransactions();
  }

  Future<bool> addTransaction({
    required int categoryId,
    required double amount,
    required String type,
    required String description,
    required String transactionDate,
    String paymentMethod = 'Cash',
    String? notes,
  }) async {
    try {
      final response = await _apiClient.dio.post('/v1/transactions', data: {
        'category_id': categoryId,
        'amount': amount,
        'type': type,
        'description': description.trim(),
        'transaction_date': transactionDate,
        'payment_method': paymentMethod,
        'notes': notes?.trim(),
      });

      if (response.statusCode == 201 && response.data['success'] == true) {
        await Future.wait([
          loadTransactions(),
          _ref.read(dashboardProvider.notifier).refresh(),
        ]);
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> deleteTransaction(int id) async {
    try {
      final response = await _apiClient.dio.delete('/v1/transactions/$id');
      if (response.statusCode == 200) {
        state = state.copyWith(
          transactions: state.transactions.where((t) => t.id != id).toList(),
        );
        await _ref.read(dashboardProvider.notifier).refresh();
        return true;
      }
    } catch (_) {}
    return false;
  }
}

final transactionsProvider = StateNotifierProvider<TransactionsNotifier, TransactionsState>((ref) {
  return TransactionsNotifier(ref);
});
