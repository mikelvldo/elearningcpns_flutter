import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/state_message.dart';
import '../home/widgets/stat_chip.dart';
import 'tryout_list_view_model.dart';
import 'widgets/tryout_card.dart';

class TryoutListView extends GetView<TryoutListViewModel> {
  const TryoutListView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _buildHeader(context),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 32.h),
                child: Obx(_buildContent),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        8.w,
        MediaQuery.of(context).padding.top + 8.h,
        20.w,
        26.h,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            tooltip: 'Kembali',
            onPressed: Get.back,
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
          ),
          Padding(
            padding: EdgeInsets.only(left: 12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SIMULASI CAT BKN',
                  style: TextStyle(
                    fontSize: 11.sp,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.whiteMuted,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Tryout SKD CPNS 2026',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
                SizedBox(height: 16.h),
                Wrap(
                  spacing: 10.w,
                  runSpacing: 8.h,
                  children: const [
                    StatChip(icon: Icons.flag_outlined, label: 'TWK'),
                    StatChip(icon: Icons.psychology_outlined, label: 'TIU'),
                    StatChip(icon: Icons.groups_outlined, label: 'TKP'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (controller.isLoading.value) {
      return Column(children: List.generate(3, (_) => const _CardSkeleton()));
    }

    final error = controller.errorMessage.value;
    if (error != null) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        text: error,
        actionLabel: 'Coba lagi',
        onAction: controller.load,
      );
    }

    if (controller.tryouts.isEmpty) {
      return const StateMessage(
        icon: Icons.inbox_outlined,
        text: 'Belum ada tryout tersedia.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Pilih Paket Tryout'),
        SizedBox(height: 14.h),
        for (final tryout in controller.tryouts)
          Padding(
            padding: EdgeInsets.only(bottom: 14.h),
            child: TryoutCard(
              tryout: tryout,
              result: controller.latestResults[tryout.id],
              onTap: () => controller.open(tryout),
            ),
          ),
      ],
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 118.h,
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20.r),
      ),
    );
  }
}
