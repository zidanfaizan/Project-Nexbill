import '../../../categories/data/models/category_model.dart';

class TransactionModel {
  final int id;
  final int userId;
  final int categoryId;
  final int? subscriptionId;
  final double amount;
  final String type; // income | expense
  final String description;
  final String transactionDate;
  final String? subscriptionDueDate;
  final String paymentMethod;
  final String? notes;
  final CategoryModel? category;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    this.subscriptionId,
    required this.amount,
    required this.type,
    required this.description,
    required this.transactionDate,
    this.subscriptionDueDate,
    required this.paymentMethod,
    this.notes,
    this.category,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      categoryId: json['category_id'] is int ? json['category_id'] : int.parse(json['category_id'].toString()),
      subscriptionId: json['subscription_id'] != null ? int.parse(json['subscription_id'].toString()) : null,
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      type: json['type'] ?? 'expense',
      description: json['description'] ?? '',
      transactionDate: json['transaction_date'] ?? '',
      subscriptionDueDate: json['subscription_due_date'],
      paymentMethod: json['payment_method'] ?? 'Cash',
      notes: json['notes'],
      category: json['category'] != null ? CategoryModel.fromJson(json['category']) : null,
    );
  }

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
}
