import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/task_model.dart';

class TaskCard extends ConsumerWidget {
  final TaskModel task;
  final String searchQuery;
  final bool isBlocked;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.searchQuery,
    required this.isBlocked,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget cardContent = Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Title + Status + Menu
            Row(
              children: [
                Expanded(
                  child: buildHighlightedText(
                    task.title,
                    searchQuery,
                    AppTextStyles.titleLarge
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                _buildStatusBadge(task.status),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.textSecondary,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // Row 2: Description
            Text(
              task.description,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            // Row 3: Date + Blocked
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  DateFormat('MMM dd, yyyy').format(task.dueDate),
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textSecondary),
                ),
                if (isBlocked) ...[
                  const SizedBox(width: AppSpacing.md),
                  const Icon(Icons.lock, size: 14, color: AppColors.error),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Blocked',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: const Duration(milliseconds: 300))
        .slideY(begin: 0.1, end: 0);

    if (isBlocked) {
      cardContent = Opacity(
        opacity: 0.45,
        child: Container(
          decoration: BoxDecoration(
            border: const Border(
              left: BorderSide(color: AppColors.error, width: 3),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'To-Do':
        bgColor = const Color(0xFF374151);
        textColor = AppColors.textSecondary;
        break;
      case 'In Progress':
        bgColor = const Color(0xFF0E4F6B);
        textColor = AppColors.secondaryAccent;
        break;
      case 'Done':
        bgColor = const Color(0xFF064E3B);
        textColor = const Color(0xFF34D399);
        break;
      default:
        bgColor = AppColors.surface;
        textColor = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: AppTextStyles.labelSmall.copyWith(color: textColor),
      ),
    );
  }

  Widget buildHighlightedText(
      String fullText, String query, TextStyle baseStyle) {
    if (query.isEmpty) {
      return Text(fullText, style: baseStyle);
    }

    final lowerFull = fullText.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerFull.indexOf(lowerQuery);

    if (index == -1) {
      return Text(fullText, style: baseStyle);
    }

    final before = fullText.substring(0, index);
    final match = fullText.substring(index, index + query.length);
    final after = fullText.substring(index + query.length);

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(text: before, style: baseStyle),
          TextSpan(
            text: match,
            style: baseStyle.copyWith(
              backgroundColor: const Color(0xFFFDE68A),
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: after, style: baseStyle),
        ],
      ),
    );
  }
}
