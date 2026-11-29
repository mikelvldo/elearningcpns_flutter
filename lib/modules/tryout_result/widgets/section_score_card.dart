import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_badge.dart';

/// Kartu skor satu subtes: nilai, batang progres, dan penanda passing grade.
class SectionScoreCard extends StatelessWidget {
  const SectionScoreCard({
    super.key,
    required this.label,
    required this.fullName,
    required this.score,
    required this.maxScore,
    required this.passing,
    required this.detail,
  });

  final String label;
  final String fullName;
  final int score;
  final int maxScore;
  final int passing;
  final String detail;

  bool get _passed => score >= passing;

  @override
  Widget build(BuildContext context) {
    final color = _passed ? AppColors.success : AppColors.error;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      fullName,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AppBadge(
                label: _passed ? 'Lolos PG' : 'Belum lolos PG',
                background: _passed
                    ? AppColors.successBackground
                    : AppColors.errorBackground,
                foreground: color,
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: 26.sp,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                '/ $maxScore',
                style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary),
              ),
              const Spacer(),
              Text(
                'Passing grade $passing',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _ScoreBar(score: score, max: maxScore, passing: passing, color: color),
          SizedBox(height: 10.h),
          Text(
            detail,
            style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({
    required this.score,
    required this.max,
    required this.passing,
    required this.color,
  });

  final int score;
  final int max;
  final int passing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fill = max == 0 ? 0.0 : (score / max).clamp(0.0, 1.0).toDouble();
    final mark = max == 0 ? 0.0 : (passing / max).clamp(0.0, 1.0).toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: 14.h,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 10.h,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              Container(
                height: 10.h,
                width: width * fill,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              Positioned(
                left: (width * mark - 1).clamp(0.0, width).toDouble(),
                child: Container(
                  width: 2.w,
                  height: 14.h,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
