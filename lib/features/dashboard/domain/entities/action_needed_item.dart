import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

class ActionNeededItem extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBackgroundColor;
  final int count;
  final String routeName;
  final bool isCompleted;

  const ActionNeededItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBackgroundColor,
    required this.count,
    this.routeName = '',
    this.isCompleted = false,
  });

  bool get isMaintenance =>
      id.toLowerCase().contains('maintenance') ||
      title.toLowerCase().contains('maintenance');

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        icon,
        iconBackgroundColor,
        count,
        routeName,
        isCompleted,
      ];
}
