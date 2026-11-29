import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/tryout.dart';
import '../tryout_exam_view_model.dart';

/// Daftar nomor soal (seperti panel nomor di CAT BKN), dikelompokkan per
/// subtes. Warna: hijau = terjawab, kuning = ragu-ragu, putih = belum.
class NumberGridSheet extends StatelessWidget {
  const NumberGridSheet({super.key, required this.controller});

  final TryoutExamViewModel controller;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.82;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 8.h),
              child: Row(
                children: [
                  Text(
                    'Daftar Soal',
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Obx(
                    () => Text(
                      'Terjawab ${controller.answeredCount}/${controller.questions.length}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Wrap(
                spacing: 14.w,
                runSpacing: 6.h,
                children: const [
                  _LegendItem(color: AppColors.white, label: 'Belum', bordered: true),
                  _LegendItem(color: AppColors.success, label: 'Terjawab'),
                  _LegendItem(color: AppColors.warning, label: 'Ragu-ragu'),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final s in TryoutSection.values) _buildSection(s),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 14.h),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.back();
                    controller.requestFinish();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Akhiri Ujian'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(TryoutSection section) {
    final indices = <int>[
      for (var i = 0; i < controller.questions.length; i++)
        if (controller.questions[i].section == section) i,
    ];
    if (indices.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${section.label} · ${section.fullName}',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final i in indices)
                _NumberCell(index: i, controller: controller),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberCell extends StatelessWidget {
  const _NumberCell({required this.index, required this.controller});

  final int index;
  final TryoutExamViewModel controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final answered = controller.answers[index] != null;
      final flagged = controller.flagged[index];
      final isCurrent = controller.currentIndex.value == index;

      Color fill = AppColors.white;
      Color text = AppColors.textPrimary;
      if (flagged) {
        fill = AppColors.warning;
        text = AppColors.white;
      } else if (answered) {
        fill = AppColors.success;
        text = AppColors.white;
      }

      return InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: () {
          controller.goTo(index);
          Get.back();
        },
        child: Container(
          width: 44.r,
          height: 44.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isCurrent ? AppColors.primary : AppColors.border,
              width: isCurrent ? 2.5 : 1,
            ),
          ),
          child: Text(
            '${index + 1}',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w800,
              color: text,
            ),
          ),
        ),
      );
    });
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.bordered = false,
  });

  final Color color;
  final String label;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14.r,
          height: 14.r,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4.r),
            border: Border.all(
              color: bordered ? AppColors.border : color,
            ),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
