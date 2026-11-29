import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../../data/models/tryout.dart';
import '../tryout_exam_view_model.dart';

/// Header biru: judul, nomor soal, timer hitung mundur, tab subtes, progres.
class ExamHeader extends StatelessWidget {
  const ExamHeader({super.key, required this.controller});

  final TryoutExamViewModel controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        6.w,
        MediaQuery.of(context).padding.top + 6.h,
        14.w,
        12.h,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Keluar',
                onPressed: controller.onBackPressed,
                icon: const Icon(Icons.close_rounded, color: AppColors.white),
              ),
              Expanded(child: _buildTitle()),
              _TimerPill(controller: controller),
            ],
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: _SectionTabs(controller: controller),
          ),
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: _buildProgress(),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          controller.tryout.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.white,
          ),
        ),
        Obx(() {
          if (controller.questions.isEmpty) return const SizedBox.shrink();
          final i = controller.currentIndex.value;
          return Text(
            'Soal ${i + 1} dari ${controller.questions.length}',
            style: TextStyle(fontSize: 12.sp, color: AppColors.whiteMuted),
          );
        }),
      ],
    );
  }

  Widget _buildProgress() {
    return Obx(() {
      final total = controller.questions.length;
      final value = total == 0 ? 0.0 : controller.answeredCount / total;
      return ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 5.h,
          backgroundColor: AppColors.whiteSoft,
          valueColor: const AlwaysStoppedAnimation(AppColors.white),
        ),
      );
    });
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({required this.controller});

  final TryoutExamViewModel controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final low = controller.isTimeLow;
      final color = low ? AppColors.error : AppColors.primary;
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: low ? AppColors.errorBackground : AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined, size: 16.r, color: color),
            SizedBox(width: 5.w),
            Text(
              formatClock(controller.remainingSeconds.value),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _SectionTabs extends StatelessWidget {
  const _SectionTabs({required this.controller});

  final TryoutExamViewModel controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.questions.isEmpty) return const SizedBox.shrink();

      final currentSection = controller.current.section;
      return Row(
        children: [
          for (final s in TryoutSection.values)
            if (controller.totalIn(s) > 0)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: _Tab(
                    label: s.label,
                    progress:
                        '${controller.answeredIn(s)}/${controller.totalIn(s)}',
                    active: s == currentSection,
                    onTap: () => controller.goToSection(s),
                  ),
                ),
              ),
        ],
      );
    });
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.progress,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String progress;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.primary : AppColors.white;
    return Material(
      color: active ? AppColors.white : AppColors.whiteSoft,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 7.h),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
              Text(
                progress,
                style: TextStyle(fontSize: 10.sp, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
