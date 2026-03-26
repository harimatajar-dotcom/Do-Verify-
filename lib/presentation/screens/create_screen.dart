import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../data/repositories/checklist_repository.dart';
import '../../data/repositories/team_repository.dart';
import '../providers/auth_provider.dart';

class CreateScreen extends StatefulWidget {
  final bool showBottomNav;
  final Map<String, dynamic>? templateData;

  const CreateScreen({super.key, this.showBottomNav = true, this.templateData});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen>
    with TickerProviderStateMixin {
  // 'form' = checklist details, 'ai' = AI generate prompt
  String _currentView = 'form';
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _aiPromptController = TextEditingController();
  List<TextEditingController> _taskControllers = [];
  bool _isLoading = false;
  final _checklistRepository = ChecklistRepository();
  final _teamRepository = TeamRepository();

  // Visibility: 'private' or 'team'
  String _visibility = 'private';
  List<Team> _teams = [];
  Team? _selectedTeam;
  bool _isLoadingTeams = false;

  late AnimationController _orbController;
  late AnimationController _gradientController;

  @override
  void initState() {
    super.initState();

    _orbController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);

    _gradientController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat(reverse: true);

    final template = widget.templateData;
    if (template != null) {
      final method = template['method'] as String?;
      if (method == 'ai') {
        _taskControllers = [
          TextEditingController(),
          TextEditingController(),
          TextEditingController(),
        ];
        _currentView = 'ai';
      } else if (method == 'blank') {
        _taskControllers = [
          TextEditingController(),
          TextEditingController(),
          TextEditingController(),
        ];
        _currentView = 'form';
      } else {
        // Template data with name/desc/tasks
        _nameController.text = template['name'] as String? ?? '';
        _descController.text = template['desc'] as String? ?? '';
        final tasks = template['tasks'] as List<String>? ?? [];
        _taskControllers = tasks.isNotEmpty
            ? tasks.map((t) => TextEditingController(text: t)).toList()
            : [
                TextEditingController(),
                TextEditingController(),
                TextEditingController(),
              ];
        _currentView = 'form';
      }
    } else {
      // Default: blank form
      _taskControllers = [
        TextEditingController(),
        TextEditingController(),
        TextEditingController(),
      ];
      _currentView = 'form';
    }
  }

  @override
  void dispose() {
    _orbController.dispose();
    _gradientController.dispose();
    _nameController.dispose();
    _descController.dispose();
    _aiPromptController.dispose();
    for (var c in _taskControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _generateFromAI() async {
    if (_aiPromptController.text.trim().isEmpty) {
      _showToast('Please describe what you want to accomplish');
      return;
    }

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 2));

    final tasks = [
      'Research and gather requirements',
      'Create initial plan and timeline',
      'Prepare necessary materials',
      'Set up workspace or environment',
      'Execute main activities',
      'Review and quality check',
      'Finalize and document results',
    ];

    _nameController.text = _aiPromptController.text.substring(
        0,
        _aiPromptController.text.length > 50
            ? 50
            : _aiPromptController.text.length);
    _descController.text =
        'AI-generated checklist for: ${_aiPromptController.text}';

    for (var c in _taskControllers) {
      c.dispose();
    }
    _taskControllers =
        tasks.map((t) => TextEditingController(text: t)).toList();

    setState(() {
      _isLoading = false;
      _currentView = 'form';
    });

    _showToast('Checklist generated! Customize it as needed.',
        isSuccess: true);
  }

  void _addTaskInput() {
    setState(() {
      _taskControllers.add(TextEditingController());
    });
  }

  void _removeTaskInput(int index) {
    if (_taskControllers.length <= 1) {
      _showToast('At least one task is required');
      return;
    }
    setState(() {
      _taskControllers[index].dispose();
      _taskControllers.removeAt(index);
    });
  }

  Future<void> _createChecklist() async {
    if (_nameController.text.trim().isEmpty) {
      _showToast('Please enter a checklist name');
      return;
    }

    final tasks = _taskControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    if (tasks.isEmpty) {
      _showToast('Please add at least one task');
      return;
    }

    // Validate team selection if visibility is 'team'
    if (_visibility == 'team' && _selectedTeam == null) {
      _showToast('Please select a team');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _checklistRepository.createChecklist(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        tasks: tasks,
        visibility: _visibility,
        team: _visibility == 'team' ? _selectedTeam?.id : null,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);
      _showToast('Checklist created successfully!', isSuccess: true);

      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/main');
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showToast(e
          .toString()
          .replaceAll('Exception: ', '')
          .replaceAll('ApiException: ', ''));
    }
  }

  void _showToast(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Iconsax.tick_circle : Iconsax.info_circle,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Color get _activeColor => AppColors.primary;

  /// Fetch teams from API
  Future<void> _fetchTeams() async {
    if (_teams.isNotEmpty) return;

    setState(() => _isLoadingTeams = true);
    try {
      _teams = await _teamRepository.getTeams();
    } catch (e) {
      // Silently fail - teams will just be empty
    }
    if (mounted) {
      setState(() => _isLoadingTeams = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildGradientHeader(isDark),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _currentView == 'ai'
                        ? _buildAIView(isDark)
                        : _buildFormView(isDark),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),
          if (_isLoading) _buildLoadingOverlay(isDark),
        ],
      ),
    );
  }

  Widget _buildGradientHeader(bool isDark) {
    final r = context.responsive;

    return AnimatedBuilder(
      animation: Listenable.merge([_gradientController, _orbController]),
      builder: (context, child) {
        final gv = _gradientController.value;
        final ov = _orbController.value;

        final beginX = -1.0 + (gv * 0.6);
        final beginY = -1.0 + (math.sin(gv * math.pi) * 0.4);
        final endX = 1.0 - (gv * 0.4);
        final endY = 1.0 - (math.cos(gv * math.pi) * 0.3);

        final isAI = _currentView == 'ai';
        final title = isAI ? 'AI Generate' : 'New Checklist';
        final subtitle = isAI
            ? 'Let AI build your checklist'
            : 'Create something amazing';
        final headerIcon = isAI ? Iconsax.magic_star : Iconsax.edit_2;

        return Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(beginX, beginY),
              end: Alignment(endX, endY),
              colors: isDark
                  ? [
                      const Color(0xFF0F172A),
                      AppColors.primaryDark
                          .withAlpha(70 + (gv * 30).toInt()),
                      AppColors.primary
                          .withAlpha(35 + (gv * 20).toInt()),
                      const Color(0xFF0F172A),
                    ]
                  : [
                      Colors.white,
                      AppColors.primaryLight
                          .withAlpha(45 + (gv * 25).toInt()),
                      AppColors.primary
                          .withAlpha(30 + (gv * 20).toInt()),
                      Colors.white,
                    ],
            ),
          ),
          child: Stack(
            children: [
              // Animated orbs
              RepaintBoundary(
                child: SizedBox(
                  width: double.infinity,
                  height: 140,
                  child: Stack(
                    children: [
                      Positioned(
                        top: -30 + (ov * 15),
                        right: -20 + (math.sin(ov * math.pi) * 12),
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark
                                  ? [
                                      AppColors.primary
                                          .withAlpha(40 + (ov * 15).toInt()),
                                      AppColors.primary.withAlpha(10),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.primary
                                          .withAlpha(45 + (ov * 15).toInt()),
                                      AppColors.primaryLight.withAlpha(18),
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -10 + (math.cos(ov * math.pi) * 10),
                        left: -30 + (ov * 15),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark
                                  ? [
                                      AppColors.primaryDark
                                          .withAlpha(35 + (ov * 10).toInt()),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.primaryDark
                                          .withAlpha(30 + (ov * 10).toInt()),
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Header content
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    r.w(16),
                    r.h(8),
                    r.w(16),
                    r.h(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back button row
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withAlpha(12)
                                    : Colors.white.withAlpha(180),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withAlpha(8)
                                      : AppColors.primary.withAlpha(15),
                                ),
                              ),
                              child: Icon(
                                Iconsax.arrow_left,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                                size: 20,
                              ),
                            ),
                          ),
                          const Spacer(),
                          // View indicator
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primary.withAlpha(20)
                                  : AppColors.primary.withAlpha(15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.primary.withAlpha(30),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  headerIcon,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isAI ? 'Step 1 of 2' : 'Step 2 of 2',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: r.h(16)),
                      // Title
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: r.sp(26),
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: r.sp(14),
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingOverlay(bool isDark) {
    return Container(
      color: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          color: isDark
              ? Colors.black.withAlpha(120)
              : Colors.black.withAlpha(60),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(32),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primary.withAlpha(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryDark.withAlpha(20),
                    blurRadius: 40,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withAlpha(25),
                          AppColors.primaryDark.withAlpha(15),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Generating checklist...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'AI is crafting your tasks',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── AI Generate View ──────────────────────────────────────────────────

  Widget _buildAIView(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        // AI prompt card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? AppColors.info.withAlpha(20)
                  : AppColors.info.withAlpha(12),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withAlpha(40)
                    : AppColors.info.withAlpha(8),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.info.withAlpha(isDark ? 50 : 35),
                          AppColors.info.withAlpha(isDark ? 25 : 15),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Iconsax.magic_star,
                        color: AppColors.info, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'What do you want to accomplish?',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withAlpha(6)
                      : AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withAlpha(8)
                        : AppColors.gray200,
                  ),
                ),
                child: TextField(
                  controller: _aiPromptController,
                  maxLines: 4,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'e.g., Plan a birthday party for 20 people, or Prepare for a job interview...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Suggestion chips
        Text(
          'Try these suggestions',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildSuggestionChip('Plan a camping trip', Iconsax.tree, isDark),
            _buildSuggestionChip(
                'Job interview prep', Iconsax.briefcase, isDark),
            _buildSuggestionChip('Product launch', Iconsax.flash_1, isDark),
            _buildSuggestionChip('Team building', Iconsax.people, isDark),
          ],
        ),
        const SizedBox(height: 28),
        // Generate button
        _buildGradientButton(
          label: 'Generate Checklist',
          icon: Iconsax.magic_star,
          onTap: _generateFromAI,
          color: AppColors.info,
        ),
        const SizedBox(height: 12),
        _buildSecondaryButton(
          label: 'Cancel',
          icon: Iconsax.close_circle,
          isDark: isDark,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildSuggestionChip(String text, IconData icon, bool isDark) {
    return GestureDetector(
      onTap: () => _aiPromptController.text = text,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withAlpha(8)
              : AppColors.info.withAlpha(8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(10)
                : AppColors.info.withAlpha(15),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.info.withAlpha(180)),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Checklist Details Form View ───────────────────────────────────────

  Widget _buildFormView(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        // Name field
        _buildFormField(
          label: 'Checklist Name',
          controller: _nameController,
          hint: 'Enter checklist name...',
          icon: Iconsax.text,
          isDark: isDark,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        // Description field
        _buildFormField(
          label: 'Description',
          controller: _descController,
          hint: 'Add a description (optional)...',
          icon: Iconsax.document_text,
          isDark: isDark,
          maxLines: 2,
        ),
        const SizedBox(height: 20),
        // Visibility selector
        _buildVisibilitySelector(isDark),
        const SizedBox(height: 24),
        // Tasks section
        _buildTasksSection(isDark),
        const SizedBox(height: 28),
        // Create button
        _buildGradientButton(
          label: 'Create Checklist',
          icon: Iconsax.tick_circle,
          onTap: _createChecklist,
          color: _activeColor,
        ),
        const SizedBox(height: 12),
        _buildSecondaryButton(
          label: 'Cancel',
          icon: Iconsax.close_circle,
          isDark: isDark,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? Colors.white.withAlpha(8)
                  : AppColors.gray200,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withAlpha(20)
                    : Colors.black.withAlpha(4),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
              ),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisibilitySelector(bool isDark) {
    // Check if user is a member (members can only create private checklists)
    final authProvider = context.read<AuthProvider>();
    final isMember = authProvider.isMemberRole;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Iconsax.eye, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'Visibility',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Only me option
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _visibility = 'private';
                    _selectedTeam = null;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: _visibility == 'private'
                        ? AppColors.primary.withAlpha(15)
                        : (isDark ? const Color(0xFF1E293B) : Colors.white),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _visibility == 'private'
                          ? AppColors.primary
                          : (isDark ? Colors.white.withAlpha(8) : AppColors.gray200),
                      width: _visibility == 'private' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.lock,
                        size: 18,
                        color: _visibility == 'private'
                            ? AppColors.primary
                            : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Only me',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _visibility == 'private'
                              ? AppColors.primary
                              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Team option - only show for non-member roles
            if (!isMember) ...[
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _visibility = 'team');
                    _fetchTeams();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _visibility == 'team'
                          ? AppColors.primary.withAlpha(15)
                          : (isDark ? const Color(0xFF1E293B) : Colors.white),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _visibility == 'team'
                            ? AppColors.primary
                            : (isDark ? Colors.white.withAlpha(8) : AppColors.gray200),
                        width: _visibility == 'team' ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Iconsax.people,
                          size: 18,
                          color: _visibility == 'team'
                              ? AppColors.primary
                              : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Team',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _visibility == 'team'
                                ? AppColors.primary
                                : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        // Team selector dropdown (shown only when team visibility is selected and not a member)
        if (_visibility == 'team' && !isMember) ...[
          const SizedBox(height: 16),
          _buildTeamDropdown(isDark),
        ],
      ],
    );
  }

  Widget _buildTeamDropdown(bool isDark) {
    if (_isLoadingTeams) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (_teams.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? Colors.white.withAlpha(8) : AppColors.gray200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Iconsax.info_circle,
              size: 18,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No teams available. Create a team first.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Iconsax.people, size: 14, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              'Select Team',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.white.withAlpha(8) : AppColors.gray200,
            ),
          ),
          child: Column(
            children: _teams.asMap().entries.map((entry) {
              final index = entry.key;
              final team = entry.value;
              final isSelected = _selectedTeam?.id == team.id;

              return GestureDetector(
                onTap: () => setState(() => _selectedTeam = team),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary.withAlpha(10) : Colors.transparent,
                    border: index < _teams.length - 1
                        ? Border(
                            bottom: BorderSide(
                              color: isDark ? Colors.white.withAlpha(5) : AppColors.gray100,
                            ),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _parseColor(team.color).withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Iconsax.people,
                          size: 16,
                          color: _parseColor(team.color),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          team.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Iconsax.tick_circle,
                          size: 20,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
    } catch (e) {
      return AppColors.primary;
    }
  }

  Widget _buildTasksSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Iconsax.task_square,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Tasks',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(isDark ? 25 : 15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_taskControllers.length}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: _addTaskInput,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(isDark ? 20 : 12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withAlpha(30),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.add, size: 16, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      'Add Task',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(_taskControllers.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withAlpha(8)
                      : AppColors.gray200,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withAlpha(20)
                        : Colors.black.withAlpha(4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Task number indicator
                  Container(
                    width: 40,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _activeColor.withAlpha(isDark ? 15 : 8),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(14),
                        bottomLeft: Radius.circular(14),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _activeColor,
                        ),
                      ),
                    ),
                  ),
                  // Input
                  Expanded(
                    child: TextField(
                      controller: _taskControllers[index],
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Task ${index + 1}',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                      ),
                    ),
                  ),
                  // Remove button
                  GestureDetector(
                    onTap: () => _removeTaskInput(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(
                        Iconsax.trash,
                        size: 18,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── Shared Widgets ────────────────────────────────────────────────────

  Widget _buildGradientButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withAlpha(200)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(60),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryButton({
    required String label,
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withAlpha(6)
              : Colors.black.withAlpha(4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(12)
                : Colors.black.withAlpha(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
