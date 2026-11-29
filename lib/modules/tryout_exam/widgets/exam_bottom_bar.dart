import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../tryout_exam_view_model.dart';
import 'number_grid_sheet.dart';

/// Bilah bawah: sebelumnya, daftar soal, ragu-ragu, lanjut / selesai.
class ExamBottomBar extends StatelessWidget {
  const ExamBottomBar({super.key, required this.controller});

  final TryoutExamViewModel controller;

  void _openGrid() {
    Get.bottomSheet(
      NumberGridSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Color(0x141E5EFF),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final flagged = controller.flagged[controller.currentIndex.value];
          final isFirst = controller.isFirst;
          final isLast = controller.isLast;

          return Row(
            children: [
              _SquareButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Soal sebelumnya',
                onTap: isFirst ? null : controller.previous,
              ),
              SizedBox(width: 8.w),
              _SquareButton(
                icon: Icons.grid_view_rounded,
                tooltip: 'Daftar soal',
                onTap: _openGrid,
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 5,
                child: _FlagButton(
                  active: flagged,
                  onTap: controller.toggleFlag,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 5,
                child: SizedBox(
                  height: 46.h,
                  child: ElevatedButton(
                    onPressed: controller.next,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      backgroundColor:
                          isLast ? AppColors.success : AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            isLast ? 'Selesai' : 'Lanjut',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          isLast
                              ? Icons.check_rounded
                              : Icons.chevron_right_rounded,
                          size: 20.r,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? AppColors.primaryLight : AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: onTap,
          child: SizedBox(
            width: 46.r,
            height: 46.r,
            child: Icon(
              icon,
              size: 24.r,
              color: enabled ? AppColors.primary : AppColors.border,
            ),
          ),
        ),
      ),
    );
  }
}

class _FlagButton extends StatelessWidget {
  const _FlagButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.warning : AppColors.warningBackground,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: SizedBox(
          height: 46.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                active ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                size: 18.r,
                color: active ? AppColors.white : const Color(0xFFB36B00),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  'Ragu-ragu',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: active ? AppColors.white : const Color(0xFFB36B00),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
