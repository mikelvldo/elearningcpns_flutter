import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/tryout.dart';
import 'tryout_intro_view_model.dart';

/// Halaman petunjuk pengerjaan sebelum ujian dimulai (seperti di CAT BKN).
class TryoutIntroView extends GetView<TryoutIntroViewModel> {
  const TryoutIntroView({super.key});

  @override
  Widget build(BuildContext context) {
    final tryout = controller.tryout;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: Text(
            'Petunjuk Pengerjaan',
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
                children: [
                  _HeroCard(tryout: tryout),
                  SizedBox(height: 16.h),
                  _CompositionCard(tryout: tryout),
                  SizedBox(height: 16.h),
                  _RulesCard(tryout: tryout),
                ],
              ),
            ),
            _buildBottom(),
          ],
        ),
      ),
    );
  }

  Widget _buildBottom() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(
              () => InkWell(
                onTap: () => controller.toggleAgreed(!controller.agreed.value),
                child: Row(
                  children: [
                    Checkbox(
                      value: controller.agreed.value,
                      onChanged: controller.toggleAgreed,
                      activeColor: AppColors.primary,
                    ),
                    Expanded(
                      child: Text(
                        'Saya sudah membaca dan memahami petunjuk di atas.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 6.h),
            Obx(
              () => SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton.icon(
                  onPressed: controller.agreed.value ? controller.start : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Mulai Ujian'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.tryout});

  final Tryout tryout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tryout.title,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
            ),
          ),
          if (tryout.description.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              tryout.description,
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.5,
                color: AppColors.whiteMuted,
              ),
            ),
          ],
          SizedBox(height: 16.h),
          Row(
            children: [
              _HeroStat(
                icon: Icons.help_outline_rounded,
                label: '${tryout.totalQuestions} soal',
              ),
              SizedBox(width: 10.w),
              _HeroStat(
                icon: Icons.timer_outlined,
                label: '${tryout.durationMinutes} menit',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: AppColors.whiteSoft,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.r, color: AppColors.white),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.section.copyWith(fontSize: 15.sp)),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}

class _CompositionCard extends StatelessWidget {
  const _CompositionCard({required this.tryout});

  final Tryout tryout;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Komposisi Soal & Passing Grade',
      child: Column(
        children: [
          const _TableRow(
            cells: ['Subtes', 'Soal', 'Nilai maks', 'Passing grade'],
            header: true,
          ),
          for (final s in TryoutSection.values)
            _TableRow(
              cells: [
                '${s.label} · ${s.fullName.replaceFirst('Tes ', '')}',
                '${tryout.countOf(s)}',
                '${tryout.maxOf(s)}',
                '${tryout.passingOf(s)}',
              ],
            ),
          _TableRow(
            cells: ['Total', '${tryout.totalQuestions}', '${tryout.maxScore}', '-'],
            bold: true,
          ),
          if (!tryout.isOfficialSize) ...[
            SizedBox(height: 10.h),
            Text(
              'Paket ini lebih singkat dari SKD resmi (110 soal). Passing grade '
              'disesuaikan secara proporsional dengan jumlah soal.',
              style: AppTextStyles.body.copyWith(fontSize: 11.sp),
            ),
          ],
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.cells, this.header = false, this.bold = false});

  final List<String> cells;
  final bool header;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: header ? 11.sp : 12.sp,
      fontWeight: header || bold ? FontWeight.w800 : FontWeight.w500,
      color: header ? AppColors.primary : AppColors.textPrimary,
    );

    return Container(
      padding: EdgeInsets.symmetric(vertical: 9.h),
      decoration: BoxDecoration(
        color: header ? AppColors.primaryLight : null,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          SizedBox(width: header ? 8.w : 0),
          Expanded(flex: 5, child: Text(cells[0], style: style)),
          Expanded(
            flex: 2,
            child: Text(cells[1], textAlign: TextAlign.center, style: style),
          ),
          Expanded(
            flex: 3,
            child: Text(cells[2], textAlign: TextAlign.center, style: style),
          ),
          Expanded(
            flex: 3,
            child: Text(cells[3], textAlign: TextAlign.center, style: style),
          ),
        ],
      ),
    );
  }
}

class _RulesCard extends StatelessWidget {
  const _RulesCard({required this.tryout});

  final Tryout tryout;

  @override
  Widget build(BuildContext context) {
    final rules = [
      'Waktu pengerjaan ${tryout.durationMinutes} menit dan terus berjalan '
          'selama ujian. Ujian berakhir otomatis saat waktu habis.',
      'Soal boleh dikerjakan tidak berurutan. Buka daftar nomor soal untuk '
          'berpindah dengan cepat.',
      'TWK dan TIU: jawaban benar bernilai 5, salah atau kosong bernilai 0. '
          'TKP: setiap pilihan bernilai 1 sampai 5.',
      'Ketuk satu pilihan untuk menjawab. Ketuk lagi pilihan yang sama untuk '
          'membatalkannya.',
      'Gunakan tombol Ragu-ragu untuk menandai soal yang ingin ditinjau lagi.',
      'Setelah selesai, Anda dapat melihat skor, status passing grade, dan '
          'pembahasan tiap soal.',
    ];

    return _Panel(
      title: 'Petunjuk',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rules.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == rules.length - 1 ? 0 : 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22.r,
                    height: 22.r,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      rules[i],
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
