import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';

enum OptionVisual { normal, selected, correct, wrong }

/// Pilihan jawaban bergaya CAT: huruf A-E di lingkaran + teks.
/// Dipakai di layar ujian dan layar pembahasan.
class ExamOptionTile extends StatelessWidget {
  const ExamOptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.visual,
    this.onTap,
    this.trailing,
  });

  final int index;
  final String text;
  final OptionVisual visual;
  final VoidCallback? onTap;

  /// Label kecil di kanan (mis. "+4" pada pembahasan TKP).
  final String? trailing;

  static String letter(int index) => String.fromCharCode(65 + index);

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(visual);

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: style.background,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: style.border, width: style.borderWidth),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28.r,
                  height: 28.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: style.badgeFill,
                    shape: BoxShape.circle,
                    border: Border.all(color: style.badgeBorder),
                  ),
                  child: Text(
                    letter(index),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                      color: style.badgeText,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 14.sp,
                        height: 1.45,
                        fontWeight: visual == OptionVisual.normal
                            ? FontWeight.w500
                            : FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  SizedBox(width: 8.w),
                  Padding(
                    padding: EdgeInsets.only(top: 5.h),
                    child: Text(
                      trailing!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: style.badgeBorder,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  _TileStyle _styleFor(OptionVisual v) {
    switch (v) {
      case OptionVisual.selected:
        return const _TileStyle(
          background: AppColors.primaryLight,
          border: AppColors.primary,
          borderWidth: 1.6,
          badgeFill: AppColors.primary,
          badgeBorder: AppColors.primary,
          badgeText: AppColors.white,
        );
      case OptionVisual.correct:
        return const _TileStyle(
          background: AppColors.successBackground,
          border: AppColors.success,
          borderWidth: 1.6,
          badgeFill: AppColors.success,
          badgeBorder: AppColors.success,
          badgeText: AppColors.white,
        );
      case OptionVisual.wrong:
        return const _TileStyle(
          background: AppColors.errorBackground,
          border: AppColors.error,
          borderWidth: 1.6,
          badgeFill: AppColors.error,
          badgeBorder: AppColors.error,
          badgeText: AppColors.white,
        );
      case OptionVisual.normal:
        return const _TileStyle(
          background: AppColors.white,
          border: AppColors.border,
          borderWidth: 1,
          badgeFill: AppColors.white,
          badgeBorder: AppColors.border,
          badgeText: AppColors.primary,
        );
    }
  }
}

class _TileStyle {
  const _TileStyle({
    required this.background,
    required this.border,
    required this.borderWidth,
    required this.badgeFill,
    required this.badgeBorder,
    required this.badgeText,
  });

  final Color background;
  final Color border;
  final double borderWidth;
  final Color badgeFill;
  final Color badgeBorder;
  final Color badgeText;
}
