import 'package:flutter/material.dart';

class CategoryModel {
  final int id;
  final int userId;
  final String name;
  final String type; // income | expense
  final String icon;
  final String color;

  CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      name: json['name'] ?? '',
      type: json['type'] ?? 'expense',
      icon: json['icon'] ?? 'folder',
      color: json['color'] ?? '#2563EB',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'icon': icon,
      'color': color,
    };
  }

  Color get parsedColor {
    try {
      final hex = color.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF2563EB);
    }
  }

  IconData get iconData {
    switch (icon) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'school':
        return Icons.school;
      case 'movie':
        return Icons.movie;
      case 'subscriptions':
        return Icons.subscriptions;
      case 'payments':
        return Icons.payments;
      case 'savings':
        return Icons.savings;
      case 'laptop':
        return Icons.laptop;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'home':
        return Icons.home;
      default:
        return Icons.category;
    }
  }
}
