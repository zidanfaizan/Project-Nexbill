class NotificationModel {
  final int id;
  final int subscriptionId;
  final String? subscriptionName;
  final double subscriptionCost;
  final String? subscriptionDueDate;
  final String? remindAt;
  final String status;
  final String? sentAt;
  final String? readAt;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.subscriptionId,
    this.subscriptionName,
    required this.subscriptionCost,
    this.subscriptionDueDate,
    this.remindAt,
    required this.status,
    this.sentAt,
    this.readAt,
    required this.isRead,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      subscriptionId: json['subscription_id'] is int ? json['subscription_id'] : int.parse(json['subscription_id'].toString()),
      subscriptionName: json['subscription_name'],
      subscriptionCost: double.tryParse(json['subscription_cost']?.toString() ?? '0') ?? 0.0,
      subscriptionDueDate: json['subscription_due_date'],
      remindAt: json['remind_at'],
      status: json['status'] ?? 'scheduled',
      sentAt: json['sent_at'],
      readAt: json['read_at'],
      isRead: json['is_read'] == true,
    );
  }
}
