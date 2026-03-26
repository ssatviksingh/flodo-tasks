import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/task_providers.dart';

class FilterChipBar extends ConsumerWidget {
  const FilterChipBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusFilter = ref.watch(statusFilterProvider);

    final filters = ['All', 'To-Do', 'In Progress', 'Done'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: filters.map((filter) {
          final isSelected = statusFilter == (filter == 'All' ? null : filter);
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) => ref.read(statusFilterProvider.notifier).state =
                  isSelected ? null : filter,
              selectedColor: AppColors.primaryAccent,
              checkmarkColor: Colors.white,
              side: isSelected
                  ? BorderSide.none
                  : const BorderSide(
                      color: AppColors.textSecondary,
                      width: 0.5,
                    ),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
              backgroundColor:
                  isSelected ? AppColors.primaryAccent : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
