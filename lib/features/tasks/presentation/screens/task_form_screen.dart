import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../providers/task_providers.dart';
import '../providers/draft_provider.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/isar_provider.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final String? taskId; // null = create mode, non-null = edit mode
  const TaskFormScreen({super.key, this.taskId});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _selectedDueDate;
  String _selectedStatus = 'To-Do';
  String? _selectedBlockedById;
  TaskModel? _editingTask;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Call _initializeForm after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeForm();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    if (widget.taskId == null) {
      // CREATE MODE: load from draft providers
      final title = ref.read(draftTitleProvider);
      final desc = ref.read(draftDescriptionProvider);
      final date = ref.read(draftDueDateProvider);
      final status = ref.read(draftStatusProvider);
      final blockedBy = ref.read(draftBlockedByProvider);
      setState(() {
        _titleController.text = title;
        _descriptionController.text = desc;
        _selectedDueDate = date;
        _selectedStatus = status;
        _selectedBlockedById = blockedBy;
        _isInitialized = true;
      });
    } else {
      // EDIT MODE: load from repository
      final repoAsync = ref.read(taskRepositoryProvider);
      repoAsync.whenData((repo) {
        final task = repo.getTaskById(widget.taskId!);
        if (task != null) {
          setState(() {
            _editingTask = task;
            _titleController.text = task.title;
            _descriptionController.text = task.description;
            _selectedDueDate = task.dueDate;
            _selectedStatus = task.status;
            _selectedBlockedById = task.blockedByTaskId;
            _isInitialized = true;
          });
        }
      });
    }
  }

  void _onTitleChanged(String value) {
    ref.read(draftTitleProvider.notifier).state = value;
  }

  void _onDescriptionChanged(String value) {
    ref.read(draftDescriptionProvider.notifier).state = value;
  }

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
        context: context,
        initialDate: _selectedDueDate ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        builder: (context, child) => Theme(
            data: ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(
                    primary: AppColors.primaryAccent,
                    surface: AppColors.surface)),
            child: child!));
    if (picked != null) {
      setState(() => _selectedDueDate = picked);
      if (widget.taskId == null) {
        ref.read(draftDueDateProvider.notifier).state = picked;
      }
    }
  }

  Future<void> _saveTask() async {
    // 1. Validate form
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a due date'),
          backgroundColor: AppColors.error));
      return;
    }

    // 2. Set loading true
    ref.read(taskFormLoadingProvider.notifier).state = true;

    try {
      final repoAsync = ref.read(taskRepositoryProvider);
      repoAsync.whenData((repo) async {
        if (widget.taskId == null) {
          // CREATE
          final task = TaskModel.create(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            dueDate: _selectedDueDate!,
            status: _selectedStatus,
            blockedByTaskId: _selectedBlockedById,
          );
          await repo.createTask(task); // has 2-second delay inside

          // Clear drafts on success
          final prefsAsync = ref.read(sharedPreferencesProvider);
          prefsAsync.whenData((prefs) async {
            await DraftService.clearDraft(prefs);
          });
          ref.read(draftTitleProvider.notifier).state = '';
          ref.read(draftDescriptionProvider.notifier).state = '';
          ref.read(draftDueDateProvider.notifier).state = null;
          ref.read(draftStatusProvider.notifier).state = 'To-Do';
          ref.read(draftBlockedByProvider.notifier).state = null;
        } else {
          // UPDATE
          final updated = _editingTask!.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            dueDate: _selectedDueDate,
            status: _selectedStatus,
            blockedByTaskId: _selectedBlockedById,
            updatedAt: DateTime.now(),
          );
          await repo.updateTask(updated); // has 2-second delay inside
        }

        // Refresh task list
        ref.invalidate(taskListProvider);

        if (mounted) {
          ref.read(taskFormLoadingProvider.notifier).state = false;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(
                  widget.taskId == null ? 'Task created!' : 'Task updated!'),
              backgroundColor: AppColors.primaryAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))));
          context.go('/');
        }
      });
    } catch (e) {
      if (mounted) {
        ref.read(taskFormLoadingProvider.notifier).state = false;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(taskFormLoadingProvider);
    final allTasksAsync = ref.watch(taskListProvider);

    // Get list of other tasks for "Blocked By" dropdown
    final otherTasks = allTasksAsync.maybeWhen(
        data: (tasks) => tasks.where((t) => t.id != widget.taskId).toList(),
        orElse: () => <TaskModel>[]);

    return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: AppColors.textPrimary),
                onPressed: () => context.go('/')),
            title: Text(widget.taskId == null ? 'New Task' : 'Edit Task',
                style: const TextStyle(
                    fontFamily: 'Syne',
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontSize: 20)),
            bottom: isLoading
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(3),
                    child: LinearProgressIndicator(
                        color: AppColors.primaryAccent,
                        backgroundColor: AppColors.surface))
                : null),
        body: !_isInitialized
            ? const Center(
                child:
                    CircularProgressIndicator(color: AppColors.primaryAccent))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                    key: _formKey,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // TITLE FIELD
                          TextFormField(
                                  controller: _titleController,
                                  onChanged: widget.taskId == null
                                      ? _onTitleChanged
                                      : null,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                      labelText: 'Task Title *',
                                      labelStyle: const TextStyle(
                                          color: AppColors.textSecondary),
                                      hintText: 'Enter task title...',
                                      hintStyle: const TextStyle(
                                          color: AppColors.textSecondary),
                                      filled: true,
                                      fillColor: AppColors.surface,
                                      border:
                                          OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(12),
                                              borderSide: BorderSide.none),
                                      focusedBorder:
                                          OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(12),
                                              borderSide:
                                                  const BorderSide(
                                                      color: AppColors
                                                          .primaryAccent,
                                                      width: 1.5))),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Title is required'
                                          : null)
                              .animate()
                              .fadeIn(duration: 300.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: AppSpacing.md),

                          // DESCRIPTION FIELD
                          TextFormField(
                                  controller: _descriptionController,
                                  onChanged: widget.taskId == null
                                      ? _onDescriptionChanged
                                      : null,
                                  maxLines: 3,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                      labelText: 'Description',
                                      labelStyle: const TextStyle(
                                          color: AppColors.textSecondary),
                                      hintText: 'Optional description...',
                                      hintStyle: const TextStyle(
                                          color: AppColors.textSecondary),
                                      filled: true,
                                      fillColor: AppColors.surface,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: BorderSide.none),
                                      focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                              color: AppColors.primaryAccent,
                                              width: 1.5))))
                              .animate()
                              .fadeIn(duration: 300.ms, delay: 60.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: AppSpacing.md),

                          // DUE DATE PICKER
                          GestureDetector(
                                  onTap: _selectDueDate,
                                  child: Container(
                                      padding: const EdgeInsets.all(AppSpacing.md),
                                      decoration:
                                          BoxDecoration(
                                              color: AppColors.surface,
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                      child: Row(children: [
                                        const Icon(Icons.calendar_today,
                                            color: AppColors.primaryAccent,
                                            size: 20),
                                        const SizedBox(width: AppSpacing.sm),
                                        Text(
                                            _selectedDueDate == null
                                                ? 'Select Due Date *'
                                                : DateFormat('MMM dd, yyyy')
                                                    .format(_selectedDueDate!),
                                            style: TextStyle(
                                                color: _selectedDueDate == null
                                                    ? AppColors.textSecondary
                                                    : AppColors.textPrimary)),
                                        const Spacer(),
                                        const Icon(Icons.chevron_right,
                                            color: AppColors.textSecondary),
                                      ])))
                              .animate()
                              .fadeIn(duration: 300.ms, delay: 120.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: AppSpacing.md),

                          // STATUS DROPDOWN
                          DropdownButtonFormField<String>(
                                  initialValue: _selectedStatus,
                                  dropdownColor: AppColors.surface,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                      labelText: 'Status',
                                      labelStyle: const TextStyle(
                                          color: AppColors.textSecondary),
                                      filled: true,
                                      fillColor: AppColors.surface,
                                      border:
                                          OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide.none)),
                                  items: ['To-Do', 'In Progress', 'Done']
                                      .map(
                                          (s) =>
                                              DropdownMenuItem(
                                                  value: s, child: Text(s)))
                                      .toList(),
                                  onChanged: (v) {
                                    setState(
                                        () => _selectedStatus = v ?? 'To-Do');
                                    if (widget.taskId == null) {
                                      ref
                                          .read(draftStatusProvider.notifier)
                                          .state = v ?? 'To-Do';
                                    }
                                  })
                              .animate()
                              .fadeIn(duration: 300.ms, delay: 180.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: AppSpacing.md),

                          // BLOCKED BY DROPDOWN
                          DropdownButtonFormField<String?>(
                                  initialValue: _selectedBlockedById,
                                  dropdownColor: AppColors.surface,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                      labelText: 'Blocked By',
                                      labelStyle: const TextStyle(
                                          color: AppColors.textSecondary),
                                      helperText:
                                          'This task cannot start until selected task is Done',
                                      helperStyle: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11),
                                      filled: true,
                                      fillColor: AppColors.surface,
                                      border:
                                          OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide.none)),
                                  items: [
                                    const DropdownMenuItem<String?>(
                                        value: null,
                                        child: Text('None',
                                            style: TextStyle(
                                                color:
                                                    AppColors.textSecondary))),
                                    ...otherTasks.map((t) =>
                                        DropdownMenuItem<String?>(
                                            value: t.id,
                                            child: Text(t.title,
                                                overflow:
                                                    TextOverflow.ellipsis)))
                                  ],
                                  onChanged: (v) {
                                    setState(() => _selectedBlockedById = v);
                                    if (widget.taskId == null) {
                                      ref
                                          .read(draftBlockedByProvider.notifier)
                                          .state = v;
                                    }
                                  })
                              .animate()
                              .fadeIn(duration: 300.ms, delay: 240.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: AppSpacing.xl),

                          // SAVE BUTTON
                          SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                      onPressed: isLoading ? null : _saveTask,
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primaryAccent,
                                          disabledBackgroundColor: AppColors
                                              .primaryAccent
                                              .withOpacity(0.5),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12))),
                                      child: isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2))
                                          : Text(
                                              widget.taskId == null
                                                  ? 'Save Task'
                                                  : 'Update Task',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16))))
                              .animate()
                              .fadeIn(duration: 300.ms, delay: 300.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: AppSpacing.xl),
                        ]))));
  }
}
