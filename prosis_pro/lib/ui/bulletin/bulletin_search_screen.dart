// bulletin_search_screen.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/bulletin/bulletin_details_models.dart';
import 'package:prosis_pro/data/bulletin/bulletins_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class Bulletin {
  final int id;
  final String issueDate;
  final String title;
  final String type; // SB (Service Bulletin) or TB (Technical Bulletin)
  final String revised; // Y or N
  final String number;

  Bulletin({
    required this.id,
    required this.issueDate,
    required this.title,
    required this.type,
    required this.revised,
    required this.number,
  });
}

class BulletinSearchScreen extends StatefulWidget {
  const BulletinSearchScreen({super.key});

  @override
  State<BulletinSearchScreen> createState() => _BulletinSearchScreenState();
}

class _BulletinSearchScreenState extends State<BulletinSearchScreen> {
  // Search controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _engineIdController = TextEditingController();
  final TextEditingController _typeCodeController = TextEditingController();
  final TextEditingController _subjectAreaController = TextEditingController();

  // Filter controllers
  String _selectedManufacturer = 'ALL';
  String _selectedCastingType = '*';
  String _selectedBulletinType = 'ALL';
  String _selectedRevised = 'ALL';
  String _selectedLanguageId = '1';

  List<Bulletin> bulletinData = [];
  bool _bulletinLoading = true;
  bool _bulletinLoadError = false;
  String? _bulletinLoadMessage;
  bool _didScheduleInitialLoad = false;
  List<String> _castingTypeFilterOptions = const ['*'];
  Map<String, String> _castingTypeDisplayLabels = const {'*': '*'};

  Bulletin _bulletinFromMap(Map<String, String> m) => Bulletin(
    id: int.tryParse(m['id'] ?? '0') ?? 0,
    issueDate: m['issueDate'] ?? '',
    title: m['title'] ?? '',
    type: m['type'] ?? '',
    revised: m['revised'] ?? '',
    number: m['number'] ?? '',
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didScheduleInitialLoad) return;
    _didScheduleInitialLoad = true;
    _loadCastingTypeFilterOptions();
    _loadBulletins();
  }

  Future<void> _loadCastingTypeFilterOptions() async {
    try {
      final items = await AppServices.dashboardRepository
          .fetchCastingTypeOptions();
      if (!mounted) return;
      final values =
          items
              .map((item) => item.value?.trim())
              .where((value) => value != null && value.isNotEmpty)
              .map((value) => value!)
              .toSet()
              .toList()
            ..sort();
      final labels = <String, String>{'*': '*'};
      for (final item in items) {
        final value = item.value?.trim();
        if (value == null || value.isEmpty) continue;
        labels[value] = (item.label?.trim().isNotEmpty ?? false)
            ? item.label!.trim()
            : value;
      }
      setState(() {
        _castingTypeFilterOptions = ['*', ...values];
        _castingTypeDisplayLabels = labels;
        if (!_castingTypeFilterOptions.contains(_selectedCastingType)) {
          _selectedCastingType = '*';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _castingTypeFilterOptions = const ['*'];
        _castingTypeDisplayLabels = const {'*': '*'};
      });
    }
  }

  Future<void> _loadBulletins() async {
    setState(() {
      _bulletinLoading = true;
      _bulletinLoadError = false;
      _bulletinLoadMessage = null;
    });
    try {
      final rows = await AppServices.bulletinRepository.fetchBulletins(
        filter: _buildApiFilter(),
      );
      if (!mounted) return;
      setState(() {
        bulletinData = rows.map(_bulletinFromMap).toList();
        _bulletinLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _bulletinLoadError = true;
        _bulletinLoadMessage = e.toString();
        bulletinData = [];
        _bulletinLoading = false;
      });
    }
  }

  BulletinListFilter _buildApiFilter() {
    final localeCode = Localizations.localeOf(context).languageCode;
    final defaultLanguageId = localeCode == 'es' ? 5 : 1;
    final languageId = int.tryParse(_selectedLanguageId) ?? defaultLanguageId;
    final engineId = int.tryParse(_engineIdController.text.trim());
    final subjectCategory = _selectedCastingType.trim();
    return BulletinListFilter(
      languageId: languageId,
      engineId: engineId,
      subjectCategory:
          subjectCategory.isEmpty ||
              subjectCategory == '*' ||
              subjectCategory == 'ALL'
          ? null
          : subjectCategory,
      bulletinType: _selectedBulletinType == 'ALL'
          ? null
          : _selectedBulletinType,
      revised: _selectedRevised == 'ALL' ? null : _selectedRevised,
      title: _titleController.text.trim(),
      bulletinText: _textController.text.trim(),
      number: _numberController.text.trim(),
      typeCode: _typeCodeController.text.trim(),
      make: _selectedManufacturer == 'ALL' ? null : _selectedManufacturer,
      subjectArea: _subjectAreaController.text.trim(),
    );
  }

  void _showSearchFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchFilterDialog(
        titleController: _titleController,
        textController: _textController,
        numberController: _numberController,
        selectedManufacturer: _selectedManufacturer,
        selectedCastingType: _selectedCastingType,
        selectedBulletinType: _selectedBulletinType,
        selectedRevised: _selectedRevised,
        castingTypeItems: _castingTypeFilterOptions,
        castingTypeLabels: _castingTypeDisplayLabels,
        selectedLanguageId: _selectedLanguageId,
        engineIdController: _engineIdController,
        typeCodeController: _typeCodeController,
        subjectAreaController: _subjectAreaController,
        onManufacturerChanged: (value) {
          setState(() => _selectedManufacturer = value!);
        },
        onCastingTypeChanged: (value) {
          setState(() => _selectedCastingType = value!);
        },
        onBulletinTypeChanged: (value) {
          setState(() => _selectedBulletinType = value!);
        },
        onRevisedChanged: (value) {
          setState(() => _selectedRevised = value!);
        },
        onLanguageIdChanged: (value) {
          setState(() => _selectedLanguageId = value!);
        },
        onClearSearch: () {
          setState(() {
            _titleController.clear();
            _textController.clear();
            _numberController.clear();
            _engineIdController.clear();
            _typeCodeController.clear();
            _subjectAreaController.clear();
            _selectedManufacturer = 'ALL';
            _selectedLanguageId = '1';
          });
        },
        onClearFilter: () {
          setState(() {
            _selectedCastingType = '*';
            _selectedBulletinType = 'ALL';
            _selectedRevised = 'ALL';
          });
        },
        onSearch: () {
          _loadBulletins();
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildBulletinsFoundLabel(BuildContext context) {
    if (_bulletinLoading || _bulletinLoadError) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        '${appText(context, 'Bulletin found:')} ${bulletinData.length}',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _numberController.dispose();
    _engineIdController.dispose();
    _typeCodeController.dispose();
    _subjectAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: Color(0xFF0063a5),
          elevation: 0,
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
          title: Text(
            appText(context, 'Bulletin'),
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const FaIcon(
                FontAwesomeIcons.sliders,
                size: 20,
                fontWeight: FontWeight.normal,
              ),
              onPressed: _showSearchFilterDialog,
              tooltip: appText(context, 'Filter'),
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            isScrollable: false,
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
              Tab(text: appText(context, 'Search Results')),
              Tab(text: appText(context, 'Latest Bulletins')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;

                return SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 12 : 16),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_bulletinLoading)
                          _BulletinLoadingShimmer(isMobile: isMobile),
                        if (_bulletinLoadError)
                          Material(
                            color: Colors.red.shade50,
                            child: ListTile(
                              leading: FaIcon(
                                FontAwesomeIcons.circleExclamation,
                                color: Colors.red.shade800,
                              ),
                              title: Text(
                                _bulletinLoadMessage ??
                                    appText(context, 'Load failed'),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.red.shade900,
                                ),
                              ),
                              trailing: TextButton(
                                onPressed: _loadBulletins,
                                child: Text(appText(context, 'Retry')),
                              ),
                            ),
                          ),
                        _buildBulletinsFoundLabel(context),
                        if (!_bulletinLoading &&
                            !_bulletinLoadError &&
                            bulletinData.isEmpty)
                          Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              appText(context, 'No bulletins to display.'),
                            ),
                          ),
                        if (!_bulletinLoading)
                          BulletinTable(
                            bulletins: bulletinData,
                            isMobile: isMobile,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;

                return SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 12 : 16),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_bulletinLoading)
                          _BulletinLoadingShimmer(isMobile: isMobile),
                        if (_bulletinLoadError)
                          Material(
                            color: Colors.red.shade50,
                            child: ListTile(
                              leading: FaIcon(
                                FontAwesomeIcons.circleExclamation,
                                color: Colors.red.shade800,
                              ),
                              title: Text(
                                _bulletinLoadMessage ??
                                    appText(context, 'Load failed'),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.red.shade900,
                                ),
                              ),
                              trailing: TextButton(
                                onPressed: _loadBulletins,
                                child: Text(appText(context, 'Retry')),
                              ),
                            ),
                          ),
                        _buildBulletinsFoundLabel(context),
                        if (!_bulletinLoading &&
                            !_bulletinLoadError &&
                            bulletinData.isEmpty)
                          Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              appText(context, 'No bulletins to display.'),
                            ),
                          ),
                        if (!_bulletinLoading)
                          BulletinTable(
                            bulletins: bulletinData,
                            isMobile: isMobile,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// bulletin_table.dart
class BulletinTable extends StatelessWidget {
  final List<Bulletin> bulletins;
  final bool isMobile;

  const BulletinTable({
    super.key,
    required this.bulletins,
    required this.isMobile,
  });

  void _openBulletinDetail(BuildContext context, Bulletin bulletin) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            BulletinDetailScreen(bulletin: bulletin),
        fullscreenDialog: true,
      ),
    );
  }

  String _formatIssueDate(String rawDate) {
    final value = rawDate.trim();
    if (value.isEmpty) return '-';

    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final parsedDate = DateTime.tryParse(value);
    if (parsedDate != null) {
      return '${twoDigits(parsedDate.month)}-${twoDigits(parsedDate.day)}-${parsedDate.year}';
    }

    final monthFirst = RegExp(
      r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$',
    ).firstMatch(value);
    if (monthFirst != null) {
      final month = int.tryParse(monthFirst.group(1)!);
      final day = int.tryParse(monthFirst.group(2)!);
      final year = int.tryParse(monthFirst.group(3)!);
      if (month != null && day != null && year != null) {
        return '${twoDigits(month)}-${twoDigits(day)}-$year';
      }
    }

    final yearFirst = RegExp(
      r'^(\d{4})[/-](\d{1,2})[/-](\d{1,2})$',
    ).firstMatch(value);
    if (yearFirst != null) {
      final year = int.tryParse(yearFirst.group(1)!);
      final month = int.tryParse(yearFirst.group(2)!);
      final day = int.tryParse(yearFirst.group(3)!);
      if (month != null && day != null && year != null) {
        return '${twoDigits(month)}-${twoDigits(day)}-$year';
      }
    }

    return value.replaceAll('/', '-');
  }

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Column(
        children: bulletins.map((bulletin) {
          final viewButtonColor = Colors.blue.shade700;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300, width: 1),
              borderRadius: BorderRadius.circular(5),
            ),
            child: InkWell(
              onTap: () => _openBulletinDetail(context, bulletin),
              borderRadius: BorderRadius.circular(5),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: bulletin.type == 'SB'
                                ? Colors.blue.shade50
                                : Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            bulletin.type,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: bulletin.type == 'SB'
                                  ? Colors.blue.shade700
                                  : Colors.orange.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bulletin.title,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: viewButtonColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            appText(context, 'View'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: Colors.grey.shade200),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildInfoColumn(
                            'Issue Date',
                            _formatIssueDate(bulletin.issueDate),
                            FaIcon(
                              FontAwesomeIcons.calendarDay,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _buildInfoColumn(
                            'Number',
                            bulletin.number,
                            FaIcon(
                              FontAwesomeIcons.hashtag,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _buildInfoColumn(
                            'Revised',
                            bulletin.revised,
                            FaIcon(
                              FontAwesomeIcons.clockRotateLeft,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(5),
                topRight: Radius.circular(5),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    'ISSUE DATE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    'TITLE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    'TYPE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    'REVISED',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    'NUMBER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(
                  width: 80,
                  child: Text(
                    'VIEW',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          ...bulletins.asMap().entries.map((entry) {
            final index = entry.key;
            final bulletin = entry.value;
            final isEven = index % 2 == 0;

            return InkWell(
              onTap: () => _openBulletinDetail(context, bulletin),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: isEven ? Colors.white : Colors.grey.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        _formatIssueDate(bulletin.issueDate),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Text(
                        bulletin.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: bulletin.type == 'SB'
                              ? Colors.blue.shade50
                              : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          bulletin.type,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: bulletin.type == 'SB'
                                ? Colors.blue.shade700
                                : Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Text(
                        bulletin.revised,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Text(
                        bulletin.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade700,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            appText(context, 'View'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, Widget icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            icon,
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _BulletinLoadingShimmer extends StatefulWidget {
  final bool isMobile;

  const _BulletinLoadingShimmer({required this.isMobile});

  @override
  State<_BulletinLoadingShimmer> createState() =>
      _BulletinLoadingShimmerState();
}

class _BulletinLoadingShimmerState extends State<_BulletinLoadingShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _bar({double? width, required double height}) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final base = Colors.grey.shade300;
        final glow = Colors.grey.shade100;
        final phase = 1 - (t - 0.5).abs() * 2;
        final color = Color.lerp(base, glow, phase.clamp(0, 1))!;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
          ),
        );
      },
    );
  }

  Widget _mobileCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _bar(width: 42, height: 18),
              const SizedBox(width: 8),
              Expanded(child: _bar(height: 16)),
            ],
          ),
          const SizedBox(height: 12),
          _bar(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _bar(height: 14)),
              const SizedBox(width: 8),
              Expanded(child: _bar(height: 14)),
              const SizedBox(width: 8),
              Expanded(child: _bar(height: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _desktopTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(5),
                topRight: Radius.circular(5),
              ),
            ),
            child: Row(
              children: [
                _bar(width: 20, height: 14),
                const SizedBox(width: 14),
                _bar(width: 90, height: 14),
                const SizedBox(width: 16),
                Expanded(child: _bar(height: 14)),
                const SizedBox(width: 16),
                _bar(width: 70, height: 14),
                const SizedBox(width: 16),
                _bar(width: 90, height: 14),
                const SizedBox(width: 16),
                _bar(width: 80, height: 14),
              ],
            ),
          ),
          ...List.generate(6, (index) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: index.isEven ? Colors.white : Colors.grey.shade50,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                children: [
                  _bar(width: 20, height: 18),
                  const SizedBox(width: 14),
                  _bar(width: 90, height: 14),
                  const SizedBox(width: 16),
                  Expanded(child: _bar(height: 14)),
                  const SizedBox(width: 16),
                  _bar(width: 70, height: 24),
                  const SizedBox(width: 16),
                  _bar(width: 90, height: 14),
                  const SizedBox(width: 16),
                  _bar(width: 80, height: 14),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.isMobile
        ? Column(children: List.generate(10, (_) => _mobileCard()))
        : _desktopTable();
  }
}

// Search and Filter Dialog
class SearchFilterDialog extends StatefulWidget {
  final TextEditingController titleController;
  final TextEditingController textController;
  final TextEditingController numberController;
  final TextEditingController engineIdController;
  final TextEditingController typeCodeController;
  final TextEditingController subjectAreaController;
  final String selectedManufacturer;
  final String selectedCastingType;
  final String selectedBulletinType;
  final String selectedRevised;
  final List<String> castingTypeItems;
  final Map<String, String> castingTypeLabels;
  final String selectedLanguageId;
  final Function(String?) onManufacturerChanged;
  final Function(String?) onCastingTypeChanged;
  final Function(String?) onBulletinTypeChanged;
  final Function(String?) onRevisedChanged;
  final Function(String?) onLanguageIdChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onClearFilter;
  final VoidCallback onSearch;

  const SearchFilterDialog({
    super.key,
    required this.titleController,
    required this.textController,
    required this.numberController,
    required this.engineIdController,
    required this.typeCodeController,
    required this.subjectAreaController,
    required this.selectedManufacturer,
    required this.selectedCastingType,
    required this.selectedBulletinType,
    required this.selectedRevised,
    required this.castingTypeItems,
    required this.castingTypeLabels,
    required this.selectedLanguageId,
    required this.onManufacturerChanged,
    required this.onCastingTypeChanged,
    required this.onBulletinTypeChanged,
    required this.onRevisedChanged,
    required this.onLanguageIdChanged,
    required this.onClearSearch,
    required this.onClearFilter,
    required this.onSearch,
  });

  @override
  State<SearchFilterDialog> createState() => _SearchFilterDialogState();
}

class _SearchFilterDialogState extends State<SearchFilterDialog>
    with SingleTickerProviderStateMixin {
  late String _localSelectedManufacturer;
  late String _localSelectedCastingType;
  late String _localSelectedBulletinType;
  late String _localSelectedRevised;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _localSelectedManufacturer = widget.selectedManufacturer;
    _localSelectedCastingType = widget.selectedCastingType;
    _localSelectedBulletinType = widget.selectedBulletinType;
    _localSelectedRevised = widget.selectedRevised;
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildSearchTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildLabel(appText(context, 'Bulletins by Manufacturer')),
            const SizedBox(height: 8),
            _buildDropdown(
              value: _localSelectedManufacturer,
              items: [
                'ALL',
                'BUDA',
                'CASE',
                'CHRYSLER',
                'CONTINENTAL',
                'CUMMINS',
                'DETROIT DIESEL',
              ],
              onChanged: (value) {
                setState(() {
                  _localSelectedManufacturer = value!;
                });
                widget.onManufacturerChanged(value);
              },
            ),
            const SizedBox(height: 16),
            _buildLabel(appText(context, 'Bulletin Title')),
            const SizedBox(height: 8),
            _buildTextField(widget.titleController),
            const SizedBox(height: 16),
            _buildLabel(appText(context, 'Bulletin Text')),
            const SizedBox(height: 8),
            _buildTextField(widget.textController),
            const SizedBox(height: 16),
            _buildLabel(appText(context, 'Bulletin Number')),
            const SizedBox(height: 8),
            _buildTextField(widget.numberController),
            const SizedBox(height: 4),
            Text(
              appText(context, 'Just enter the bulletin number only.'),
              style: TextStyle(fontSize: 12, color: Colors.red.shade700),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      widget.titleController.clear();
                      widget.textController.clear();
                      widget.numberController.clear();
                      _localSelectedManufacturer = 'ALL';
                      widget.engineIdController.clear();
                      widget.typeCodeController.clear();
                      widget.subjectAreaController.clear();
                    });
                    widget.onClearSearch();
                  },
                  child: Text(
                    appText(context, 'Clear Search'),
                    style: TextStyle(color: Colors.blue.shade700),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: widget.onSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryButton,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  child: Text(appText(context, 'Search')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildLabel('Casting type'),
            const SizedBox(height: 8),
            _buildDropdown(
              value: _localSelectedCastingType,
              items: widget.castingTypeItems,
              displayLabels: widget.castingTypeLabels,
              onChanged: (value) {
                setState(() {
                  _localSelectedCastingType = value!;
                });
                widget.onCastingTypeChanged(value);
              },
            ),
            const SizedBox(height: 16),
            _buildLabel(appText(context, 'Bulletin Type')),
            const SizedBox(height: 8),
            _buildDropdown(
              value: _localSelectedBulletinType,
              items: ['ALL', 'SB', 'TB'],
              onChanged: (value) {
                setState(() {
                  _localSelectedBulletinType = value!;
                });
                widget.onBulletinTypeChanged(value);
              },
            ),
            const SizedBox(height: 16),
            _buildLabel(appText(context, 'Revised')),
            const SizedBox(height: 8),
            _buildDropdown(
              value: _localSelectedRevised,
              items: const ['ALL', 'R', 'S'],
              onChanged: (value) {
                setState(() {
                  _localSelectedRevised = value!;
                });
                widget.onRevisedChanged(value);
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _localSelectedCastingType = '*';
                      _localSelectedBulletinType = 'ALL';
                      _localSelectedRevised = 'ALL';
                    });
                    widget.onClearFilter();
                  },
                  child: Text(
                    appText(context, 'Clear Filter'),
                    style: TextStyle(color: Colors.blue.shade700),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: widget.onSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryButton,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  child: Text(appText(context, 'Search')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(5),
              topRight: Radius.circular(5),
            ),
          ),
          child: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0063a5),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5),
                    topRight: Radius.circular(5),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    TabBar(
                      controller: _tabController,
                      indicatorColor: Colors.white,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white70,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      tabs: [
                        Tab(text: appText(context, 'Search')),
                        Tab(text: appText(context, 'Filter')),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildSearchTab(),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: _buildFilterTab(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Color(0xFF0063a5), width: 1),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    Map<String, String>? displayLabels,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(displayLabels?[item] ?? item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// Bulletin Detail Screen with Tab Layout
class BulletinDetailScreen extends StatefulWidget {
  final Bulletin bulletin;

  const BulletinDetailScreen({super.key, required this.bulletin});

  @override
  State<BulletinDetailScreen> createState() => _BulletinDetailScreenState();
}

class _BulletinDetailScreenState extends State<BulletinDetailScreen> {
  late final Future<BulletinDetailsData?> _detailsFuture;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    _detailsFuture = AppServices.bulletinRepository.fetchBulletinDetails(
      widget.bulletin.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: Color(0xFF0063a5),
          foregroundColor: Colors.white,
          elevation: 0,
          title: Text(
            '${appText(context, 'Bulletin #')}${widget.bulletin.number}',
          ),
          actions: [
            // IconButton(
            //   icon: const Icon(Icons.print_outlined),
            //   onPressed: _isPrinting ? null : _handlePrint,
            //   tooltip: 'Print',
            // ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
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
            tabs: const [
              Tab(text: 'Technical Bulletin'),
              Tab(text: 'Related Diagrams'),
            ],
          ),
        ),
        body: FutureBuilder<BulletinDetailsData?>(
          future: _detailsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'Unable to load bulletin details.',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ),
              );
            }
            final details = snapshot.data;
            return TabBarView(
              children: [
                BulletinDetailTab(details: details),
                BulletinDiagramsTab(graphics: details?.graphics),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _handlePrint() async {
    setState(() {
      _isPrinting = true;
    });
    try {
      final uri = await AppServices.bulletinRepository.fetchBulletinPrintUrl(
        widget.bulletin.id,
      );
      if (uri == null) {
        _showSnackBar('Unable to generate print URL.');
        return;
      }
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _showSnackBar('Unable to open print URL.');
      }
    } catch (_) {
      _showSnackBar('Unable to generate print URL.');
    } finally {
      if (mounted) {
        setState(() {
          _isPrinting = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class BulletinDetailTab extends StatelessWidget {
  final BulletinDetailsData? details;

  const BulletinDetailTab({super.key, this.details});

  String _stripHtml(String input) {
    return input
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'&nbsp;'), ' ')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final detail = details?.detail?.isNotEmpty == true
        ? details!.detail!.first
        : null;
    if (detail == null) {
      return Center(
        child: Text(appText(context, 'No bulletin details available.')),
      );
    }
    final title = detail.title ?? '';
    final rawText = detail.bullText ?? '';
    final content = detail.isHtml == true
        ? _stripHtml(rawText)
        : rawText.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _InfoChip(label: 'Type', value: detail.type ?? '—'),
              _InfoChip(
                label: 'Number',
                value: detail.number?.toString() ?? '—',
              ),
              _InfoChip(
                label: appText(context, 'Revised'),
                value: detail.revised ?? '—',
              ),

              _InfoChip(
                label: 'Issued',
                value: detail.issuedDate?.split('T').first ?? '—',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content.isEmpty ? 'No bulletin content available.' : content,
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          if (detail.bulletinDocFile?.trim().isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                'Attachment: ${detail.bulletinDocFile}',
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
            ),
        ],
      ),
    );
  }
}

// Diagrams Grid Tab
class BulletinDiagramsTab extends StatelessWidget {
  final List<BulletinGraphic>? graphics;

  const BulletinDiagramsTab({super.key, this.graphics});

  String? _resolveImageUrl(String? image) {
    if (image == null || image.trim().isEmpty) return null;
    final trimmed = image.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return '${AppConfig.apiBaseUrl}/$trimmed';
  }

  void _showImageDialog(BuildContext context, String imagePath, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.network(
                    imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: FaIcon(
                        FontAwesomeIcons.circleExclamation,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.xmark,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      'Diagram ${index + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = graphics ?? const [];
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              FontAwesomeIcons.fileImage,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              appText(context, 'No diagrams available.'),
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      color: Color(0xFFF5F5F5),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
            crossAxisSpacing: 12.0,
            mainAxisSpacing: 12.0,
            childAspectRatio: 1,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final graphic = items[index];
            final imageUrl = _resolveImageUrl(graphic.image);
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.grey.shade300, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: InkWell(
                onTap: imageUrl == null
                    ? null
                    : () => _showImageDialog(context, imageUrl, index),
                borderRadius: BorderRadius.circular(5),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(5),
                          topRight: Radius.circular(5),
                        ),
                        child: imageUrl == null
                            ? Center(
                                child: FaIcon(
                                  FontAwesomeIcons.fileImage,
                                  color: Colors.grey.shade400,
                                  size: 48,
                                ),
                              )
                            : Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Center(
                                      child: FaIcon(
                                        FontAwesomeIcons.fileImage,
                                        color: Colors.grey.shade400,
                                        size: 48,
                                      ),
                                    ),
                              ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(5),
                          bottomRight: Radius.circular(5),
                        ),
                      ),
                      child: Row(
                        children: [
                          FaIcon(
                            FontAwesomeIcons.fileImage,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              graphic.title?.trim().isNotEmpty == true
                                  ? graphic.title!
                                  : 'Diagram ${index + 1}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}
