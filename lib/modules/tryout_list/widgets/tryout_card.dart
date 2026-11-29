import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../data/models/tryout.dart';
import '../../../data/models/tryout_result.dart';

/// Kartu satu paket tryout: nomor, judul, info singkat, dan skor terakhir.
class TryoutCard extends StatelessWidget {
  const TryoutCard({
    super.key,
    required this.tryout,
    required this.onTap,
    this.result,
  });

  final Tryout tryout;
  final TryoutResult? result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x141E5EFF),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NumberBox(order: tryout.order),
                    SizedBox(width: 14.w),
                    Expanded(child: _buildInfo()),
                    Icon(Icons.chevron_right_rounded,
                        size: 24.r, color: AppColors.textSecondary),
                  ],
                ),
                SizedBox(height: 14.h),
                const Divider(height: 1, color: AppColors.border),
                SizedBox(height: 12.h),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tryout.title, style: AppTextStyles.cardTitle),
        if (tryout.subtitle.isNotEmpty) ...[
          SizedBox(height: 3.h),
          Text(
            tryout.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(fontSize: 12.sp),
          ),
        ],
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 6.h,
          children: [
            AppBadge(
              icon: Icons.help_outline_rounded,
              label: '${tryout.totalQuestions} soal',
            ),
            AppBadge(
              icon: Icons.timer_outlined,
              label: '${tryout.durationMinutes} menit',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter() {
    final r = result;
    if (r == null) {
      return Row(
        children: [
          Icon(Icons.radio_button_unchecked_rounded,
              size: 18.r, color: AppColors.textSecondary),
          SizedBox(width: 8.w),
          Text(
            'Belum dikerjakan',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
          ),
        ],
      );
    }

    final color = r.passed ? AppColors.success : AppColors.error;
    return Row(
      children: [
        Icon(
          r.passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
          size: 18.r,
          color: color,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            'Skor terakhir ${r.totalScore} / ${r.maxScore}',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        AppBadge(
          label: r.passed ? 'Memenuhi PG' : 'Belum memenuhi PG',
          background:
              r.passed ? AppColors.successBackground : AppColors.errorBackground,
          foreground: color,
        ),
      ],
    );
  }
}

class _NumberBox extends StatelessWidget {
  const _NumberBox({required this.order});

  final int order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52.r,
      height: 52.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        order.toString().padLeft(2, '0'),
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.w800,
          color: AppColors.white,
        ),
      ),
    );
  }
}
