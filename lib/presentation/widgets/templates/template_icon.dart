import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/template_entity.dart';

/// Helper to get template-specific icons based on template name
class TemplateIcon extends StatelessWidget {
  final TemplateEntity template;
  final double size;
  final Color? color;

  const TemplateIcon({
    super.key,
    required this.template,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      getIcon(template.name),
      size: size,
      color: color ?? getColor(template.name),
    );
  }

  /// Get icon based on template name keywords
  static IconData getIcon(String name) {
    final lower = name.toLowerCase();

    // Project & Launch
    if (lower.contains('project') || lower.contains('launch')) return Iconsax.send_2;
    // Meeting
    if (lower.contains('meeting') || lower.contains('standup')) return Iconsax.people;
    // Onboarding
    if (lower.contains('onboarding') || lower.contains('onboard')) return Iconsax.user_add;
    // Travel & Packing
    if (lower.contains('travel') || lower.contains('packing') || lower.contains('vacation')) return Iconsax.airplane;
    // Moving
    if (lower.contains('moving') || lower.contains('move')) return Iconsax.home;
    // Event & Party
    if (lower.contains('event') || lower.contains('party') || lower.contains('celebration')) return Iconsax.calendar;
    // Code Review
    if (lower.contains('code review') || lower.contains('review')) return Iconsax.code_1;
    // Deployment
    if (lower.contains('deploy') || lower.contains('release')) return Iconsax.cloud_add;
    // Bug Fix
    if (lower.contains('bug') || lower.contains('fix') || lower.contains('debug')) return Iconsax.warning_2;
    // Morning Routine
    if (lower.contains('morning') || lower.contains('routine')) return Iconsax.sun_1;
    // Meal & Food
    if (lower.contains('meal') || lower.contains('food') || lower.contains('grocery') || lower.contains('recipe')) return Iconsax.coffee;
    // Workout & Exercise
    if (lower.contains('workout') || lower.contains('exercise') || lower.contains('fitness')) return Iconsax.weight;
    // Health
    if (lower.contains('health') || lower.contains('wellness') || lower.contains('medical')) return Iconsax.heart;
    // Study & Learning
    if (lower.contains('study') || lower.contains('learn') || lower.contains('course')) return Iconsax.book_1;
    // Shopping
    if (lower.contains('shopping') || lower.contains('buy') || lower.contains('purchase')) return Iconsax.bag_2;
    // Budget & Finance
    if (lower.contains('budget') || lower.contains('finance') || lower.contains('money')) return Iconsax.wallet_2;
    // Wedding
    if (lower.contains('wedding') || lower.contains('marriage')) return Iconsax.gift;
    // Cleaning
    if (lower.contains('clean') || lower.contains('tidy')) return Iconsax.broom;
    // Sprint & Agile
    if (lower.contains('sprint') || lower.contains('agile') || lower.contains('scrum')) return Iconsax.task_square;
    // Marketing
    if (lower.contains('marketing') || lower.contains('campaign')) return Iconsax.chart_2;
    // Design
    if (lower.contains('design') || lower.contains('ui') || lower.contains('ux')) return Iconsax.pen_tool;
    // Email & Newsletter
    if (lower.contains('email') || lower.contains('newsletter')) return Iconsax.sms;
    // Security
    if (lower.contains('security') || lower.contains('audit')) return Iconsax.shield_tick;
    // Database & Backup
    if (lower.contains('database') || lower.contains('backup') || lower.contains('migration')) return Iconsax.data;
    // Testing
    if (lower.contains('test') || lower.contains('qa') || lower.contains('quality')) return Iconsax.tick_circle;
    // Documentation
    if (lower.contains('document') || lower.contains('docs') || lower.contains('wiki')) return Iconsax.document_text;
    // Interview & Hiring
    if (lower.contains('interview') || lower.contains('hiring') || lower.contains('recruit')) return Iconsax.profile_2user;
    // Presentation
    if (lower.contains('presentation') || lower.contains('pitch') || lower.contains('demo')) return Iconsax.presention_chart;
    // Content & Blog
    if (lower.contains('content') || lower.contains('blog') || lower.contains('article')) return Iconsax.edit_2;
    // Social Media
    if (lower.contains('social') || lower.contains('post')) return Iconsax.message;
    // API & Integration
    if (lower.contains('api') || lower.contains('integration')) return Iconsax.link;
    // Setup & Install
    if (lower.contains('setup') || lower.contains('install') || lower.contains('config')) return Iconsax.setting_2;
    // Performance
    if (lower.contains('performance') || lower.contains('optimize')) return Iconsax.speedometer;
    // Weekly & Daily
    if (lower.contains('weekly') || lower.contains('daily') || lower.contains('checkin')) return Iconsax.calendar_1;
    // Team
    if (lower.contains('team') || lower.contains('group')) return Iconsax.people;
    // Goal & Plan
    if (lower.contains('goal') || lower.contains('plan')) return Iconsax.flag;
    // Work category fallback
    if (lower.contains('work') || lower.contains('office') || lower.contains('business')) return Iconsax.briefcase;
    // Personal category fallback
    if (lower.contains('personal') || lower.contains('home') || lower.contains('life')) return Iconsax.user;
    // Dev category fallback
    if (lower.contains('dev') || lower.contains('code') || lower.contains('programming')) return Iconsax.code;

    // Default
    return Iconsax.clipboard_text;
  }

  /// Get color based on template name keywords
  static Color getColor(String name) {
    final lower = name.toLowerCase();

    if (lower.contains('project') || lower.contains('launch') || lower.contains('sprint')) return AppColors.categoryWork;
    if (lower.contains('meeting') || lower.contains('onboarding') || lower.contains('team')) return AppColors.categoryWork;
    if (lower.contains('travel') || lower.contains('packing') || lower.contains('vacation')) return AppColors.categoryPersonal;
    if (lower.contains('moving') || lower.contains('event') || lower.contains('wedding')) return AppColors.categoryPersonal;
    if (lower.contains('code') || lower.contains('deploy') || lower.contains('bug')) return AppColors.categoryDev;
    if (lower.contains('api') || lower.contains('test') || lower.contains('database')) return AppColors.categoryDev;
    if (lower.contains('morning') || lower.contains('meal') || lower.contains('workout')) return AppColors.categoryHealth;
    if (lower.contains('health') || lower.contains('wellness') || lower.contains('fitness')) return AppColors.categoryHealth;
    if (lower.contains('marketing') || lower.contains('design') || lower.contains('content')) return AppColors.terracotta;
    if (lower.contains('budget') || lower.contains('finance')) return AppColors.olive;
    if (lower.contains('shopping') || lower.contains('grocery')) return AppColors.categoryPersonal;

    return AppColors.primary;
  }

  /// Get background color for template icon container
  static Color getBackgroundColor(String name, bool isDark) {
    final color = getColor(name);

    if (color == AppColors.categoryWork) {
      return isDark ? AppColors.categoryWorkBgDark : AppColors.categoryWorkBgLight;
    }
    if (color == AppColors.categoryPersonal) {
      return isDark ? AppColors.categoryPersonalBgDark : AppColors.categoryPersonalBgLight;
    }
    if (color == AppColors.categoryDev) {
      return isDark ? AppColors.categoryDevBgDark : AppColors.categoryDevBgLight;
    }
    if (color == AppColors.categoryHealth) {
      return isDark ? AppColors.categoryHealthBgDark : AppColors.categoryHealthBgLight;
    }

    return isDark
        ? color.withAlpha(30)
        : color.withAlpha(20);
  }
}
