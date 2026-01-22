// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/task.dart';

class StatusChip extends StatelessWidget {
  final TaskStatus status;
  final bool isSelected;
  final VoidCallback? onTap;

  const StatusChip({
    super.key,
    required this.status,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    Color borderColor;

    switch (status) {
      case TaskStatus.notStarted:
        backgroundColor = isSelected
            ? AppColors.notStarted
            : AppColors.notStarted.withOpacity(0.1);
        textColor = isSelected ? Colors.white : AppColors.notStarted;
        borderColor = AppColors.notStarted;
        break;
      case TaskStatus.inProgress:
        backgroundColor = isSelected
            ? AppColors.inProgress
            : AppColors.inProgress.withOpacity(0.1);
        textColor = isSelected ? Colors.white : AppColors.inProgress;
        borderColor = AppColors.inProgress;
        break;
      case TaskStatus.completed:
        backgroundColor = isSelected
            ? AppColors.completed
            : AppColors.completed.withOpacity(0.1);
        textColor = isSelected ? Colors.white : AppColors.completed;
        borderColor = AppColors.completed;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: isSelected ? 0 : 1),
        ),
        child: Text(
          status.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class PriorityChip extends StatelessWidget {
  final Priority priority;
  final bool isSelected;
  final VoidCallback? onTap;

  const PriorityChip({
    super.key,
    required this.priority,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (priority) {
      case Priority.low:
        backgroundColor = isSelected
            ? AppColors.priorityLow
            : AppColors.priorityLow.withOpacity(0.1);
        textColor = isSelected ? Colors.white : AppColors.priorityLow;
        break;
      case Priority.medium:
        backgroundColor = isSelected
            ? AppColors.priorityMedium
            : AppColors.priorityMedium.withOpacity(0.1);
        textColor = isSelected ? Colors.white : AppColors.priorityMedium;
        break;
      case Priority.high:
        backgroundColor = isSelected
            ? AppColors.priorityHigh
            : AppColors.priorityHigh.withOpacity(0.1);
        textColor = isSelected ? Colors.white : AppColors.priorityHigh;
        break;
      case Priority.urgent:
        backgroundColor = isSelected
            ? AppColors.priorityUrgent
            : AppColors.priorityUrgent.withOpacity(0.1);
        textColor = isSelected ? Colors.white : AppColors.priorityUrgent;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: textColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              priority.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final IconData? icon;

  const FilterChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
