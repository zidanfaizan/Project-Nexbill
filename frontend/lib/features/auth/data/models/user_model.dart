class UserModel {
  final int id;
  final String name;
  final String email;
  final String currency;
  final bool emailReminderEnabled;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.currency,
    required this.emailReminderEnabled,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      currency: json['currency'] ?? 'IDR',
      emailReminderEnabled: json['email_reminder_enabled'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'currency': currency,
      'email_reminder_enabled': emailReminderEnabled,
    };
  }
}
