import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/services/permission_service.dart';
import '../../data/repositories/checklist_repository.dart';
import '../../data/repositories/team_repository.dart';
import '../../domain/entities/checklist_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/auth_provider.dart';

class ChecklistDetailScreen extends StatefulWidget {
  final ChecklistEntity? checklist;

  const ChecklistDetailScreen({super.key, this.checklist});

  @override
  State<ChecklistDetailScreen> createState() => _ChecklistDetailScreenState();
}

class _ChecklistDetailScreenState extends State<ChecklistDetailScreen> {
  late List<TaskEntity> _tasks;
  late String _title;
  late String? _description;

  final ChecklistRepository _checklistRepository = ChecklistRepository();
  final TeamRepository _teamRepository = TeamRepository();

  List<Map<String, dynamic>> _activities = [];
  bool _isLoadingActivities = false;

  // Permission helpers
  String? get _userRole {
    final authProvider = context.read<AuthProvider>();
    return authProvider.userRole;
  }

  String? get _currentUserId {
    final authProvider = context.read<AuthProvider>();
    return authProvider.user?.id;
  }

  bool get _isTeamChecklist => widget.checklist?.visibility == 'team';

  bool get _canEdit => PermissionService.canEditChecklist(
    role: _userRole,
    checklistOwnerId: widget.checklist?.ownerId,
    currentUserId: _currentUserId,
    isTeamChecklist: _isTeamChecklist,
  );

  bool get _canAddTask => PermissionService.canAddTask(
    role: _userRole,
    checklistOwnerId: widget.checklist?.ownerId,
    currentUserId: _currentUserId,
    isTeamChecklist: _isTeamChecklist,
  );

  bool get _canDeleteTask => PermissionService.canDeleteTask(
    role: _userRole,
    checklistOwnerId: widget.checklist?.ownerId,
    currentUserId: _currentUserId,
    isTeamChecklist: _isTeamChecklist,
  );

  bool get _showMenu => PermissionService.shouldShowThreeDotMenu(
    role: _userRole,
    checklistOwnerId: widget.checklist?.ownerId,
    currentUserId: _currentUserId,
    isTeamChecklist: _isTeamChecklist,
  );

  bool get _isViewer => PermissionService.isViewer(_userRole);

  @override
  void initState() {
    super.initState();
    _title = widget.checklist?.title ?? 'Project Launch';
    _description = widget.checklist?.description ?? 'Launch the new marketing website with all required features and content.';
    _tasks = widget.checklist?.tasks ?? [
      const TaskEntity(id: '1', title: 'Finalize design mockups', isCompleted: true),
      const TaskEntity(id: '2', title: 'Complete frontend development', isCompleted: true),
      const TaskEntity(id: '3', title: 'Set up analytics', isCompleted: false),
      const TaskEntity(id: '4', title: 'Write launch announcement', isCompleted: false),
      const TaskEntity(id: '5', title: 'Schedule social media posts', isCompleted: false),
    ];

    // Fetch activity if shared
    final shareId = widget.checklist?.shareId;
    if (shareId != null && shareId.isNotEmpty) {
      _fetchActivity(shareId);
    }
  }

  Future<void> _fetchActivity(String shareId) async {
    setState(() => _isLoadingActivities = true);
    try {
      final activities = await _checklistRepository.getSharedActivity(shareId: shareId);
      setState(() {
        _activities = activities;
        _isLoadingActivities = false;
      });
    } catch (e) {
      setState(() => _isLoadingActivities = false);
    }
  }

  int get _completedCount => _tasks.where((t) => t.isCompleted).length;
  int get _totalCount => _tasks.length;
  double get _progress => _totalCount > 0 ? _completedCount / _totalCount : 0.0;
  int get _progressPercent => (_progress * 100).round();

  Future<void> _toggleTask(int index) async {
    final task = _tasks[index];
    final newCompletedState = !task.isCompleted;

    // If completing a task, show note popup
    if (newCompletedState) {
      _showCompleteTaskDialog(index);
      return;
    }

    // If uncompleting, just toggle directly
    _performToggleTask(index, null);
  }

  void _showCompleteTaskDialog(int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final task = _tasks[index];
    final noteController = TextEditingController();

    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(150),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCard.withAlpha(230)
                          : Colors.white.withAlpha(245),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withAlpha(15)
                            : Colors.white.withAlpha(90),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(40),
                          blurRadius: 40,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top gradient banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.success.withAlpha(20),
                                AppColors.primaryLight.withAlpha(12),
                              ],
                            ),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                          ),
                          child: Column(
                            children: [
                              // Animated-style icon
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.success.withAlpha(25),
                                      AppColors.success.withAlpha(15),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: AppColors.success.withAlpha(40),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.success.withAlpha(20),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Container(
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [AppColors.success, Color(0xFF059669)],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.success.withAlpha(50),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Iconsax.tick_circle,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              // Title
                              Text(
                                'Complete Task',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Mark this task as done',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Task name card
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          child: Transform.translate(
                            offset: const Offset(0, -12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurface : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isDark ? AppColors.darkBorder : AppColors.gray200,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(8),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withAlpha(15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Iconsax.task_square,
                                      size: 18,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      task.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                        height: 1.3,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Note section
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: AppColors.info.withAlpha(15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Iconsax.note_text,
                                      size: 14,
                                      color: AppColors.info,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Add a note',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isDark ? AppColors.darkSurface : AppColors.gray100,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Optional',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: noteController,
                                maxLines: 3,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  height: 1.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'How did it go? Any comments...',
                                  hintStyle: TextStyle(
                                    color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                                    fontSize: 14,
                                  ),
                                  filled: true,
                                  fillColor: isDark ? AppColors.darkSurface : AppColors.gray100.withAlpha(180),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: isDark ? AppColors.darkBorder : AppColors.gray200,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: isDark ? AppColors.darkBorder : AppColors.gray200,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: AppColors.success,
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.all(16),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Buttons
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          child: Row(
                            children: [
                              // Skip button
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _performToggleTask(index, null);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    side: BorderSide(
                                      color: isDark ? AppColors.darkBorder : AppColors.gray300,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Iconsax.arrow_right_1,
                                        size: 18,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Skip',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Complete button
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _performToggleTask(index, noteController.text.trim().isEmpty ? null : noteController.text.trim());
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    shadowColor: AppColors.success.withAlpha(40),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Iconsax.tick_circle, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        'Complete',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                        // Close button
                        Positioned(
                          top: 12,
                          right: 12,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(ctx),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withAlpha(15) : Colors.black.withAlpha(8),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: isDark ? AppColors.darkTextMuted : AppColors.gray500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _performToggleTask(int index, String? note) async {
    final checklistId = widget.checklist?.id;
    final task = _tasks[index];
    final newCompletedState = !task.isCompleted;

    // Update UI immediately
    setState(() {
      _tasks[index] = task.copyWith(isCompleted: newCompletedState);
    });

    if (checklistId == null) {
      _showToast(newCompletedState ? 'Task completed!' : 'Task marked incomplete');
      return;
    }

    try {
      await _checklistRepository.toggleTask(
        checklistId: checklistId,
        taskIndex: index,
        note: note,
      );
      _showToast(newCompletedState ? 'Task completed!' : 'Task marked incomplete');
    } catch (e) {
      setState(() {
        _tasks[index] = task.copyWith(isCompleted: !newCompletedState);
      });
      _showToast('Failed to update task');
    }
  }

  void _deleteTask(int index) {
    final task = _tasks[index];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(30),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.trash,
                  color: AppColors.error,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Text(
                'Delete Task?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              // Task name
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.gray100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              // Description
              Text(
                'This action cannot be undone.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: isDark ? AppColors.darkBorder : AppColors.gray300,
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _performDeleteTask(index);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _performDeleteTask(int index) async {
    final checklistId = widget.checklist?.id;
    final task = _tasks[index];

    // Update UI immediately
    setState(() {
      _tasks.removeAt(index);
    });

    // If no checklist ID, just update locally
    if (checklistId == null) {
      _showToast('Task deleted');
      return;
    }

    // Call API to delete task
    try {
      await _checklistRepository.deleteTask(
        checklistId: checklistId,
        taskIndex: index,
      );
      _showToast('Task deleted');
    } catch (e) {
      // Revert on error
      setState(() {
        _tasks.insert(index, task);
      });
      _showToast('Failed to delete task');
    }
  }

  void _addTask() {
    _showAddTaskModal();
  }

  void _showAddTaskModal() {
    final nameController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checklistId = widget.checklist?.id;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCard.withAlpha(200)
                        : Colors.white.withAlpha(220),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withAlpha(20)
                          : Colors.white.withAlpha(80),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(30),
                        blurRadius: 30,
                        offset: const Offset(0, -8),
                      ),
                    ],
                  ),
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.gray300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Header with icon
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withAlpha(15),
                          AppColors.emerald100.withAlpha(30),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(30),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.emerald400, AppColors.emerald600],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withAlpha(40),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(Iconsax.add_circle, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add New Task',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Create a task for this checklist',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Input field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Iconsax.edit_2,
                              size: 16,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Task Name',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '*',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: nameController,
                          autofocus: true,
                          style: TextStyle(
                            fontSize: 15,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'What needs to be done?',
                            hintStyle: TextStyle(
                              color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                            ),
                            filled: true,
                            fillColor: isDark ? AppColors.darkSurface : AppColors.gray100,
                            prefixIcon: Icon(
                              Iconsax.task,
                              size: 20,
                              color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Buttons
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isLoading ? null : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              side: BorderSide(
                                color: isDark ? AppColors.darkBorder : AppColors.gray300,
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (nameController.text.trim().isEmpty) {
                                      _showToast('Please enter a task name');
                                      return;
                                    }

                                    final taskText = nameController.text.trim();

                                    // If no checklist ID, add locally only
                                    if (checklistId == null) {
                                      setState(() {
                                        _tasks.add(TaskEntity(
                                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                                          title: taskText,
                                        ));
                                      });
                                      Navigator.pop(ctx);
                                      _showToast('Task added!');
                                      return;
                                    }

                                    // Call API to add task
                                    setModalState(() => isLoading = true);

                                    try {
                                      final response = await _checklistRepository.addTask(
                                        checklistId: checklistId,
                                        text: taskText,
                                      );

                                      // Get the new task from response
                                      final checklist = response['checklist'] ?? response;
                                      final tasks = checklist['tasks'] as List<dynamic>?;

                                      if (tasks != null && tasks.isNotEmpty) {
                                        // Get the last task (newly added)
                                        final newTaskData = tasks.last as Map<String, dynamic>;
                                        final newTask = TaskEntity(
                                          id: newTaskData['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
                                          title: newTaskData['text'] ?? taskText,
                                          isCompleted: newTaskData['completed'] ?? false,
                                        );

                                        setState(() {
                                          _tasks.add(newTask);
                                        });
                                      } else {
                                        // Fallback: add locally
                                        setState(() {
                                          _tasks.add(TaskEntity(
                                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                                            title: taskText,
                                          ));
                                        });
                                      }

                                      if (mounted) {
                                        Navigator.pop(ctx);
                                        _showToast('Task added!');
                                      }
                                    } catch (e) {
                                      setModalState(() => isLoading = false);
                                      _showToast('Failed to add task');
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Iconsax.add, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'Add Task',
                                        style: TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
          },
        );
      },
    );
  }

  void _showShareModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checklistId = widget.checklist?.id;

    if (checklistId == null) {
      _showToast('Cannot share this checklist');
      return;
    }

    // Calculate progress
    final completedCount = _tasks.where((t) => t.isCompleted).length;
    final totalCount = _tasks.length;
    final progressPercent = totalCount > 0 ? ((completedCount / totalCount) * 100).round() : 0;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        bool allowParticipation = true;
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCard.withAlpha(200)
                        : Colors.white.withAlpha(220),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withAlpha(20)
                          : Colors.white.withAlpha(80),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(30),
                        blurRadius: 30,
                        offset: const Offset(0, -8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle bar
                      const SizedBox(height: 12),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkBorder : AppColors.gray300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Header
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.warning.withAlpha(15),
                              AppColors.terracottaLight.withAlpha(30),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.warning.withAlpha(30),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [AppColors.warning, AppColors.terracotta],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.warning.withAlpha(40),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(Iconsax.share, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Share Summary',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Share progress with a link',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Progress Summary Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.gray100,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.gray200,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Iconsax.document_text,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Progress bar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: totalCount > 0 ? completedCount / totalCount : 0,
                                  backgroundColor: isDark ? AppColors.darkBorder : AppColors.gray200,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    progressPercent == 100 ? AppColors.success : AppColors.primary,
                                  ),
                                  minHeight: 8,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$completedCount of $totalCount tasks completed',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: progressPercent == 100
                                          ? AppColors.successBgLight
                                          : AppColors.primary.withAlpha(20),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '$progressPercent%',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: progressPercent == 100 ? AppColors.success : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Toggle for participation
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.gray100,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.gray200,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Iconsax.user_tick,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Allow Participation',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Others can check tasks',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch.adaptive(
                                value: allowParticipation,
                                onChanged: isLoading ? null : (value) {
                                  setModalState(() => allowParticipation = value);
                                },
                                activeTrackColor: AppColors.primary,
                                activeThumbColor: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Buttons
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isLoading ? null : () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  side: BorderSide(
                                    color: isDark ? AppColors.darkBorder : AppColors.gray300,
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () async {
                                          setModalState(() => isLoading = true);

                                          try {
                                            final response = await _checklistRepository.shareChecklist(
                                              checklistId: checklistId,
                                              allowAnonymousParticipation: allowParticipation,
                                            );

                                            // Extract share link from response
                                            final link = response['shareLink'] ??
                                                         response['link'] ??
                                                         response['url'] ??
                                                         'https://doverify.app/s/${response['shareId'] ?? checklistId}';

                                            // Create visual progress bar
                                            final filledBars = (progressPercent / 10).round();
                                            final emptyBars = 10 - filledBars;
                                            final progressBar = '█' * filledBars + '░' * emptyBars;

                                            // Create motivational message based on progress
                                            String statusMessage;
                                            if (progressPercent == 0) {
                                              statusMessage = "*We haven't started yet. Let's get going!*";
                                            } else if (progressPercent < 25) {
                                              statusMessage = "*Just getting started. Keep it up!*";
                                            } else if (progressPercent < 50) {
                                              statusMessage = "*Making good progress!*";
                                            } else if (progressPercent < 75) {
                                              statusMessage = "*More than halfway there!*";
                                            } else if (progressPercent < 100) {
                                              statusMessage = "*Almost done! Final push!*";
                                            } else {
                                              statusMessage = "*All tasks completed! Great job!*";
                                            }

                                            // Get remaining and completed tasks
                                            final remainingTasks = _tasks.where((t) => !t.isCompleted).toList();
                                            final completedTasksList = _tasks.where((t) => t.isCompleted).toList();

                                            // Build task lists
                                            String taskSection = '';
                                            if (completedTasksList.isNotEmpty) {
                                              taskSection += '\n✅ Completed tasks:\n';
                                              for (final task in completedTasksList) {
                                                taskSection += '• ~~${task.title}~~\n';
                                              }
                                            }
                                            if (remainingTasks.isNotEmpty) {
                                              taskSection += '\n📝 Remaining tasks:\n';
                                              for (final task in remainingTasks) {
                                                taskSection += '• ${task.title}\n';
                                              }
                                            }

                                            // Build team/assignee section
                                            String sharedSection = '';
                                            final team = widget.checklist?.team;
                                            final assignees = widget.checklist?.assignees;

                                            if (team != null && team['name'] != null) {
                                              sharedSection += '\n👥 Team: ${team['name']}\n';
                                            }

                                            if (assignees != null && assignees.isNotEmpty) {
                                              final assigneeNames = assignees
                                                  .map((a) => a['name'] ?? a['email'] ?? 'Unknown')
                                                  .join(', ');
                                              sharedSection += '👤 Assigned to: $assigneeNames\n';
                                            }

                                            // Create full summary text
                                            final summaryText = '''
🎯 Quick update on "$_title":

📊 Progress: $completedCount/$totalCount tasks ($progressPercent%)
$progressBar

$statusMessage
$taskSection$sharedSection
🔗 $link
''';

                                            // Close modal and show share sheet
                                            if (ctx.mounted) {
                                              Navigator.pop(ctx);
                                            }
                                            Share.share(summaryText.trim());
                                          } catch (e) {
                                            setModalState(() => isLoading = false);
                                            _showToast('Failed to generate link');
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.warning,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Iconsax.share, size: 18),
                                            SizedBox(width: 8),
                                            Text(
                                              'Share',
                                              style: TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checklistId = widget.checklist?.id;

    if (checklistId == null) {
      _showToast('Cannot edit this checklist');
      return;
    }

    final nameController = TextEditingController(text: _title);
    final descriptionController = TextEditingController(text: _description ?? '');

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCard.withAlpha(200)
                        : Colors.white.withAlpha(220),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withAlpha(20)
                          : Colors.white.withAlpha(80),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(30),
                        blurRadius: 30,
                        offset: const Offset(0, -8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle bar
                      const SizedBox(height: 12),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkBorder : AppColors.gray300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Header
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.info.withAlpha(15),
                              AppColors.info.withAlpha(30),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.info.withAlpha(30),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [AppColors.info, AppColors.info.withAlpha(200)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.info.withAlpha(40),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(Iconsax.edit_2, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Edit Checklist',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Update name and description',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Name field
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Iconsax.document_text,
                                  size: 16,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Checklist Name',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  '*',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: nameController,
                              style: TextStyle(
                                fontSize: 15,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Enter checklist name',
                                hintStyle: TextStyle(
                                  color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                                ),
                                filled: true,
                                fillColor: isDark ? AppColors.darkSurface : AppColors.gray100,
                                prefixIcon: Icon(
                                  Iconsax.clipboard_text,
                                  size: 20,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: AppColors.info,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Description field
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Iconsax.note_text,
                                  size: 16,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Description',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '(optional)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: descriptionController,
                              maxLines: 3,
                              style: TextStyle(
                                fontSize: 15,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Add a description...',
                                hintStyle: TextStyle(
                                  color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                                ),
                                filled: true,
                                fillColor: isDark ? AppColors.darkSurface : AppColors.gray100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: AppColors.info,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.all(16),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Buttons
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isLoading ? null : () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  side: BorderSide(
                                    color: isDark ? AppColors.darkBorder : AppColors.gray300,
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () async {
                                        final newName = nameController.text.trim();
                                        if (newName.isEmpty) {
                                          _showToast('Please enter a name');
                                          return;
                                        }

                                        setModalState(() => isLoading = true);

                                        try {
                                          await _checklistRepository.updateChecklist(
                                            checklistId: checklistId,
                                            name: newName,
                                            description: descriptionController.text.trim(),
                                          );

                                          // Update local state
                                          setState(() {
                                            _title = newName;
                                            _description = descriptionController.text.trim().isEmpty
                                                ? null
                                                : descriptionController.text.trim();
                                          });

                                          if (ctx.mounted) {
                                            Navigator.pop(ctx);
                                          }
                                          _showToast('Checklist updated!');
                                        } catch (e) {
                                          setModalState(() => isLoading = false);
                                          _showToast('Failed to update checklist');
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.info,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Iconsax.tick_circle, size: 18),
                                          SizedBox(width: 8),
                                          Text(
                                            'Save Changes',
                                            style: TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteChecklistConfirmation() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checklistId = widget.checklist?.id;

    if (checklistId == null) {
      _showToast('Cannot delete this checklist');
      return;
    }

    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(150),
      builder: (ctx) {
        bool isDeleting = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCard.withAlpha(220)
                          : Colors.white.withAlpha(240),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withAlpha(20)
                            : Colors.white.withAlpha(80),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(30),
                          blurRadius: 30,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Warning icon
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(20),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Iconsax.trash,
                            color: AppColors.error,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Title
                        Text(
                          'Delete Checklist?',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Checklist name
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.gray100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Iconsax.document_text,
                                size: 18,
                                color: isDark ? AppColors.darkTextMuted : AppColors.gray500,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Warning text
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.error.withAlpha(30),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Iconsax.warning_2,
                                color: AppColors.error,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'This will permanently delete the checklist and all its tasks. This action cannot be undone.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? AppColors.errorTextDark : AppColors.errorTextLight,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isDeleting ? null : () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  side: BorderSide(
                                    color: isDark ? AppColors.darkBorder : AppColors.gray300,
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isDeleting
                                    ? null
                                    : () async {
                                        setDialogState(() => isDeleting = true);

                                        try {
                                          await _checklistRepository.deleteChecklist(
                                            checklistId: checklistId,
                                          );

                                          if (ctx.mounted) {
                                            Navigator.pop(ctx); // Close dialog
                                          }
                                          if (mounted) {
                                            Navigator.pop(context); // Go back to previous screen
                                            _showToast('Checklist deleted');
                                          }
                                        } catch (e) {
                                          setDialogState(() => isDeleting = false);
                                          _showToast('Failed to delete checklist');
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: isDeleting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Iconsax.trash, size: 18),
                                          SizedBox(width: 8),
                                          Text(
                                            'Delete',
                                            style: TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showOptionsModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCard.withAlpha(200)
                  : Colors.white.withAlpha(220),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(
                color: isDark
                    ? Colors.white.withAlpha(20)
                    : Colors.white.withAlpha(80),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(30),
                  blurRadius: 30,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.emerald400, AppColors.emerald600],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(40),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Iconsax.setting_2, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Checklist Options',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Manage your checklist',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Divider
            Divider(
              height: 1,
              color: isDark ? AppColors.darkBorder : AppColors.gray200,
            ),
            // Options list
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _buildOptionItem(Iconsax.edit_2, 'Edit Checklist', 'Change name and description', isDark, color: AppColors.info, onTap: () {
                      Navigator.pop(context);
                      _showEditModal();
                    }),
                    _buildOptionItem(Iconsax.people, 'Assign to Team', 'Assign checklist to a team', isDark, color: AppColors.info, onTap: () {
                      Navigator.pop(context);
                      _showAssignTeamModal();
                    }),
                    _buildOptionItem(Iconsax.user_add, 'Assign to Individual', 'Assign checklist to a member', isDark, color: AppColors.primary, onTap: () {
                      Navigator.pop(context);
                      _showAssignIndividualModal();
                    }),
                    _buildOptionItem(Iconsax.share, 'Share Summary', 'Share checklist progress with others', isDark, color: AppColors.warning, onTap: () {
                      Navigator.pop(context);
                      _showShareModal();
                    }),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(
                        height: 1,
                        color: isDark ? AppColors.darkBorder : AppColors.gray200,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildOptionItem(Iconsax.trash, 'Delete Checklist', 'Permanently remove this checklist', isDark, isDestructive: true, onTap: () {
                      Navigator.pop(context);
                      _showDeleteChecklistConfirmation();
                    }),
                  ],
                ),
              ),
            ),
            // Cancel button
            Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.of(context).padding.bottom),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    side: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.gray300,
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
        ),
      ),
    );
  }

  Widget _buildOptionItem(IconData icon, String title, String subtitle, bool isDark, {bool isDestructive = false, Color? color, VoidCallback? onTap}) {
    final itemColor = isDestructive ? AppColors.error : (color ?? AppColors.primary);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () {
            Navigator.pop(context);
            _showToast('$title coming soon!');
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: itemColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: itemColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDestructive ? AppColors.error : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Iconsax.arrow_right_3,
                  size: 18,
                  color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAssignTeamModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checklistId = widget.checklist?.id;

    if (checklistId == null) {
      _showToast('Checklist ID not found');
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        bool isLoadingTeams = true;
        bool isAssigning = false;
        List<Team> teams = [];
        String? selectedTeamId;
        final searchController = TextEditingController();
        bool teamsLoaded = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            final query = searchController.text.trim().toLowerCase();

            if (!teamsLoaded && isLoadingTeams) {
              teamsLoaded = true;
              _teamRepository.getTeams().then((loadedTeams) {
                setModalState(() {
                  teams = loadedTeams;
                  isLoadingTeams = false;
                });
              }).catchError((e) {
                setModalState(() => isLoadingTeams = false);
              });
            }

            final filteredTeams = query.isEmpty
                ? teams
                : teams.where((t) => t.name.toLowerCase().contains(query)).toList();

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.7 - MediaQuery.of(context).viewInsets.bottom,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard.withAlpha(200) : Colors.white.withAlpha(220),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      border: Border.all(color: isDark ? Colors.white.withAlpha(20) : Colors.white.withAlpha(80), width: 1.5),
                      boxShadow: [BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 30, offset: const Offset(0, -8))],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),
                        Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppColors.darkBorder : AppColors.gray300, borderRadius: BorderRadius.circular(2))),
                        const SizedBox(height: 20),
                        // Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Container(
                                width: 48, height: 48,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.info, AppColors.info.withAlpha(200)]),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [BoxShadow(color: AppColors.info.withAlpha(40), blurRadius: 8, offset: const Offset(0, 3))],
                                ),
                                child: const Icon(Iconsax.people, color: Colors.white, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Assign to Team', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                                    const SizedBox(height: 2),
                                    Text('Select a team to assign', style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Search
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: TextField(
                            controller: searchController,
                            onChanged: (_) => setModalState(() {}),
                            style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                            decoration: InputDecoration(
                              hintText: 'Search teams...',
                              hintStyle: TextStyle(color: isDark ? AppColors.darkTextMuted : AppColors.gray400, fontSize: 14),
                              filled: true,
                              fillColor: isDark ? AppColors.darkSurface : AppColors.gray100,
                              prefixIcon: Icon(Iconsax.search_normal, size: 20, color: isDark ? AppColors.darkTextMuted : AppColors.gray400),
                              suffixIcon: searchController.text.isNotEmpty
                                  ? GestureDetector(onTap: () { searchController.clear(); setModalState(() {}); }, child: Icon(Iconsax.close_circle, size: 20, color: isDark ? AppColors.darkTextMuted : AppColors.gray400))
                                  : null,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.info, width: 2)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Team list
                        Flexible(
                          child: _buildTeamList(filteredTeams, isLoadingTeams, selectedTeamId, (id) => setModalState(() => selectedTeamId = id), isDark),
                        ),
                        // Assign button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.of(context).padding.bottom),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: selectedTeamId == null || isAssigning
                                  ? null
                                  : () async {
                                      setModalState(() => isAssigning = true);
                                      try {
                                        await _checklistRepository.assignToTeam(checklistId: checklistId, teamId: selectedTeamId!);
                                        if (mounted) {
                                          Navigator.pop(ctx);
                                          _showToast('Assigned to team!');
                                        }
                                      } catch (e) {
                                        setModalState(() => isAssigning = false);
                                        _showToast('Failed to assign');
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.info,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: isAssigning
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Iconsax.people, size: 18), SizedBox(width: 8), Text('Assign to Team', style: TextStyle(fontWeight: FontWeight.w600))]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAssignIndividualModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checklistId = widget.checklist?.id;
    final authProvider = context.read<AuthProvider>();
    final membership = authProvider.membership;
    final orgId = membership?['organization']?['_id'] ?? membership?['organization']?['id'];

    if (checklistId == null) {
      _showToast('Checklist ID not found');
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        bool isLoadingMembers = true;
        bool isAssigning = false;
        List<Map<String, dynamic>> members = [];
        String? selectedUserId;
        final searchController = TextEditingController();
        bool membersLoaded = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            final query = searchController.text.trim().toLowerCase();

            if (!membersLoaded && isLoadingMembers && orgId != null) {
              membersLoaded = true;
              _teamRepository.getOrganizationMembers(orgId).then((loadedMembers) {
                setModalState(() {
                  members = loadedMembers;
                  isLoadingMembers = false;
                });
              }).catchError((e) {
                setModalState(() => isLoadingMembers = false);
              });
            }

            final filteredMembers = query.isEmpty
                ? members
                : members.where((m) {
                    final user = m['user'] as Map<String, dynamic>? ?? m;
                    final name = (user['name'] ?? '').toString().toLowerCase();
                    final email = (user['email'] ?? '').toString().toLowerCase();
                    return name.contains(query) || email.contains(query);
                  }).toList();

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.7 - MediaQuery.of(context).viewInsets.bottom,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard.withAlpha(200) : Colors.white.withAlpha(220),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      border: Border.all(color: isDark ? Colors.white.withAlpha(20) : Colors.white.withAlpha(80), width: 1.5),
                      boxShadow: [BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 30, offset: const Offset(0, -8))],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),
                        Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppColors.darkBorder : AppColors.gray300, borderRadius: BorderRadius.circular(2))),
                        const SizedBox(height: 20),
                        // Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Container(
                                width: 48, height: 48,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.emerald400, AppColors.emerald600]),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(40), blurRadius: 8, offset: const Offset(0, 3))],
                                ),
                                child: const Icon(Iconsax.user_add, color: Colors.white, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Assign to Individual', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                                    const SizedBox(height: 2),
                                    Text('Select a member to assign', style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Search
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: TextField(
                            controller: searchController,
                            onChanged: (_) => setModalState(() {}),
                            style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                            decoration: InputDecoration(
                              hintText: 'Search members...',
                              hintStyle: TextStyle(color: isDark ? AppColors.darkTextMuted : AppColors.gray400, fontSize: 14),
                              filled: true,
                              fillColor: isDark ? AppColors.darkSurface : AppColors.gray100,
                              prefixIcon: Icon(Iconsax.search_normal, size: 20, color: isDark ? AppColors.darkTextMuted : AppColors.gray400),
                              suffixIcon: searchController.text.isNotEmpty
                                  ? GestureDetector(onTap: () { searchController.clear(); setModalState(() {}); }, child: Icon(Iconsax.close_circle, size: 20, color: isDark ? AppColors.darkTextMuted : AppColors.gray400))
                                  : null,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Member list
                        Flexible(
                          child: _buildMemberList(filteredMembers, isLoadingMembers, selectedUserId, (id) => setModalState(() => selectedUserId = id), isDark),
                        ),
                        // Assign button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.of(context).padding.bottom),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: selectedUserId == null || isAssigning
                                  ? null
                                  : () async {
                                      setModalState(() => isAssigning = true);
                                      try {
                                        await _checklistRepository.assignToUser(checklistId: checklistId, userId: selectedUserId!);
                                        if (mounted) {
                                          Navigator.pop(ctx);
                                          _showToast('Assigned to member!');
                                        }
                                      } catch (e) {
                                        setModalState(() => isAssigning = false);
                                        _showToast('Failed to assign');
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: isAssigning
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Iconsax.user_tick, size: 18), SizedBox(width: 8), Text('Assign to Member', style: TextStyle(fontWeight: FontWeight.w600))]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTeamList(List<Team> teams, bool isLoading, String? selectedTeamId, Function(String?) onSelect, bool isDark) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (teams.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.people, size: 48, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
            const SizedBox(height: 12),
            Text('No teams available', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
          ],
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: teams.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final team = teams[index];
        final isSelected = selectedTeamId == team.id;
        final teamColor = Color(int.parse(team.color.replaceFirst('#', '0xFF')));
        return GestureDetector(
          onTap: () => onSelect(isSelected ? null : team.id),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary.withAlpha(15) : (isDark ? AppColors.darkSurface : AppColors.gray100),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isSelected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder), width: isSelected ? 2 : 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: teamColor.withAlpha(40), borderRadius: BorderRadius.circular(12)),
                  child: Icon(Iconsax.people, color: teamColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(team.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary))),
                if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMemberList(List<Map<String, dynamic>> members, bool isLoading, String? selectedUserId, Function(String?) onSelect, bool isDark) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (members.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.user, size: 48, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
            const SizedBox(height: 12),
            Text('No members found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
          ],
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: members.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final member = members[index];
        final user = member['user'] as Map<String, dynamic>? ?? member;
        final userId = user['_id'] ?? user['id'] ?? '';
        final userName = user['name'] ?? 'Unknown';
        final userEmail = user['email'] ?? '';
        final isSelected = selectedUserId == userId;
        final avatarColor = Color((userName.hashCode & 0xFFFFFF) | 0xFF000000).withAlpha(200);
        return GestureDetector(
          onTap: () => onSelect(isSelected ? null : userId),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary.withAlpha(15) : (isDark ? AppColors.darkSurface : AppColors.gray100),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isSelected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder), width: isSelected ? 2 : 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: avatarColor.withAlpha(40), borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text(userName.isNotEmpty ? userName[0].toUpperCase() : '?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: avatarColor))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                      if (userEmail.isNotEmpty) Text(userEmail, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
                    ],
                  ),
                ),
                if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Column(
        children: [
          // Fixed Header
          _buildFixedHeader(isDark),
          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildChecklistInfo(isDark),
                  const SizedBox(height: 24),
                  _buildTasksSection(isDark),
                  if (_canAddTask) ...[
                    const SizedBox(height: 16),
                    _buildAddTaskButton(isDark),
                  ],
                  const SizedBox(height: 20),
                  if ((widget.checklist?.team != null) ||
                      (widget.checklist?.assignees != null && widget.checklist!.assignees!.isNotEmpty))
                    _buildSharedWithSection(isDark),
                  if (widget.checklist?.shareId != null && widget.checklist!.shareId!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildActivitySection(isDark),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTaskButton(bool isDark) {
    return GestureDetector(
      onTap: _addTask,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.add_circle, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text(
              'Add New Task',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFixedHeader(bool isDark) {
    final isComplete = _progress >= 1.0;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF047857).withAlpha(230), // emerald-700
                const Color(0xFF059669).withAlpha(220), // emerald-600
                const Color(0xFF10B981).withAlpha(210), // emerald-500
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withAlpha(30),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(50),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Decorative circles with glass effect
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(15),
                  ),
                ),
              ),
              Positioned(
                top: 60,
                right: 40,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(12),
                  ),
                ),
              ),
              Positioned(
                bottom: -20,
                left: -20,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(12),
                  ),
                ),
              ),
              // Main content
              SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row with back button and actions
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white.withAlpha(30)),
                          ),
                          child: const Icon(Iconsax.arrow_left, color: Colors.white, size: 18),
                        ),
                      ),
                      const Spacer(),
                      if (!_isViewer) ...[
                        GestureDetector(
                          onTap: _showShareModal,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withAlpha(30)),
                            ),
                            child: const Icon(Iconsax.share, color: Colors.white, size: 16),
                          ),
                        ),
                      ],
                      if (_showMenu) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _showOptionsModal,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withAlpha(30)),
                            ),
                            child: const Icon(Iconsax.more, color: Colors.white, size: 16),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Title section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isComplete ? Colors.white : Colors.white.withAlpha(25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isComplete ? AppColors.primary : Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isComplete ? 'Completed' : 'In Progress',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isComplete ? AppColors.primary : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Title
                      Text(
                        _title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (_description != null && _description!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          _description!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withAlpha(180),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Progress card with glassmorphism
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withAlpha(60),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(10),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Circular progress with glow
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withAlpha(50),
                                border: Border.all(color: Colors.white.withAlpha(80), width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withAlpha(30),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: CircularProgressIndicator(
                                      value: _progress,
                                      strokeWidth: 4,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor: Colors.white.withAlpha(40),
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                  Text(
                                    '$_progressPercent%',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Stats - properly aligned with circular progress
                            Expanded(
                              child: Row(
                                children: [
                                  _buildGlassStatItem('$_completedCount', 'Done', Iconsax.tick_circle),
                                  _buildGlassStatItem('${_totalCount - _completedCount}', 'Left', Iconsax.clock),
                                  _buildGlassStatItem('$_totalCount', 'Total', Iconsax.task_square),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassStatItem(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withAlpha(50)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white.withAlpha(200),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    // Convert to local timezone
    final localDate = date.toLocal();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour = localDate.hour > 12 ? localDate.hour - 12 : (localDate.hour == 0 ? 12 : localDate.hour);
    final period = localDate.hour >= 12 ? 'PM' : 'AM';
    final minute = localDate.minute.toString().padLeft(2, '0');
    return '${months[localDate.month - 1]} ${localDate.day}, ${localDate.year} · $hour:$minute $period';
  }

  Widget _buildChecklistInfo(bool isDark) {
    final checklist = widget.checklist;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildInfoChip(
            Iconsax.user,
            'Created by',
            checklist?.ownerName ?? 'You',
            AppColors.primary,
            isDark,
          ),
          const SizedBox(width: 12),
          _buildInfoChip(
            Iconsax.calendar_add,
            'Created',
            _formatDate(checklist?.createdAt),
            AppColors.info,
            isDark,
          ),
          if (checklist?.updatedAt != null) ...[
            const SizedBox(width: 12),
            _buildInfoChip(
              Iconsax.calendar_edit,
              'Updated',
              _formatDate(checklist?.updatedAt),
              AppColors.warning,
              isDark,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withAlpha(40),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSharedWithSection(bool isDark) {
    final team = widget.checklist?.team;
    final assignees = widget.checklist?.assignees ?? [];
    final hasTeam = team != null && team['name'] != null;
    final hasAssignees = assignees.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.darkCard, AppColors.darkSurface]
              : [Colors.white, AppColors.gray100.withAlpha(50)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.gray200,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withAlpha(30) : AppColors.gray300.withAlpha(40),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gradient Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withAlpha(15),
                  AppColors.primaryLight.withAlpha(10),
                ],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryLight, AppColors.primary],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(40),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Iconsax.people,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shared With',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasTeam && hasAssignees
                            ? 'Team & ${assignees.length} member${assignees.length > 1 ? 's' : ''}'
                            : hasTeam
                                ? 'Team collaboration'
                                : '${assignees.length} member${assignees.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Iconsax.tick_circle,
                        color: AppColors.primary,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Active',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Team Card
                if (hasTeam) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.info.withAlpha(15)
                          : AppColors.info.withAlpha(10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.info.withAlpha(30),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.info, AppColors.info.withAlpha(200)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Iconsax.building,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TEAM',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                  color: AppColors.info,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                team['name'] ?? 'Unknown Team',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasAssignees) const SizedBox(height: 14),
                ],
                // Assignees
                if (hasAssignees) ...[
                  Row(
                    children: [
                      Text(
                        'MEMBERS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${assignees.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: assignees.asMap().entries.map((entry) {
                      final index = entry.key;
                      final assignee = entry.value;
                      final user = assignee['user'];
                      final name = user is Map ? user['name'] ?? 'User' : 'User';
                      final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

                      // Different colors for avatars
                      final colors = [
                        AppColors.primary,
                        AppColors.info,
                        AppColors.warning,
                        AppColors.terracotta,
                        AppColors.olive,
                      ];
                      final avatarColor = colors[index % colors.length];

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.gray200,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(8),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [avatarColor, avatarColor.withAlpha(200)],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: avatarColor.withAlpha(40),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySection(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.darkCard, AppColors.darkSurface]
              : [Colors.white, AppColors.gray100.withAlpha(50)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.gray200,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withAlpha(30) : AppColors.gray300.withAlpha(40),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.warning.withAlpha(15),
                  AppColors.warning.withAlpha(8),
                ],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.warning, AppColors.terracotta],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warning.withAlpha(40),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Iconsax.activity,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activity',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isLoadingActivities
                            ? 'Loading...'
                            : '${_activities.length} action${_activities.length != 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_isLoadingActivities)
                  GestureDetector(
                    onTap: () {
                      final shareId = widget.checklist?.shareId;
                      if (shareId != null) _fetchActivity(shareId);
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.gray100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Iconsax.refresh,
                        size: 18,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Content
          if (_isLoadingActivities)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.warning,
                  ),
                ),
              ),
            )
          else if (_activities.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Iconsax.clock,
                      size: 32,
                      color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No activity yet',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: _activities.asMap().entries.map((entry) {
                  final index = entry.key;
                  final activity = entry.value;
                  final isLast = index == _activities.length - 1;

                  final action = activity['action'] ?? activity['type'] ?? 'action';
                  final userName = activity['userName'] ?? activity['user']?['name'] ?? 'Someone';
                  final taskText = activity['taskText'] ?? activity['details'] ?? '';
                  final timestamp = activity['timestamp'] ?? activity['createdAt'] ?? '';

                  // Format time
                  String timeLabel = '';
                  if (timestamp.isNotEmpty) {
                    try {
                      final dt = DateTime.parse(timestamp);
                      final diff = DateTime.now().difference(dt);
                      if (diff.inMinutes < 1) {
                        timeLabel = 'Just now';
                      } else if (diff.inMinutes < 60) {
                        timeLabel = '${diff.inMinutes}m ago';
                      } else if (diff.inHours < 24) {
                        timeLabel = '${diff.inHours}h ago';
                      } else if (diff.inDays < 7) {
                        timeLabel = '${diff.inDays}d ago';
                      } else {
                        timeLabel = '${dt.day}/${dt.month}/${dt.year}';
                      }
                    } catch (_) {
                      timeLabel = timestamp;
                    }
                  }

                  // Icon and color based on action
                  IconData actionIcon;
                  Color actionColor;
                  String actionLabel;

                  switch (action.toString().toLowerCase()) {
                    case 'toggle_task':
                    case 'complete_task':
                    case 'completed':
                      actionIcon = Iconsax.tick_circle;
                      actionColor = AppColors.success;
                      actionLabel = 'completed a task';
                      break;
                    case 'uncomplete_task':
                    case 'uncompleted':
                      actionIcon = Iconsax.close_circle;
                      actionColor = AppColors.warning;
                      actionLabel = 'uncompleted a task';
                      break;
                    case 'add_task':
                    case 'added':
                      actionIcon = Iconsax.add_circle;
                      actionColor = AppColors.info;
                      actionLabel = 'added a task';
                      break;
                    case 'delete_task':
                    case 'deleted':
                      actionIcon = Iconsax.trash;
                      actionColor = AppColors.error;
                      actionLabel = 'deleted a task';
                      break;
                    case 'viewed':
                    case 'view':
                      actionIcon = Iconsax.eye;
                      actionColor = AppColors.primary;
                      actionLabel = 'viewed the checklist';
                      break;
                    default:
                      actionIcon = Iconsax.activity;
                      actionColor = AppColors.primary;
                      actionLabel = action.toString();
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timeline
                      Column(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: actionColor.withAlpha(20),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: actionColor.withAlpha(50),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              actionIcon,
                              color: actionColor,
                              size: 16,
                            ),
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 32,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkBorder : AppColors.gray200,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      // Content
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: userName,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' $actionLabel',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (taskText.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkSurface : AppColors.gray100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    taskText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              if (timeLabel.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  timeLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTasksSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                isDark ? AppColors.darkCard : Colors.white,
                isDark ? AppColors.darkSurface : AppColors.gray100.withAlpha(50),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.gray200,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withAlpha(20) : Colors.black.withAlpha(5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.emerald400, AppColors.emerald600],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(40),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Iconsax.task_square, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tasks',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _completedCount == _totalCount
                          ? 'All done! Great work! 🎉'
                          : '${_totalCount - _completedCount} of $_totalCount remaining',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              // Progress badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _completedCount == _totalCount
                      ? AppColors.primary.withAlpha(20)
                      : (isDark ? AppColors.darkSurface : AppColors.gray100),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _completedCount == _totalCount
                        ? AppColors.primary.withAlpha(40)
                        : (isDark ? AppColors.darkBorder : AppColors.gray200),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _completedCount == _totalCount ? Iconsax.medal_star : Iconsax.chart,
                      size: 16,
                      color: _completedCount == _totalCount
                          ? AppColors.primary
                          : (isDark ? AppColors.darkTextSecondary : AppColors.gray500),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$_completedCount/$_totalCount',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _completedCount == _totalCount
                            ? AppColors.primary
                            : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildTaskList(isDark),
      ],
    );
  }

  Widget _buildTaskList(bool isDark) {
    return Column(
      children: List.generate(_tasks.length, (index) {
        final task = _tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildTaskItem(task, index, isDark),
        );
      }),
    );
  }

  Widget _buildTaskItem(TaskEntity task, int index, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: task.isCompleted
            ? LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.primary.withAlpha(isDark ? 30 : 15),
                  isDark ? AppColors.darkCard : Colors.white,
                ],
              )
            : null,
        color: task.isCompleted ? null : (isDark ? AppColors.darkCard : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: task.isCompleted
              ? AppColors.primary.withAlpha(60)
              : (isDark ? AppColors.darkBorder : AppColors.gray200),
          width: task.isCompleted ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: task.isCompleted
                ? AppColors.primary.withAlpha(15)
                : (isDark ? Colors.black.withAlpha(25) : Colors.black.withAlpha(8)),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isViewer ? () => _showToast("You don't have permission to update tasks") : () => _toggleTask(index),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Checkbox
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: task.isCompleted ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: task.isCompleted
                          ? AppColors.primary
                          : (isDark ? AppColors.gray500 : AppColors.gray300),
                      width: 2,
                    ),
                    boxShadow: task.isCompleted
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withAlpha(40),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: task.isCompleted
                      ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                // Task content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: task.isCompleted ? FontWeight.w400 : FontWeight.w600,
                          color: task.isCompleted
                              ? (isDark ? AppColors.darkTextMuted : AppColors.gray400)
                              : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                          decorationColor: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            task.isCompleted ? Iconsax.tick_circle : Iconsax.clock,
                            size: 12,
                            color: task.isCompleted
                                ? AppColors.primary
                                : (isDark ? AppColors.darkTextMuted : AppColors.gray400),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            task.isCompleted ? 'Completed' : 'Pending',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: task.isCompleted
                                  ? AppColors.primary
                                  : (isDark ? AppColors.darkTextMuted : AppColors.gray400),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Action buttons
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Toggle button
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: task.isCompleted
                            ? AppColors.primary.withAlpha(20)
                            : (isDark ? AppColors.darkSurface : AppColors.gray100),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        task.isCompleted ? Iconsax.refresh : Iconsax.tick_square,
                        size: 16,
                        color: task.isCompleted
                            ? AppColors.primary
                            : (isDark ? AppColors.darkTextSecondary : AppColors.gray500),
                      ),
                    ),
                    if (_canDeleteTask) ...[
                    const SizedBox(width: 6),
                    // Delete button
                    GestureDetector(
                      onTap: () => _deleteTask(index),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.error.withAlpha(isDark ? 30 : 15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Iconsax.trash,
                          size: 16,
                          color: AppColors.error.withAlpha(180),
                        ),
                      ),
                    ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
