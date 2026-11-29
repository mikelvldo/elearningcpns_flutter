import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/tryout.dart';
import '../home/widgets/stat_chip.dart';
import 'tryout_result_view_model.dart';
import 'widgets/section_score_card.dart';

class TryoutResultView extends GetView<TryoutResultViewModel> {
  const TryoutResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final args = controller.args;
    final result = args.result;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildHeader(context),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
                    child: Column(
                      children: [
                        for (final s in TryoutSection.values)
                          if (args.tryout.countOf(s) > 0)
                            Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: SectionScoreCard(
                                label: s.label,
                                fullName: s.fullName,
                                score: result.scoreOf(s),
                                maxScore: args.tryout.maxOf(s),
                                passing: args.tryout.passingOf(s),
                                detail: _detail(s),
                              ),
                            ),
                        if (!args.saved) const _NotSavedNote(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  String _detail(TryoutSection s) {
    final total = controller.args.tryout.countOf(s);
    if (s == TryoutSection.tkp) {
      return 'Terjawab ${controller.answeredIn(s)} dari $total soal · '
          'setiap pilihan bernilai 1-5';
    }
    final correct = controller.correctIn(s);
    final answered = controller.answeredIn(s);
    return 'Benar $correct · Salah ${answered - correct} · '
        'Kosong ${total - answered}';
  }

  Widget _buildHeader(BuildContext context) {
    final args = controller.args;
    final result = args.result;
    final passed = result.passed;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20.w,
        MediaQuery.of(context).padding.top + 20.h,
        20.w,
        28.h,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: passed
              ? const [Color(0xFF1FA463), Color(0xFF0E7A48)]
              : const [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28.r)),
      ),
      child: Column(
        children: [
          Text(
            args.tryout.title.toUpperCase(),
            style: TextStyle(
              fontSize: 12.sp,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: AppColors.whiteMuted,
            ),
          ),
          SizedBox(height: 14.h),
          Icon(
            passed ? Icons.emoji_events_rounded : Icons.flag_circle_rounded,
            size: 46.r,
            color: AppColors.white,
          ),
          SizedBox(height: 10.h),
          Text(
            passed ? 'Memenuhi Passing Grade' : 'Belum Memenuhi Passing Grade',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${result.totalScore}',
                style: TextStyle(
                  fontSize: 52.sp,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  color: AppColors.white,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 6.h, left: 6.w),
                child: Text(
                  '/ ${result.maxScore}',
                  style: TextStyle(fontSize: 16.sp, color: AppColors.whiteMuted),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10.w,
            runSpacing: 8.h,
            children: [
              StatChip(
                icon: Icons.check_circle_outline_rounded,
                label: '${result.answeredCount}/${result.totalQuestions} terjawab',
              ),
              StatChip(
                icon: Icons.timer_outlined,
                label: formatClock(result.durationUsedSeconds),
              ),
              if (result.timedOut)
                const StatChip(
                  icon: Icons.hourglass_bottom_rounded,
                  label: 'Waktu habis',
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton.icon(
                onPressed: controller.openReview,
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text('Lihat Pembahasan'),
              ),
            ),
            TextButton(
              onPressed: controller.backToList,
              child: const Text('Kembali ke Daftar Tryout'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotSavedNote extends StatelessWidget {
  const _NotSavedNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warningBackground,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 20.r, color: AppColors.warning),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Hasil belum terkirim ke server. Akan dicoba lagi saat koneksi '
              'tersedia.',
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF8A5300)),
            ),
          ),
        ],
      ),
    );
  }
}
