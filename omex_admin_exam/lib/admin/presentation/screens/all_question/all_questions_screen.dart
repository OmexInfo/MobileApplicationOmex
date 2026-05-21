import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/presentation/screens/all_question/widget/questions_list_card.dart';
import 'package:omex_admin_exam/admin/presentation/screens/all_question/widget/search_filter_card.dart';
import '../../../../core/constants/color.dart';
import '../../../../core/constants/strings.dart';
import 'controller/all_question_controller.dart';
// Import your widgets

class AllQuestionsScreen extends StatefulWidget {
  const AllQuestionsScreen({super.key});

  @override
  State<AllQuestionsScreen> createState() => _AllQuestionsScreenState();
}

class _AllQuestionsScreenState extends State<AllQuestionsScreen> with TickerProviderStateMixin {
  final AllQuestionController controller = Get.put(AllQuestionController());

  // Responsive Helpers
  bool get isTablet => MediaQuery.of(context).size.shortestSide >= 600;
  bool get isLargeTablet => MediaQuery.of(context).size.shortestSide >= 900;
  double get screenWidth => MediaQuery.of(context).size.width;

  double get horizontalPadding {
    if (isLargeTablet) return screenWidth * 0.15;
    if (isTablet) return screenWidth * 0.1;
    return 20.0;
  }

  double get cardMaxWidth {
    if (isLargeTablet) return 1000;
    if (isTablet) return 700;
    return double.infinity;
  }

  @override
  void initState() {
    super.initState();
     controller.filterAnimationController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    controller.filterAnimation = CurvedAnimation(parent: controller.filterAnimationController, curve: Curves.easeInOut);

    // Load data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadFilterData();
    });
  }

  @override
  void dispose() {
    controller.filterAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight, minWidth: constraints.maxWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: isTablet ? 28 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 1. Search and Filter Section
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(maxWidth: cardMaxWidth),
                        child: SearchAndFilterCard(controller: controller, isTablet: isTablet),
                      ),

                      SizedBox(height: isTablet ? 24 : 16),

                      // 2. Questions List Section
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(maxWidth: cardMaxWidth),
                        child: QuestionsListCard(controller: controller, isTablet: isTablet),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      centerTitle: false,
      title: Text(allQuestionsText, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: appBarColor,
      foregroundColor: appBarTextColor,
      elevation: 0,
      actions: [
        Obx(() => Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Text(
                controller.dataModeAdminPanelController.isAdminMode ? 'DEVELOPMENT' : 'LIVE',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        )),
      ],
    );
  }
}