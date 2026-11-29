import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/exam_option_tile.dart';
import '../../core/widgets/state_message.dart';
import '../../data/models/tryout.dart';
import '../../data/models/tryout_question.dart';
import 'tryout_review_view_model.dart';

/// Pembahasan: tiap soal menampilkan jawaban Anda, kunci, dan penjelasan.
class TryoutReviewView extends GetView<TryoutReviewViewModel> {
  const TryoutReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Pembahasan · ${controller.args.tryout.title}',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(child: Obx(_buildList)),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 8.h),
      child: Obx(() {
        final selected = controller.section.value;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: 'Semua',
                active: selected == null,
                onTap: () => controller.selectSection(null),
              ),
              for (final s in TryoutSection.values)
                if (controller.args.tryout.countOf(s) > 0)
                  _FilterChip(
                    label: s.label,
                    active: selected == s,
                    onTap: () => controller.selectSection(s),
                  ),
              _FilterChip(
                label: 'Hanya yang kurang tepat',
                icon: Icons.error_outline_rounded,
                active: controller.onlyMistakes.value,
                onTap: controller.toggleMistakes,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildList() {
    final indices = controller.visibleIndices;
    if (indices.isEmpty) {
      return const StateMessage(
        icon: Icons.celebration_outlined,
        text: 'Tidak ada soal pada filter ini.',
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 28.h),
      itemCount: indices.length,
      separatorBuilder: (_, __) => SizedBox(height: 16.h),
      itemBuilder: (_, i) {
        final index = indices[i];
        return _ReviewCard(
          number: index + 1,
          question: controller.args.questions[index],
          selected: controller.args.answers[index],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.white : AppColors.primary;
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: Material(
        color: active ? AppColors.primary : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14.r, color: fg),
                  SizedBox(width: 4.w),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.number,
    required this.question,
    required this.selected,
  });

  final int number;
  final TryoutQuestion question;
  final int? selected;

  bool get _isTkp => question.section == TryoutSection.tkp;

  @override
  Widget build(BuildContext context) {
    final best = question.bestIndex;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'No. $number',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  '${question.section.label} · ${question.category}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              _buildStatus(),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            question.text,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.6,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 14.h),
          for (var i = 0; i < question.options.length; i++)
            ExamOptionTile(
              index: i,
              text: question.options[i].text,
              visual: _visualFor(i, best),
              trailing: _isTkp ? '+${question.options[i].score}' : null,
            ),
          SizedBox(height: 2.h),
          _buildExplanation(best),
        ],
      ),
    );
  }

  OptionVisual _visualFor(int i, int best) {
    if (i == best) return OptionVisual.correct;
    if (i == selected) {
      return _isTkp ? OptionVisual.selected : OptionVisual.wrong;
    }
    return OptionVisual.normal;
  }

  Widget _buildStatus() {
    if (selected == null) {
      return const AppBadge(
        label: 'Tidak dijawab',
        background: AppColors.warningBackground,
        foreground: Color(0xFFB36B00),
      );
    }
    if (_isTkp) {
      return AppBadge(label: 'Skor ${question.scoreOf(selected)}/5');
    }
    final correct = selected == question.bestIndex;
    return AppBadge(
      label: correct ? 'Benar' : 'Salah',
      background:
          correct ? AppColors.successBackground : AppColors.errorBackground,
      foreground: correct ? AppColors.success : AppColors.error,
    );
  }

  Widget _buildExplanation(int best) {
    final key = ExamOptionTile.letter(best);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isTkp ? 'JAWABAN TERBAIK: $key' : 'KUNCI: $key',
            style: AppTextStyles.overline,
          ),
          if (question.explanation.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              question.explanation,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
