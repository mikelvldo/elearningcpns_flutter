import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../data/models/tryout_question.dart';

/// Kartu soal: nomor, subtes + kategori, penanda ragu-ragu, dan teks soal.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.number,
    required this.question,
    required this.flagged,
  });

  final int number;
  final TryoutQuestion question;
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x141E5EFF),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'No. $number',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: AppBadge(
                  label: '${question.section.label} · ${question.category}',
                ),
              ),
              const Spacer(),
              if (flagged)
                Icon(Icons.flag_rounded, size: 20.r, color: AppColors.warning),
            ],
          ),
          SizedBox(height: 14.h),
          const Divider(height: 1, color: AppColors.border),
          SizedBox(height: 14.h),
          Text(
            question.text,
            style: TextStyle(
              fontSize: 15.sp,
              height: 1.6,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
