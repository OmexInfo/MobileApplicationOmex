import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/l10n/app_texts.dart';

import 'DownloadWorkSheetsTab.dart';
import 'EngineCalculatorTab.dart';
import 'WorkSheetsTab.dart';

class ShopToolsScreen extends StatefulWidget {
  const ShopToolsScreen({super.key});

  @override
  State<ShopToolsScreen> createState() => _ShopToolsScreenState();
}

class _ShopToolsScreenState extends State<ShopToolsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _engineCalculatorKey = GlobalKey<EngineCalculatorTabState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0063a5),
        elevation: 0,
        title: Text(
          appText(context, 'Shop Tools'),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: FaIcon(
            FontAwesomeIcons.arrowLeft,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          // if (_tabController.index == 0)
          //   IconButton(
          //     icon: const Icon(Icons.print_outlined, color: Colors.white),
          //     onPressed: () => _engineCalculatorKey.currentState?.handlePrint(),
          //   ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            automaticIndicatorColorAdjustment: true,
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            tabs: [
              Tab(child: Text(appText(context, 'Engine Calculator'))),
              Tab(child: Text(appText(context, 'Work Sheets'))),
              Tab(child: Text(appText(context, 'Download Work Sheets'))),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          EngineCalculatorTab(key: _engineCalculatorKey),
          WorkSheetsTab(),
          DownloadWorkSheetsTab(),
        ],
      ),
    );
  }
}
