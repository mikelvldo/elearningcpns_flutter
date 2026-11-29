import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../core/widgets/exam_option_tile.dart';
import '../../core/widgets/state_message.dart';
import 'tryout_exam_view_model.dart';
import 'widgets/exam_bottom_bar.dart';
import 'widgets/exam_header.dart';
import 'widgets/question_card.dart';

/// Layar ujian bergaya CAT BKN: header + timer, kartu soal, pilihan A-E,
/// dan bilah navigasi di bawah.
class TryoutExamView extends GetView<TryoutExamViewModel> {
  const TryoutExamView({super.key});

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        await controller.onBackPressed();
        return false;
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Column(
                children: [
                  ExamHeader(controller: controller),
                  Expanded(child: Obx(_buildBody)),
                  Obx(() {
                    final ready = !controller.isLoading.value &&
                        controller.errorMessage.value == null &&
                        controller.questions.isNotEmpty;
                    return ready
                        ? ExamBottomBar(controller: controller)
                        : const SizedBox.shrink();
                  }),
                ],
              ),
              Obx(
                () => controller.isSubmitting.value
                    ? const _SubmittingOverlay()
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = controller.errorMessage.value;
    if (error != null) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        text: error,
        actionLabel: 'Coba lagi',
        onAction: controller.loadQuestions,
      );
    }

    final index = controller.currentIndex.value;
    final question = controller.questions[index];
    final selected = controller.answers[index];

    return SingleChildScrollView(
      controller: controller.scrollController,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QuestionCard(
            number: index + 1,
            question: question,
            flagged: controller.flagged[index],
          ),
          SizedBox(height: 16.h),
          for (var i = 0; i < question.options.length; i++)
            ExamOptionTile(
              index: i,
              text: question.options[i].text,
              visual:
                  selected == i ? OptionVisual.selected : OptionVisual.normal,
              onTap: () => controller.select(i),
            ),
        ],
      ),
    );
  }
}

class _SubmittingOverlay extends StatelessWidget {
  const _SubmittingOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: const Color(0xCCFFFFFF),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 14.h),
            Text(
              'Menghitung nilai...',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
