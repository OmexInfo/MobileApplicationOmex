import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/engine/engine_details_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/routes/route_args.dart';
import 'package:prosis_pro/theme/app_theme.dart';
import 'package:prosis_pro/ui/engine_spec/spec_item_mobile.dart';
import 'package:url_launcher/url_launcher.dart';

import 'engine_spec_screen.dart';

// --- Global Constants ---
const Color primaryColor = AppTheme.primaryBlue;
const Color backgroundColor = Colors.white;
const Color cardColor = Colors.white;
const Color errorColor = Color(0xFFC62828);
const Color tabBgColor = Color(0x59FFFFFF);

// --- MAIN SCREEN ---
class EngineSpecDetailsScreen extends StatefulWidget {
  final EngineSpecDetailsArgs args;

  const EngineSpecDetailsScreen({super.key, required this.args});

  @override
  State<EngineSpecDetailsScreen> createState() =>
      _EngineSpecDetailsScreenState();
}

class _EngineSpecDetailsScreenState extends State<EngineSpecDetailsScreen> {
  late final Future<EngineDetailsData?> _detailsFuture;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    _detailsFuture = AppServices.engineRepository.fetchEngineDetails(
      widget.args.engineId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.args.title?.trim().isNotEmpty == true
        ? widget.args.title!
        : appText(context, 'Engine Spec Details');
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: primaryColor,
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
            title,
            style: const TextStyle(
              color: cardColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          iconTheme: const IconThemeData(color: cardColor),
          actions: [
            // IconButton(
            //   icon: const Icon(Icons.print_outlined),
            //   onPressed: _isPrinting ? null : _handlePrint,
            //   tooltip: 'Print',
            // ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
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
            indicatorWeight: 3.0,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
            tabs: [
              Tab(text: appText(context, 'Engine Spec')),
              Tab(text: appText(context, 'Diagrams')),
              Tab(text: appText(context, 'Casting Numbers')),
              Tab(text: appText(context, 'Parts & Supp.')),
            ],
          ),
        ),
        body: FutureBuilder<EngineDetailsData?>(
          future: _detailsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF1976D2)),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    appText(context, 'Unable to load engine details.'),
                    style: TextStyle(color: errorColor, fontSize: 16),
                  ),
                ),
              );
            }
            final details = snapshot.data;
            return TabBarView(
              children: [
                EngineSpecTab(details: details),
                DiagramsTab(graphics: details?.graphics),
                CastingNumbersTab(castings: details?.castings),
                PartsAndSupplementsTab(parts: details?.parts),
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
      final uri = await AppServices.engineRepository.fetchEnginePrintUrl(
        widget.args.engineId,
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

// --- DIAGRAMS TAB ---
class DiagramsTab extends StatelessWidget {
  final List<EngineDetailsGraphic>? graphics;

  const DiagramsTab({super.key, this.graphics});

  static const int _diagramGridColumns = 3;
  static const double _diagramGridSpacing = 8;
  static const double _diagramGridPaddingH = 10;

  String? _resolveImageUrl(String? image) {
    if (image == null || image.trim().isEmpty) return null;
    return AppConfig.resolveEngineDiagramImageUrl(image.trim());
  }

  /// Groups diagrams by category (case-insensitive). Same category → one section, all images listed.
  List<({String displayName, List<EngineDetailsGraphic> diagrams})>
  _groupedDiagramSections(
    BuildContext context,
    List<EngineDetailsGraphic> items,
  ) {
    final otherLabel = appText(context, 'Diagram');
    final byKey = <String, List<EngineDetailsGraphic>>{};
    final displayNameForKey = <String, String>{};

    for (final d in items) {
      final cat = d.category?.trim();
      late final String groupKey;
      late final String displayName;

      if (cat != null && cat.isNotEmpty) {
        groupKey = cat.toLowerCase();
        displayName = cat;
      } else {
        final t = d.title?.trim();
        if (t != null && t.isNotEmpty) {
          groupKey = 'title:${t.toLowerCase()}';
          displayName = t;
        } else {
          groupKey = '__other__';
          displayName = otherLabel;
        }
      }

      byKey.putIfAbsent(groupKey, () => <EngineDetailsGraphic>[]);
      displayNameForKey.putIfAbsent(groupKey, () => displayName);
      byKey[groupKey]!.add(d);
    }

    return [
      for (final e in byKey.entries)
        (displayName: displayNameForKey[e.key]!, diagrams: e.value),
    ];
  }

  void _showImagePreview(
    BuildContext context, {
    required String imageUrl,
    required String title,
    required int index,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      builder: (ctx) {
        final maxW = MediaQuery.sizeOf(ctx).width - 16;
        final maxH = MediaQuery.sizeOf(ctx).height * 0.88;
        final caption = title.trim().isEmpty
            ? '${appText(ctx, 'Diagram')} ${index + 1}'
            : title.trim();
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxW,
                      maxHeight: maxH,
                    ),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const FaIcon(
                            FontAwesomeIcons.fileImage,
                            color: Colors.white54,
                            size: 72,
                          ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.xmark,
                    color: Colors.white,
                    size: 28,
                  ),
                  style: IconButton.styleFrom(backgroundColor: Colors.black45),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Center(
                      child: Container(
                        constraints: BoxConstraints(maxWidth: maxW - 24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          caption,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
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
            Image.asset('assets/images/engine_not_found.png', width: 250),
            const SizedBox(height: 16),
            Text(
              appText(context, 'No diagrams available'),
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      );
    }

    final sections = _groupedDiagramSections(context, items);

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: sections.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, sectionIndex) {
        final section = sections[sectionIndex];
        final displayName = section.displayName;
        final diagrams = section.diagrams;
        final imageCount = diagrams.length;

        final imageGrid = LayoutBuilder(
          builder: (context, constraints) {
            final innerW = constraints.maxWidth - _diagramGridPaddingH * 2;
            final gaps = _diagramGridSpacing * (_diagramGridColumns - 1);
            final rawCell = (innerW - gaps) / _diagramGridColumns;
            final cellSize = rawCell.isFinite && rawCell > 0 ? rawCell : 96.0;

            return Padding(
              padding: const EdgeInsets.fromLTRB(
                _diagramGridPaddingH,
                8,
                _diagramGridPaddingH,
                12,
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _diagramGridColumns,
                  mainAxisSpacing: _diagramGridSpacing,
                  crossAxisSpacing: _diagramGridSpacing,
                  mainAxisExtent: cellSize,
                ),
                itemCount: diagrams.length,
                itemBuilder: (context, i) {
                  final diagram = diagrams[i];
                  final imageUrl = _resolveImageUrl(diagram.image);
                  return Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: Colors.black.withOpacity(0.15),
                        width: 1,
                      ),
                    ),

                    child: Material(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(5),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: imageUrl == null
                            ? null
                            : () {
                                final caption = imageCount > 1
                                    ? '$displayName (${i + 1}/$imageCount)'
                                    : displayName;
                                _showImagePreview(
                                  context,
                                  imageUrl: imageUrl,
                                  title: caption,
                                  index: sectionIndex * 1000 + i,
                                );
                              },
                        child: imageUrl == null
                            ? Center(
                                child: FaIcon(
                                  FontAwesomeIcons.fileImage,
                                  size: cellSize * 0.35,
                                  color: Colors.grey.shade500,
                                ),
                              )
                            : Image.network(
                                imageUrl,
                                width: cellSize,
                                height: cellSize,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Center(
                                      child: FaIcon(
                                        FontAwesomeIcons.fileImage,
                                        size: cellSize * 0.35,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                              ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                    height: 1.4,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              imageGrid,
            ],
          ),
        );
      },
    );
  }
}

/// Shows tune-related metrics from [EngineDetailsHistory] when the API returns them.
class _HistoryEngineMetricsCard extends StatelessWidget {
  final EngineDetailsHistory? history;

  const _HistoryEngineMetricsCard({this.history});

  @override
  Widget build(BuildContext context) {
    final h = history;
    if (h == null) return const SizedBox.shrink();

    final rows = <(String labelKey, String value)>[];
    void add(String labelKey, String? raw) {
      final v = raw?.trim();
      if (v != null && v.isNotEmpty) {
        rows.add((labelKey, v));
      }
    }

    add('Firing Order', h.fireOrd);
    add('Compression Ratio', h.compression);
    add('Stroke', h.stroke);
    add('Cylinder bore', h.cylBore);
    add('Camshaft', h.camshaft);
    add('Valve adjustment', h.valvesAdjustment);
    add('Valves / cylinder', h.valvesCylinder);

    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i += 2)
              Padding(
                padding: EdgeInsets.only(bottom: i + 2 < rows.length ? 5 : 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var j = 0; j < 2 && i + j < rows.length; j++) ...[
                      if (j > 0) const SizedBox(width: 8),
                      Expanded(
                        child: SpecItemMobile(
                          rows[i + j].$1,
                          rows[i + j].$2,
                          allowWrap: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _historyCommentText(EngineDetailsData? details) {
  final h = details?.history?.isNotEmpty == true
      ? details!.history!.first
      : null;
  return (h?.comment ?? '').trim();
}

// --- ENGINE SPEC TAB ---
class EngineSpecTab extends StatelessWidget {
  final EngineDetailsData? details;

  EngineSpecTab({super.key, this.details});

  EngineSpec _resolveEngine() {
    final history = details?.history?.isNotEmpty == true
        ? details!.history!.first
        : null;
    if (history == null) {
      return EngineSpec(
        id: 1,
        make: '',
        model: '',
        year: '',
        vin: '',
        liter: '',
        cid: '',
        engineCode: '',
        cyl: '',
        fuelType: '',
        note: '',
        intfr: '',
        isFavorite: false,
      );
    }
    final fuelText = () {
      final raw = (history.fuel ?? '').trim().toLowerCase();
      if (raw == '1') return 'Diesel';
      if (raw == '2') return 'Gasoline';
      return history.fuel ?? '';
    }();
    return EngineSpec(
      id: details?.engineId ?? 0,
      make: history.make ?? '',
      model: history.model ?? '',
      year: history.year ?? '',
      vin: history.vinCode ?? '',
      liter: history.liter?.toString() ?? '',
      cid: history.cid?.toString() ?? '',
      engineCode: history.engineModelNumber ?? '',
      cyl: history.cylinder ?? '',
      fuelType: fuelText,
      note: history.comment ?? '',
      intfr: history.interference ?? '',
      isFavorite: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Engine Card Header
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: EngineCardMobile(
              engine: _resolveEngine(),
              onFavoriteToggle: () {},
              icOnTap: false,
              showNote: false,
            ),
          ),
          _HistoryEngineMetricsCard(
            history: details?.history?.isNotEmpty == true
                ? details!.history!.first
                : null,
          ),
          if (_historyCommentText(details).isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${appText(context, 'Note')}:  ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _historyCommentText(details),
                        style: TextStyle(
                          fontSize: 10,
                          color: primaryColor,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              appText(context, 'Component Details'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 8),

          ComponentDetailTabs(details: details),
        ],
      ),
    );
  }
}

// --- COMPONENT DETAIL TABS ---
class ComponentDetailTabs extends StatelessWidget {
  final EngineDetailsData? details;

  const ComponentDetailTabs({super.key, this.details});

  @override
  Widget build(BuildContext context) {
    final sections = _buildSections();
    final tabs = sections.map((s) => s.$1).toList();
    String localizedSectionTitle(String title) => appText(context, title);

    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Container(
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
              ),
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicator: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(5),
                  ),
                  border: const Border(
                    bottom: BorderSide(color: Color(0xFF82B1FF), width: 3.0),
                  ),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 0,
                ),
                tabs: tabs
                    .map(
                      (title) =>
                          Tab(text: localizedSectionTitle(title).toUpperCase()),
                    )
                    .toList(),
              ),
            ),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: TabBarView(
              children: sections.map((section) {
                if (section.$1 == 'Cylinder Head') {
                  final castingMap = section.$2.isNotEmpty
                      ? section.$2.first
                      : null;
                  return CylinderHeadContent(castingData: castingMap);
                }
                if (section.$1 == 'Cylinder Block') {
                  final blockMap = section.$2.isNotEmpty
                      ? section.$2.first
                      : null;
                  return CylinderBlockContent(blockData: blockMap);
                }
                if (section.$1 == 'Crankshaft') {
                  final crankMap = section.$2.isNotEmpty
                      ? section.$2.first
                      : null;
                  return CrankshaftContent(crankData: crankMap);
                }
                if (section.$1 == 'Connecting Rod') {
                  final rodMap = section.$2.isNotEmpty
                      ? section.$2.first
                      : null;
                  return ConnectingRodContent(rodData: rodMap);
                }
                if (section.$1 == 'Camshaft') {
                  final camMap = section.$2.isNotEmpty
                      ? section.$2.first
                      : null;
                  return CamshaftContent(camData: camMap);
                }
                if (section.$1 == 'Torque/Tune-Up') {
                  final torqueMap = section.$2.isNotEmpty
                      ? section.$2.first
                      : null;
                  final tuneUpMap = section.$2.length > 1
                      ? section.$2[1]
                      : null;
                  return TorqueTuneUpContent(
                    torqueData: torqueMap,
                    tuneUpData: tuneUpMap,
                  );
                }
                if (section.$1 == 'Notes') {
                  return NotesContent(maps: section.$2);
                }
                return _buildRawMapList(context, section.$2, section.$1);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  List<(String, List<Map<String, dynamic>>)> _buildSections() {
    final d = details;
    return [
      ('Cylinder Head', [...?d?.head?.map((e) => e.raw)]),
      ('Cylinder Block', [...?d?.block?.map((e) => e.raw)]),
      ('Crankshaft', [...?d?.crank?.map((e) => e.raw)]),
      ('Connecting Rod', [...?d?.cRod?.map((e) => e.raw)]),
      ('Camshaft', [...?d?.cam?.map((e) => e.raw)]),
      (
        'Torque/Tune-Up',
        [...?d?.torque?.map((e) => e.raw), ...?d?.tuneUp?.map((e) => e.raw)],
      ),
      ('Procedures (0)', const <Map<String, dynamic>>[]),
      ('Notes', [...?d?.note]),

      // ('History', _historyMaps(d?.history)),
      // ('Graphics', _graphicMaps(d?.graphics)),
      // ('Parts', _partsMaps(d?.parts)),
      // ('Castings', _castingsMaps(d?.castings)),
      // ('Bulletin Summary', [...?d?.bulletinSummary]),
      // ('Articles', _articleMaps(d?.articles)),
      // ('Sponsor', _sponsorMaps(d?.sponsor)),
      // ('Favorite', _favoriteMaps(d?.favorite)),
    ];
  }

  Widget _buildRawMapList(
    BuildContext context,
    List<Map<String, dynamic>> maps,
    String title,
  ) {
    final nonEmpty = maps
        .map(
          (m) => Map<String, dynamic>.fromEntries(
            m.entries.where(
              (e) => e.value != null && e.value.toString().trim().isNotEmpty,
            ),
          ),
        )
        .where((m) => m.isNotEmpty)
        .toList();
    if (nonEmpty.isEmpty) return _buildEmptyContent(context, title);
    return Container(
      color: Colors.white,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemBuilder: (context, index) {
          final rows = nonEmpty[index].entries.toList();
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Column(
              children: rows
                  .map(
                    (row) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              appText(context, row.key),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 6,
                            child: Text(
                              row.value.toString(),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
        },
        itemCount: nonEmpty.length,
      ),
    );
  }

  List<Map<String, dynamic>> _historyMaps(List<EngineDetailsHistory>? items) =>
      [
        for (final h in items ?? const <EngineDetailsHistory>[])
          {
            'fromYear': h.fromYear,
            'toYear': h.toYear,
            'liter': h.liter,
            'cid': h.cid,
            'vinCode': h.vinCode,
            'engineModelNumber': h.engineModelNumber,
            'year': h.year,
            'cylinder': h.cylinder,
            'valvesCylinder': h.valvesCylinder,
            'fireOrd': h.fireOrd,
            'compression': h.compression,
            'stroke': h.stroke,
            'cylBore': h.cylBore,
            'camshaft': h.camshaft,
            'valvesAdjustment': h.valvesAdjustment,
            'division': h.division,
            'comment': h.comment,
            'model': h.model,
            'make': h.make,
            'interference': h.interference,
            'fuel': h.fuel,
            'eDate': h.eDate,
            'uDate': h.uDate,
            'engineRecordId': h.engineRecordId,
            'engArea': h.engArea,
            'esNumber': h.esNumber,
          },
      ];

  List<Map<String, dynamic>> _graphicMaps(List<EngineDetailsGraphic>? items) =>
      [
        for (final g in items ?? const <EngineDetailsGraphic>[])
          {
            'image': g.image,
            'title': g.title,
            'description': g.description,
            'graphicId': g.graphicId,
            'engineId': g.engineId,
            'subject': g.subject,
            'createdBy': g.createdBy,
            'fileSize': g.fileSize,
            'category': g.category,
            'categoryId': g.categoryId,
            'sort': g.sort,
            'subCategoryId': g.subCategoryId,
            'informationId': g.informationId,
          },
      ];

  List<Map<String, dynamic>> _partsMaps(List<EngineDetailsPart>? items) => [
    for (final p in items ?? const <EngineDetailsPart>[])
      {
        'partNumber': p.partNumber,
        'vendor': p.vendor,
        'description': p.description,
        'size': p.size,
        'quantity': p.quantity,
        'notes': p.notes,
      },
  ];

  List<Map<String, dynamic>> _castingsMaps(List<EngineDetailsCasting>? items) =>
      [
        for (final c in items ?? const <EngineDetailsCasting>[])
          {
            'description': c.description,
            'engineId': c.engineId,
            'counter': c.counter,
            'type': c.type,
            'number': c.number,
            'vinCode': c.vinCode,
            'year': c.year,
            'comment': c.comment,
            'supplement': c.supplement,
            'imagePath': c.imagePath,
            'imageName': c.imageName,
            'counter1': c.counter1,
            'createdBy': c.createdBy,
            'status': c.status,
          },
      ];

  List<Map<String, dynamic>> _articleMaps(List<EngineDetailsArticles>? items) =>
      [
        for (final a in items ?? const <EngineDetailsArticles>[])
          {'articlesCount': a.articlesCount},
      ];

  List<Map<String, dynamic>> _sponsorMaps(List<EngineDetailsSponsor>? items) =>
      [
        for (final s in items ?? const <EngineDetailsSponsor>[])
          {
            'sponsoredId': s.sponsoredId,
            'sponsorName': s.sponsorName,
            'image': s.image,
            'redirectUrl': s.redirectUrl,
            'esmId': s.esmId,
            'engineId': s.engineId,
            'blnDeleted': s.blnDeleted,
            'dtCreated': s.dtCreated,
            'dtModified': s.dtModified,
            'dtDeleted': s.dtDeleted,
          },
      ];

  List<Map<String, dynamic>> _favoriteMaps(
    List<EngineDetailsFavorite>? items,
  ) => [
    for (final f in items ?? const <EngineDetailsFavorite>[])
      {'totalCount': f.totalCount},
  ];

  Widget _buildEmptyContent(BuildContext context, String title) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Text(
          '${appText(context, 'No data available for')} ${appText(context, title)}',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ),
    );
  }
}

/// Notes tab: same DESCRIPTION / SPECIFICATIONS table chrome as other component sections.
class NotesContent extends StatelessWidget {
  final List<Map<String, dynamic>> maps;

  const NotesContent({super.key, required this.maps});

  static String _breakLongTokens(String text) {
    // Prevent RenderFlex overflow when backend sends long unbroken tokens.
    return text.replaceAllMapped(RegExp(r'([^\s-]{20,})'), (match) {
      final token = match.group(0)!;
      return token.split('').join('\u200B');
    });
  }

  Widget _cell(
    BuildContext context,
    String text, {
    bool isHeader = false,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          _breakLongTokens(appText(context, text)),
          softWrap: true,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nonEmpty = maps
        .map(
          (m) => Map<String, dynamic>.fromEntries(
            m.entries.where(
              (e) => e.value != null && e.value.toString().trim().isNotEmpty,
            ),
          ),
        )
        .where((m) => m.isNotEmpty)
        .toList();

    if (nonEmpty.isEmpty) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Text(
            appText(context, 'No data available for Notes'),
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ),
      );
    }

    // TabBarView gives a fixed height; scroll here instead of shrink-wrapping
    // (Column + shrinkWrap + NeverScrollableScrollPhysics caused vertical overflow).
    return Container(
      color: Colors.white,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 75, 12, 12),
        itemCount: nonEmpty.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final map = nonEmpty[index];
          final rows = map.entries.toList();
          return Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  color: primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Text(
                    nonEmpty.length > 1
                        ? '${appText(context, 'NOTES')} (${index + 1})'
                        : appText(context, 'NOTES'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                Container(
                  color: Colors.grey.shade200,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _cell(
                        context,
                        appText(context, 'DESCRIPTION'),
                        isHeader: true,
                        flex: 3,
                      ),
                      _cell(
                        context,
                        appText(context, 'SPECIFICATIONS'),
                        isHeader: true,
                        flex: 5,
                      ),
                    ],
                  ),
                ),
                ...rows.map(
                  (row) => Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cell(context, appText(context, row.key), flex: 3),
                        _cell(context, row.value.toString(), flex: 5),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ProceduresContent extends StatelessWidget {
  const ProceduresContent({super.key});

  @override
  Widget build(BuildContext context) {
    final procedures = [
      {'title': 'General Overhaul', 'image': 'assets/images/pdf.png'},
      {'title': 'Cylinder Head', 'image': 'assets/images/pdf.png'},
      {'title': 'Timing Belt', 'image': 'assets/images/pdf.png'},
      {'title': 'Engine Removal', 'image': 'assets/images/pdf.png'},
      {'title': 'Installation', 'image': 'assets/images/pdf.png'},
    ];

    return Container(
      color: Colors.white,
      child: ListView.builder(
        padding: const EdgeInsets.all(10.0),
        itemCount: procedures.length,
        itemBuilder: (context, index) {
          final item = procedures[index];
          return Container(
            margin: EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: Colors.grey, width: 1),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 0,
              ),
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Image.asset(item['image']!, width: 25, height: 25)],
              ),
              title: Text(
                item['title']!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
              trailing: const FaIcon(
                FontAwesomeIcons.angleRight,
                size: 16,
                color: Colors.grey,
              ),
              onTap: () {},
            ),
          );
        },
      ),
    );
  }
}

// --- CYLINDER HEAD CONTENT ---
class CylinderHeadContent extends StatefulWidget {
  final Map<String, dynamic>? castingData;

  const CylinderHeadContent({super.key, this.castingData});

  @override
  State<CylinderHeadContent> createState() => _CylinderHeadContentState();
}

class _CylinderHeadContentState extends State<CylinderHeadContent> {
  static const List<MapEntry<String, String>> _castingStaticFields = [
    MapEntry('Newthik', 'NEW Thickness/Measured At'),
    MapEntry('Minthik', 'Minimum Thickness'),
    MapEntry('Warp', 'Warp Spec.'),
    MapEntry('Chamber', 'Chamber Volume (cc)'),
    MapEntry('SurFinish', 'Surface Finish'),
    MapEntry('Cambore', 'OHC Camshaft Bore Diameter'),
    MapEntry('InjectorProt', 'Injector Tip Protrusion'),
    MapEntry('LftBore', 'Lifter Bore Diameter'),
    MapEntry('Comment', 'Comments'),
  ];
  static const List<MapEntry<String, String>> _valveStaticFields = [
    MapEntry('InstStemHeight', 'Installed Stem Height'),
    MapEntry('StemDia', 'Stem Diameter'),
    MapEntry('ValveLen', 'Total Length'),
    MapEntry('HeadDia', 'Head Diameter'),
    MapEntry('ValveAngle', 'Angle'),
    MapEntry('Margin', 'Margin'),
    MapEntry('ValveRec', 'Recession'),
  ];
  static const List<MapEntry<String, String>> _valveGuideFields = [
    MapEntry('GuideHeight', 'Guide Height'),
    MapEntry('GuideClear', 'Guide Clearance'),
    MapEntry('guideod', 'Guide OD'),
    MapEntry('SealType', 'Valve seal Type'),
  ];
  static const List<MapEntry<String, String>> _valveSeatFields = [
    MapEntry('SeatWidth', 'Seat Width'),
    MapEntry('SeatAngle', 'Seat Angle'),
    MapEntry('SeatOD', 'Seat Outside Diameter'),
    MapEntry('SeatID', 'Seat Inside Diameter'),
    MapEntry('SeatHeight', 'Seat Insert Height'),
    MapEntry('InsertBoreDia', 'Seat Insert Bore Diameter'),
    MapEntry('InsertBoreDepth', 'Seat Insert Bore Depth'),
  ];
  static const List<MapEntry<String, String>> _outerSpringFields = [
    MapEntry('SpringFreeLen', 'Free Length'),
    MapEntry('SpringInstHt', 'Installed Height'),
    MapEntry('SpringOpnTP', 'Open Test Pressure'),
    MapEntry('SpringClsTP', 'Close Test Pressure'),
  ];
  static const List<MapEntry<String, String>> _innerSpringFields = [
    MapEntry('InnerFreeLen', 'Free Length'),
    MapEntry('InnerInstHt', 'Installed Height'),
    MapEntry('InnerOpnTP', 'Open Test Pressure'),
    MapEntry('InnerClsTP', 'Close Test Pressure'),
  ];
  static const List<MapEntry<String, String>> _rockerShaftFields = [
    MapEntry('RockerShaftDia', 'Shaft Diameter'),
    MapEntry('RockerBoreDia', 'Bore Diameter'),
    MapEntry('RockerOilClear', 'Oil Clearance'),
    MapEntry('rockerarmratio', 'Rock Arm Ratio'),
  ];
  static const List<MapEntry<String, String>> _installationFields = [
    MapEntry('ItValveLash', 'Intake Valve Lash'),
    MapEntry('ExValveLash', 'Exhaust Valve Lash'),
    MapEntry('LashAdjMethod', 'Lash Adjustment Method'),
    MapEntry('Torque', 'Precup Torque Spec.'),
    MapEntry('CylinderHeadtTorque', 'Cylinder Head Torque'),
    MapEntry('CamshaftCapTorque', 'Camshaft Cap Torque'),
  ];

  int _selectedSubTab = 0;
  final List<String> _subTabs = [
    'Casting',
    'Valve',
    'Valve Spring',
    'Rocker Shaft',
    'Installation',
  ];
  String _selectedUnit = "inch";

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Sub-tabs with responsive layout
          Container(
            padding: EdgeInsets.all(isDesktop ? 16 : 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: isDesktop
                ? _buildDesktopControls()
                : _buildMobileControls(context),
          ),

          // Content Area - Changes based on selected sub-tab
          Expanded(child: _buildContentForSubTab(_selectedSubTab, isDesktop)),
        ],
      ),
    );
  }

  Widget _buildContentForSubTab(int index, bool isDesktop) {
    final castingData = widget.castingData ?? const <String, dynamic>{};
    String _valueForKey(String key) {
      final raw = castingData[key] ?? castingData[key.toLowerCase()];
      if (raw == null) return '—';
      final text = raw.toString().trim();
      return text.isEmpty ? '—' : text;
    }

    return ListView(
      padding: EdgeInsets.all(isDesktop ? 16 : 12),
      children: [
        if (index == 0) ...[
          // CASTING Content
          CollapsibleSection(
            title: appText(context, 'CASTING'),
            children: _castingStaticFields
                .map(
                  (field) => SpecRow(
                    label: field.value,
                    value: _valueForKey(field.key),
                  ),
                )
                .toList(),
          ),
        ] else if (index == 1) ...[
          // VALVE Content
          CollapsibleSection(
            title: appText(context, 'VALVE'),
            children: [_buildValveComparisonTable(castingData)],
          ),
        ] else if (index == 2) ...[
          // VALVE SPRING Content
          CollapsibleSection(
            title: appText(context, 'VALVE SPRING'),
            children: [_buildValveSpringComparisonTable(castingData)],
          ),
        ] else if (index == 3) ...[
          // ROCKER SHAFT Content
          CollapsibleSection(
            title: appText(context, 'ROCKER SHAFT'),
            children: [
              _buildDescriptionSpecTable(
                fields: _rockerShaftFields,
                data: castingData,
              ),
            ],
          ),
        ] else if (index == 4) ...[
          // INSTALLATION Content
          CollapsibleSection(
            title: appText(context, 'INSTALLATION PROCEDURES'),
            children: [
              _buildDescriptionSpecTable(
                fields: _installationFields,
                data: castingData,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildValveComparisonTable(Map<String, dynamic> data) {
    String _pick(List<String> keys) {
      for (final key in keys) {
        final raw = data[key] ?? data[key.toLowerCase()];
        if (raw == null) continue;
        final text = raw.toString().trim();
        if (text.isNotEmpty) return text;
      }
      return '—';
    }

    Widget _cell(
      String text, {
      bool isHeader = false,
      int flex = 1,
      TextAlign align = TextAlign.left,
    }) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            appText(context, text),
            textAlign: align,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      );
    }

    Widget _sectionHeader(String title) {
      return Container(
        color: Colors.grey.shade200,
        child: Row(
          children: [
            _cell(title, isHeader: true, flex: 3),
            _cell('INTAKE', isHeader: true, flex: 2),
            _cell('EXHAUST', isHeader: true, flex: 2),
          ],
        ),
      );
    }

    Widget _sectionRows(List<MapEntry<String, String>> fields) {
      return Column(
        children: fields.map((field) {
          final key = field.key;
          final intake = _pick(['It$key', 'Int$key', 'In$key', 'it$key']);
          final exhaust = _pick(['Ex$key', 'ex$key']);
          return Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                _cell(field.value, flex: 3),
                _cell(intake, flex: 2),
                _cell(exhaust, flex: 2),
              ],
            ),
          );
        }).toList(),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          _sectionHeader('VALVE INFORMATION'),
          _sectionRows(_valveStaticFields),
          _sectionHeader('VALVE GUIDE INFORMATION'),
          _sectionRows(_valveGuideFields),
          _sectionHeader('VALVE SEAT INFORMATION'),
          _sectionRows(_valveSeatFields),
        ],
      ),
    );
  }

  Widget _buildValveSpringComparisonTable(Map<String, dynamic> data) {
    String _pick(List<String> keys) {
      for (final key in keys) {
        final raw = data[key] ?? data[key.toLowerCase()];
        if (raw == null) continue;
        final text = raw.toString().trim();
        if (text.isNotEmpty) return text;
      }
      return '—';
    }

    Widget _cell(String text, {bool isHeader = false, int flex = 1}) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            appText(context, text),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      );
    }

    Widget _section(String title, List<MapEntry<String, String>> fields) {
      return Column(
        children: [
          Container(
            color: Colors.grey.shade200,
            child: Row(
              children: [
                _cell(title, isHeader: true, flex: 3),
                _cell('INTAKE', isHeader: true, flex: 2),
                _cell('EXHAUST', isHeader: true, flex: 2),
              ],
            ),
          ),
          ...fields.map((field) {
            final key = field.key;
            final intake = _pick(['It$key', 'Int$key', 'In$key']);
            final exhaust = _pick(['Ex$key']);
            return Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [
                  _cell(field.value, flex: 3),
                  _cell(intake, flex: 2),
                  _cell(exhaust, flex: 2),
                ],
              ),
            );
          }),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          _section('OUTER OR SINGLE SPRING', _outerSpringFields),
          _section('INNER SPRING', _innerSpringFields),
        ],
      ),
    );
  }

  Widget _buildDescriptionSpecTable({
    String? sectionTitle,
    required List<MapEntry<String, String>> fields,
    required Map<String, dynamic> data,
  }) {
    String _pick(List<String> keys) {
      for (final key in keys) {
        final raw = data[key] ?? data[key.toLowerCase()];
        if (raw == null) continue;
        final text = raw.toString().trim();
        if (text.isNotEmpty) return text;
      }
      return '—';
    }

    Widget cell(String text, {bool isHeader = false, int flex = 1}) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            appText(context, text),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          if (sectionTitle != null && sectionTitle.isNotEmpty)
            Container(
              color: primaryColor,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                appText(context, sectionTitle),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          Container(
            color: Colors.grey.shade200,
            child: Row(
              children: [
                cell('DESCRIPTION', isHeader: true, flex: 3),
                cell('SPECIFICATIONS', isHeader: true, flex: 5),
              ],
            ),
          ),
          ...fields.map((field) {
            final value = _pick([
              field.key,
              'It${field.key}',
              'Ex${field.key}',
              'src_${field.key}',
            ]);
            return Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [cell(field.value, flex: 3), cell(value, flex: 5)],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDesktopControls() {
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _subTabs.asMap().entries.map((entry) {
              final index = entry.key;
              final tab = entry.value;
              final isSelected = _selectedSubTab == index;

              return OutlinedButton(
                onPressed: () {
                  setState(() {
                    _selectedSubTab = index;
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: isSelected
                      ? Colors.white
                      : AppTheme.primaryButton,
                  backgroundColor: isSelected
                      ? AppTheme.primaryButton
                      : Colors.transparent,
                  side: BorderSide(color: AppTheme.primaryButton),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                child: Text(
                  appText(context, tab),
                  style: const TextStyle(fontSize: 13),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(width: 16),
        _buildUnitSelector(_selectedUnit, (unit) {
          setState(() {
            _selectedUnit = unit;
          });
        }),
      ],
    );
  }

  Widget _buildMobileControls(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sub-tabs
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _subTabs.asMap().entries.map((entry) {
              final index = entry.key;
              final tab = entry.value;
              final isSelected = _selectedSubTab == index;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedSubTab = index;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isSelected
                        ? Colors.white
                        : AppTheme.primaryButton,
                    backgroundColor: isSelected
                        ? AppTheme.primaryButton
                        : Colors.transparent,
                    side: BorderSide(color: AppTheme.primaryButton),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: Text(
                    appText(context, tab),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // const SizedBox(height: 12),
        // Controls row
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //   children: [
        //     _buildUnitSelector(_selectedUnit, (unit) {
        //       setState(() {
        //         _selectedUnit = unit;
        //       });
        //     }),
        //   ],
        // ),
      ],
    );
  }

  Widget _buildUnitSelector(
    String selectedUnit,
    Function(String) onUnitChanged,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey[400]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _UnitButton(
            label: 'inch',
            isSelected: selectedUnit == 'inch',
            onTap: () => onUnitChanged('inch'),
          ),
          _UnitButton(
            label: 'mm',
            isSelected: selectedUnit == 'mm',
            onTap: () => onUnitChanged('mm'),
          ),
          _UnitButton(
            label: 'Both',
            isSelected: selectedUnit == 'Both',
            onTap: () => onUnitChanged('Both'),
          ),
        ],
      ),
    );
  }
}

// --- SPEC SECTION (blue header + body; not collapsible) ---
class CollapsibleSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const CollapsibleSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 10 : 12),
            decoration: const BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(3),
                bottom: Radius.zero,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

// --- SPEC ROW ---
class SpecRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHeader;

  const SpecRow({
    super.key,
    required this.label,
    required this.value,
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 6 : 8),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Text(
              appText(context, label),
              style: TextStyle(
                fontSize: 13,
                color: isHeader ? Colors.black87 : Colors.black87,
                fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: isHeader ? Colors.black87 : Colors.black54,
                fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _UnitButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryButton : Colors.transparent,
          borderRadius: BorderRadius.horizontal(
            left: label == 'inch' ? const Radius.circular(5) : Radius.zero,
            right: label == 'Both' ? const Radius.circular(5) : Radius.zero,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? cardColor : AppTheme.primaryButton,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class CylinderBlockContent extends StatefulWidget {
  final Map<String, dynamic>? blockData;

  const CylinderBlockContent({super.key, this.blockData});

  @override
  State<CylinderBlockContent> createState() => _CylinderBlockContentState();
}

class _CylinderBlockContentState extends State<CylinderBlockContent> {
  int _selectedSubTab = 0;
  final List<String> _subTabs = const [
    'Cylinder Block',
    'Piston',
    'Housing Bore',
    'Cylinder Sleeve',
  ];

  static const List<MapEntry<String, String>> _cylinderBlockFields = [
    MapEntry('CylBoreDia', 'Cylinder Bore Diameter'),
    MapEntry('CylBoreMaterial', 'Cylinder Bore Material'),
    MapEntry('TorquePlate', 'Torque Plate'),
    MapEntry('CylBoreFinish', 'Cylinder Bore Finish'),
    MapEntry('DeckHeight', 'Deck Height'),
    MapEntry('DeckMeasureAt', 'Measured At'),
    MapEntry('SurFinish', 'Surface Finish'),
    MapEntry('MainToCamCTC', 'Main to Cam Bore Distance'),
    MapEntry('MainToPan', 'Main to Pan Rail Distance'),
    MapEntry('BoreCTC', 'Bore Center to Center'),
    MapEntry('LifterBoreDia', 'Lifter Bore Diameter'),
    MapEntry('Comment', 'Comments'),
  ];

  static const List<MapEntry<String, String>> _pistonFields = [
    MapEntry('PistonCompHt', 'Compression Height'),
    MapEntry('PistonPro', 'Piston Protrusion'),
    MapEntry('PistonClr', 'Skirt Oil Clearance'),
    MapEntry('PistonOrient', 'Piston to Rod Assembly Orientation'),
    MapEntry('PistonPinDia', 'Piston Pin Diameter'),
    MapEntry('PistonPinLock', 'Piston Pin Type'),
    MapEntry('PistonPinBoreDia', 'Piston Pin Bore Diameter'),
    MapEntry('PistonRingGap', 'Piston Ring Gap'),
  ];

  static const List<MapEntry<String, String>> _housingBoreFields = [
    MapEntry('MainBore', 'Main Bore Diameter'),
    MapEntry('SealBore', 'Seal Bore Diameter'),
    MapEntry('MainTorque', 'Main Cap Torque'),
    MapEntry('AdditionalMainCapBolts', 'Additional Main Cap Bolts'),
    MapEntry('CamBoreDia1', 'Camshaft Bore Diameter'),
    MapEntry('AuxBoreDia1', 'Auxiliary Shaft Bore Diameter'),
    MapEntry('BalBoreDia1', 'Balance Shaft Bore Diameter'),
  ];

  static const List<MapEntry<String, String>> _cylSleeveFields = [
    MapEntry('SleevePro', 'Sleeve Protrusion'),
    MapEntry('SleeveFlngOD', 'Sleeve Flange Outside Diameter'),
    MapEntry('SleeveFit', 'Sleeve Fit'),
    MapEntry('SleeveFlngHt', 'Sleeve Flange Height'),
    MapEntry('SleeveTopOD', 'Sleeve Upper Fit Diameter'),
    MapEntry('SleeveBotmOD', 'Sleeve Bottom Fit Diameter'),
  ];

  static const List<MapEntry<String, String>> _lowerBoreFields = [
    MapEntry('LwrBoreDepth', 'Depth'),
    MapEntry('LwrBoreID', 'Inside Diameter'),
    MapEntry('LwrBoreFit', 'Fit'),
  ];

  static const List<MapEntry<String, String>> _counterUpperFields = [
    MapEntry('CntrBoreDepth', 'Depth'),
    MapEntry('CntrBoreID', 'Lower Bore Depth Diameter'),
    MapEntry('DeckPlate', 'Spacer/Deck Plate Thickness'),
    MapEntry('CntrBoreOD', 'Outside Diameter'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _subTabs.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final tab = entry.value;
                  final selected = _selectedSubTab == idx;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: OutlinedButton(
                      onPressed: () => setState(() => _selectedSubTab = idx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: selected
                            ? Colors.white
                            : AppTheme.primaryButton,
                        backgroundColor: selected
                            ? AppTheme.primaryButton
                            : Colors.transparent,
                        side: const BorderSide(color: AppTheme.primaryButton),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        appText(context, tab),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: _buildSubTabContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubTabContent() {
    final data = widget.blockData ?? const <String, dynamic>{};
    if (_selectedSubTab == 0) {
      return _buildDescriptionSpecTable(
        sectionTitle: 'CYLINDER BLOCK',
        fields: _cylinderBlockFields,
        data: data,
      );
    }
    if (_selectedSubTab == 1) {
      return _buildDescriptionSpecTable(
        sectionTitle: 'PISTON',
        fields: _pistonFields,
        data: data,
      );
    }
    if (_selectedSubTab == 2) {
      return _buildDescriptionSpecTable(
        sectionTitle: 'HOUSING BORE',
        fields: _housingBoreFields,
        data: data,
      );
    }
    return _buildCylinderSleeveTable(data);
  }

  String _pick(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final raw = data[key] ?? data[key.toLowerCase()];
      if (raw == null) continue;
      final text = raw.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return '—';
  }

  Widget _descSpecHeader() {
    return Container(
      color: Colors.grey.shade200,
      child: Row(
        children: [
          _cell('DESCRIPTION', isHeader: true, flex: 3),
          _cell('SPECIFICATIONS', isHeader: true, flex: 5),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        appText(context, title),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _cell(String text, {bool isHeader = false, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          appText(context, text),
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildDescriptionSpecTable({
    required String sectionTitle,
    required List<MapEntry<String, String>> fields,
    required Map<String, dynamic> data,
  }) {
    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            _sectionTitle(sectionTitle),
            _descSpecHeader(),
            ...fields.map((field) {
              final value = _pick(data, [field.key, 'src_${field.key}']);
              return Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  children: [
                    _cell(field.value, flex: 3),
                    _cell(value, flex: 5),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCylinderSleeveTable(Map<String, dynamic> data) {
    Widget buildRows(List<MapEntry<String, String>> fields) {
      return Column(
        children: fields.map((field) {
          final value = _pick(data, [field.key, 'src_${field.key}']);
          return Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [_cell(field.value, flex: 3), _cell(value, flex: 5)],
            ),
          );
        }).toList(),
      );
    }

    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            _sectionTitle('CYLINDER SLEEVE'),
            _descSpecHeader(),
            buildRows(_cylSleeveFields),
            Container(
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  _cell('CYLINDER BLOCK LOWER BORE', isHeader: true, flex: 3),
                  _cell('SPECIFICATIONS', isHeader: true, flex: 5),
                ],
              ),
            ),
            buildRows(_lowerBoreFields),
            Container(
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  _cell(
                    'CYLINDER BLOCK COUNTER/UPPER BORE',
                    isHeader: true,
                    flex: 3,
                  ),
                  _cell('SPECIFICATIONS', isHeader: true, flex: 5),
                ],
              ),
            ),
            buildRows(_counterUpperFields),
          ],
        ),
      ),
    );
  }
}

class CastingNumbersTab extends StatefulWidget {
  final List<EngineDetailsCasting>? castings;

  const CastingNumbersTab({super.key, this.castings});

  @override
  State<CastingNumbersTab> createState() => _CastingNumbersTabState();
}

class CrankshaftContent extends StatefulWidget {
  final Map<String, dynamic>? crankData;
  const CrankshaftContent({super.key, this.crankData});

  @override
  State<CrankshaftContent> createState() => _CrankshaftContentState();
}

class _CrankshaftContentState extends State<CrankshaftContent> {
  int _selectedSubTab = 0;
  final List<String> _subTabs = const [
    'Crankshaft',
    'Rod Journal',
    'Main Journal',
  ];

  static const List<MapEntry<String, String>> _crankshaftFields = [
    MapEntry('Stroke', 'Stroke'),
    MapEntry('CylBore', 'Cylinder Bore'),
    MapEntry('Comment', 'Comments'),
  ];
  static const List<MapEntry<String, String>> _rodJournalFields = [
    MapEntry('RodDia', 'Rod Journal Diameter'),
    MapEntry('RodJrnlWidth', 'Journal Width'),
    MapEntry('RodFillet', 'Fillet Radius'),
    MapEntry('RodOilClear', 'Oil Clearance'),
  ];
  static const List<MapEntry<String, String>> _mainJournalFields = [
    MapEntry('MainP1', 'Pos. 1'),
    MapEntry('MainP2', 'Pos. 2'),
    MapEntry('MainP3', 'Pos. 3'),
    MapEntry('MainP4', 'Pos. 4'),
    MapEntry('MainP5', 'Pos. 5'),
    MapEntry('MainP6', 'Pos. 6'),
    MapEntry('MainClear', 'Oil Clearance'),
    MapEntry('EndPlay', 'End Play'),
    MapEntry('MainFillet', 'Fillet Radius'),
    MapEntry('MainJrnlWidth', 'Thrust Width'),
    MapEntry('RearSealDia', 'Rear Seal Diameter'),
    MapEntry('FrontSealDia', 'Front Seal Diameter'),
    MapEntry('PulleyDia', 'Pulley Diameter'),
    MapEntry('GearDia', 'Gear Diameter'),
    MapEntry('Hardness', 'Hardness'),
    MapEntry('JrnlFinish', 'Journal Finish'),
    MapEntry('Balance', 'Balance'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: _subTabs.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final tab = entry.value;
                    final selected = _selectedSubTab == idx;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OutlinedButton(
                        onPressed: () => setState(() => _selectedSubTab = idx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: selected
                              ? Colors.white
                              : AppTheme.primaryButton,
                          backgroundColor: selected
                              ? AppTheme.primaryButton
                              : Colors.transparent,
                          side: const BorderSide(color: AppTheme.primaryButton),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          appText(context, tab),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: _buildDescriptionSpecTable(
                sectionTitle: _subTabs[_selectedSubTab].toUpperCase(),
                fields: _selectedSubTab == 0
                    ? _crankshaftFields
                    : _selectedSubTab == 1
                    ? _rodJournalFields
                    : _mainJournalFields,
                data: widget.crankData ?? const <String, dynamic>{},
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _pick(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final raw = data[key] ?? data[key.toLowerCase()];
      if (raw == null) continue;
      final text = raw.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return '—';
  }

  Widget _cell(String text, {bool isHeader = false, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          appText(context, text),
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildDescriptionSpecTable({
    required String sectionTitle,
    required List<MapEntry<String, String>> fields,
    required Map<String, dynamic> data,
  }) {
    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                appText(context, sectionTitle),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            Container(
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  _cell('DESCRIPTION', isHeader: true, flex: 3),
                  _cell('SPECIFICATIONS', isHeader: true, flex: 5),
                ],
              ),
            ),
            ...fields.map((field) {
              final value = _pick(data, [
                field.key,
                '${field.key.replaceAll('MainP', 'MainDia')}',
                'src_${field.key}',
              ]);
              final isPos = field.key.startsWith('MainP');
              final diaKey = field.key.replaceAll('MainP', 'MainDia');
              final dia = isPos ? _pick(data, [diaKey]) : '—';
              final displayValue = isPos
                  ? (value == '—' && dia == '—'
                        ? '—'
                        : '${value == '—' ? '' : '$value  '}${dia == '—' ? '' : dia}'
                              .trim())
                  : value;
              return Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  children: [
                    _cell(field.value, flex: 3),
                    _cell(displayValue, flex: 5),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class ConnectingRodContent extends StatelessWidget {
  final Map<String, dynamic>? rodData;
  const ConnectingRodContent({super.key, this.rodData});

  static const List<MapEntry<String, String>> _fields = [
    MapEntry('BigDia', 'Big End Housing Bore'),
    MapEntry('BeamLength', 'Beam Length'),
    MapEntry('BigWidth', 'Big End Width'),
    MapEntry('BigSideClear', 'Big End Side Clearance'),
    MapEntry('Torque', 'Connecting Rod Torque'),
    MapEntry('PistonOrient', 'Piston to Rod Assembly Orientation'),
    MapEntry('BoltDia', 'Bolt Diameter'),
    MapEntry('SmallBushingOD', 'Small End Bore For Bushing'),
    MapEntry('SmallFinishID', 'Small End Bore Finished ID'),
    MapEntry('SmallOilClear', 'Small End Oil Clearance'),
    MapEntry('CntrToCntr', 'Center To Center Distance'),
    MapEntry('Twist', 'Twist/Bend'),
    MapEntry('Comment', 'Comments'),
  ];

  @override
  Widget build(BuildContext context) {
    final data = rodData ?? const <String, dynamic>{};

    String pick(List<String> keys) {
      for (final key in keys) {
        final raw = data[key] ?? data[key.toLowerCase()];
        if (raw == null) continue;
        final text = raw.toString().trim();
        if (text.isNotEmpty) return text;
      }
      return '—';
    }

    Widget cell(String text, {bool isHeader = false, int flex = 1}) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            appText(context, text),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            SizedBox(height: 75),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    color: primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: const Text(
                      'CONNECTING ROD',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    color: Colors.grey.shade200,
                    child: Row(
                      children: [
                        cell('DESCRIPTION', isHeader: true, flex: 3),
                        cell('SPECIFICATIONS', isHeader: true, flex: 5),
                      ],
                    ),
                  ),
                  ..._fields.map((field) {
                    final value = pick([field.key, 'src_${field.key}']);
                    return Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: Row(
                        children: [
                          cell(field.value, flex: 3),
                          cell(value, flex: 5),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CamshaftContent extends StatefulWidget {
  final Map<String, dynamic>? camData;
  const CamshaftContent({super.key, this.camData});

  @override
  State<CamshaftContent> createState() => _CamshaftContentState();
}

class _CamshaftContentState extends State<CamshaftContent> {
  int _selectedSubTab = 0;
  final List<String> _subTabs = const [
    'Camshaft',
    'Camshaft Journal Specifications',
    'Lobe Configuration',
  ];

  static const List<MapEntry<String, String>> _camshaftFields = [
    MapEntry('CamJrnlP1', 'Camshaft Journal Diameters'),
    MapEntry('TotalLength', 'Total Length'),
    MapEntry('CamJrnlClear', 'Journal Oil Clearance'),
    MapEntry('CamEndPlay', 'Cam End Play'),
    MapEntry('LifterType', 'Lifter Type'),
    MapEntry('LifterDia', 'Lifter Diameter'),
    MapEntry('Torque', 'Camshaft Gear Bolt Torque'),
    MapEntry('Comment', 'Comments'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: _subTabs.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final tab = entry.value;
                    final selected = _selectedSubTab == idx;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OutlinedButton(
                        onPressed: () => setState(() => _selectedSubTab = idx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: selected
                              ? Colors.white
                              : AppTheme.primaryButton,
                          backgroundColor: selected
                              ? AppTheme.primaryButton
                              : Colors.transparent,
                          side: const BorderSide(color: AppTheme.primaryButton),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          appText(context, tab),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: _buildTabContent(),
            ),
          ),
        ],
      ),
    );
  }

  String _pick(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final raw = data[key] ?? data[key.toLowerCase()];
      if (raw == null) continue;
      final text = raw.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return '—';
  }

  Widget _cell(String text, {bool isHeader = false, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          appText(context, text),
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        appText(context, title),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    final data = widget.camData ?? const <String, dynamic>{};
    if (_selectedSubTab == 0) {
      return _buildDescriptionSpecTable(
        sectionTitle: 'CAMSHAFT',
        fields: _camshaftFields,
        data: data,
      );
    }
    if (_selectedSubTab == 1) {
      return _buildCamshaftJournalSpecs(data);
    }
    return _buildLobeConfiguration(data);
  }

  Widget _buildDescriptionSpecTable({
    required String sectionTitle,
    required List<MapEntry<String, String>> fields,
    required Map<String, dynamic> data,
  }) {
    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            _sectionTitle(sectionTitle),
            Container(
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  _cell('DESCRIPTION', isHeader: true, flex: 3),
                  _cell('SPECIFICATIONS', isHeader: true, flex: 5),
                ],
              ),
            ),
            ...fields.map((field) {
              String value;
              if (field.key == 'CamJrnlP1') {
                final chunks = <String>[];
                for (var i = 1; i <= 8; i++) {
                  final p = _pick(data, ['CamJrnlP$i']);
                  final d = _pick(data, ['CamJrnlDia$i']);
                  if (p != '—' || d != '—') {
                    chunks.add(
                      '${p == '—' ? '' : '$p '}${d == '—' ? '' : d}'.trim(),
                    );
                  }
                }
                value = chunks.isEmpty ? '—' : chunks.join(', ');
              } else {
                value = _pick(data, [
                  field.key,
                  '${field.key}1',
                  'src_${field.key}',
                  'src_${field.key}1',
                ]);
              }
              return Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  children: [
                    _cell(field.value, flex: 3),
                    _cell(value, flex: 5),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCamshaftJournalSpecs(Map<String, dynamic> data) {
    Widget row(String label, String value) => Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(children: [_cell(label, flex: 3), _cell(value, flex: 5)]),
    );

    final auxRows = <String>[];
    for (var i = 1; i <= 4; i++) {
      final p = _pick(data, ['AuxJrnlP$i']);
      final d = _pick(data, ['AuxJrnlDia$i']);
      if (p != '—' || d != '—') {
        auxRows.add('${p == '—' ? '' : '$p '}${d == '—' ? '' : d}'.trim());
      }
    }

    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            _sectionTitle('CAMSHAFT JOURNAL SPECIFICATIONS'),
            Container(
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  _cell('AUXILIARY JOURNAL', isHeader: true, flex: 3),
                  _cell('SPECIFICATIONS', isHeader: true, flex: 5),
                ],
              ),
            ),
            row(
              'Auxiliary Journal Oil Clearance',
              _pick(data, ['AuxJrnlClear', 'AuxJrnlClear1', 'AuxJrnlClear2']),
            ),
            row(
              'Auxiliary Journal Diameters',
              auxRows.isEmpty ? '—' : auxRows.join(', '),
            ),
            row('Timing Gear Lash', _pick(data, ['GearLash', 'GearLash1'])),
          ],
        ),
      ),
    );
  }

  Widget _buildLobeConfiguration(Map<String, dynamic> data) {
    Widget tripletHeader(String title) => Container(
      color: Colors.grey.shade200,
      child: Row(
        children: [
          _cell(title, isHeader: true, flex: 3),
          _cell('INTAKE', isHeader: true, flex: 3),
          _cell('EXHAUST', isHeader: true, flex: 3),
        ],
      ),
    );
    Widget tripletRow(String label, String intake, String exhaust) => Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          _cell(label, flex: 3),
          _cell(intake, flex: 3),
          _cell(exhaust, flex: 3),
        ],
      ),
    );
    Widget dualHeader() => Container(
      color: Colors.grey.shade200,
      child: Row(
        children: [
          _cell('DESCRIPTION', isHeader: true, flex: 3),
          _cell('INTAKE/ EXHAUST', isHeader: true, flex: 6),
        ],
      ),
    );
    Widget dualRow(String label, String value) => Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(children: [_cell(label, flex: 3), _cell(value, flex: 6)]),
    );

    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            _sectionTitle('LOBE CONFIGURATION'),
            tripletHeader('LOBE CONFIGURATION INFORMATION'),
            tripletRow(
              'Lobe lift',
              _pick(data, ['ItLobeLift', 'ItLobeLift1']),
              _pick(data, ['ExLobeLift', 'ExLobeLift1']),
            ),
            tripletRow(
              'Duration at 0.050"',
              _pick(data, ['ItDuration', 'ItDuration1']),
              _pick(data, ['ExDuration', 'ExDuration1']),
            ),
            tripletRow(
              'Center Line',
              _pick(data, ['ItLobeCtrLine', 'ItLobeCtrLine1']),
              _pick(data, ['ExLobeCtrLine', 'ExLobeCtrLine1']),
            ),
            tripletRow(
              'Valve Event Timing Marks at .050"',
              _pick(data, ['ItValveEvnt', 'ItValveEvnt1']),
              _pick(data, ['ExValveEvnt', 'ExValveEvnt1']),
            ),
            dualHeader(),
            dualRow('Lobe Separation', _pick(data, ['LobeSep', 'LobeSep1'])),
            dualRow(
              'Base Circle New',
              _pick(data, ['BaseCircNew', 'BaseCircNew1']),
            ),
            dualRow(
              'Base Circle Min',
              _pick(data, ['BaseCircMin', 'BaseCircMin1']),
            ),
          ],
        ),
      ),
    );
  }
}

class TorqueTuneUpContent extends StatefulWidget {
  final Map<String, dynamic>? torqueData;
  final Map<String, dynamic>? tuneUpData;
  const TorqueTuneUpContent({super.key, this.torqueData, this.tuneUpData});

  @override
  State<TorqueTuneUpContent> createState() => _TorqueTuneUpContentState();
}

class _TorqueTuneUpContentState extends State<TorqueTuneUpContent> {
  int _selectedSubTab = 0;
  final List<String> _subTabs = const [
    'Torque Spec.',
    'Additional Torque Spec.',
    'Tune-Up Spec.',
  ];

  static const List<MapEntry<String, String>> _torqueSpecFields = [
    MapEntry('ItMfldTorq', 'Intake Manifold'),
    MapEntry('ExMfldTorq', 'Exhaust Manifold'),
    MapEntry('FlywheelTorq', 'Flywheel'),
    MapEntry('FlyUseSealer', 'Flywheel Bolt Sealer'),
    MapEntry('FlySurface', 'Flywheel Surfacing'),
    MapEntry('DamperTorq', 'Damper'),
    MapEntry('DmpUseSealer', 'Damper Bolt Sealer'),
    MapEntry('maintorque', 'Main Bearing Cap'),
    MapEntry('AdditionalMainCapBolts', 'Additional Main Cap Bolts'),
    MapEntry('crodtrq', 'Connecting Rod'),
    MapEntry('headtrq', 'Cylinder Head'),
    MapEntry('CamshaftCapBolts', 'Camshaft Cap Torque'),
    MapEntry('camtrq', 'Camshaft Gear Bolt'),
    MapEntry('Comment', 'Comments'),
  ];

  static const List<MapEntry<String, String>> _additionalTorqueRows = [
    MapEntry('TrqD1', 'ROCKER ARM ADJUSTING LOCK NUT'),
    MapEntry('TrqD2', 'BALANCE SHAFT PULLEY'),
    MapEntry('TrqD3', 'ROCKER ARM MOUNTING BOLTS'),
  ];

  static const List<MapEntry<String, String>> _tuneUpFields = [
    MapEntry('Idlespeed', 'Idle Speed (rpm)'),
    MapEntry('Compression', 'Compression Ratio'),
    MapEntry('FireOrd', 'Firing Order'),
    MapEntry('Stroke', 'Stroke'),
    MapEntry('CylBore', 'Cylinder bore'),
    MapEntry('ValvesCylinder', 'Valves / cylinder'),
    MapEntry('camshaft', 'Camshaft'),
    MapEntry('valvesadjustment', 'Valve adjustment'),
    MapEntry('SparkGap', 'Spark Plug Gap'),
    MapEntry('IgnTime', 'Ignition Timing'),
    MapEntry('OilPresIdle', 'Oil Pressure At Idle'),
    MapEntry('OilPresMax', 'Oil Pressure'),
    MapEntry('ItLash', 'Intake Valve Lash'),
    MapEntry('ExLash', 'Exhaust Valve Lash'),
    MapEntry('LashAdjMethod', 'Lash Adjustment Method'),
    MapEntry('Comment', 'Comments'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: _subTabs.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final tab = entry.value;
                    final selected = _selectedSubTab == idx;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OutlinedButton(
                        onPressed: () => setState(() => _selectedSubTab = idx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: selected
                              ? Colors.white
                              : AppTheme.primaryButton,
                          backgroundColor: selected
                              ? AppTheme.primaryButton
                              : Colors.transparent,
                          side: const BorderSide(color: AppTheme.primaryButton),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          appText(context, tab),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: _buildTabContent(),
            ),
          ),
        ],
      ),
    );
  }

  String _pick(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final variants = <String>{
        key,
        key.toLowerCase(),
        'src_$key',
        'src_${key.toLowerCase()}',
      };
      for (final k in variants) {
        final raw = data[k];
        if (raw == null) continue;
        final text = raw.toString().trim();
        if (text.isNotEmpty) return text;
      }
      final want = key.toLowerCase();
      for (final e in data.entries) {
        final ek = e.key.toString().toLowerCase();
        if (ek == want || ek == 'src_$want') {
          final text = e.value?.toString().trim() ?? '';
          if (text.isNotEmpty) return text;
        }
      }
    }
    return '—';
  }

  Widget _cell(String text, {bool isHeader = false, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          appText(context, text),
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        appText(context, title),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildTable({
    required String sectionTitle,
    required List<MapEntry<String, String>> fields,
    required Map<String, dynamic> data,
  }) {
    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            _sectionTitle(sectionTitle),
            Container(
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  _cell('DESCRIPTION', isHeader: true, flex: 3),
                  _cell('SPECIFICATIONS', isHeader: true, flex: 5),
                ],
              ),
            ),
            ...fields.map((field) {
              final value = _pick(data, [field.key, 'src_${field.key}']);
              return Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  children: [
                    _cell(field.value, flex: 3),
                    _cell(value, flex: 5),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalTorqueTable(Map<String, dynamic> data) {
    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            _sectionTitle('ADDITIONAL TORQUE SPEC.'),
            Container(
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  _cell('DESCRIPTION', isHeader: true, flex: 3),
                  _cell('SPECIFICATIONS', isHeader: true, flex: 5),
                ],
              ),
            ),
            ..._additionalTorqueRows.map((row) {
              final suffix = row.key.replaceAll('TrqD', '');
              final value = _pick(data, ['TrqS$suffix']);
              return Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  children: [_cell(row.value, flex: 3), _cell(value, flex: 5)],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    final torque = widget.torqueData ?? const <String, dynamic>{};
    final tune = widget.tuneUpData ?? const <String, dynamic>{};
    final merged = {...torque, ...tune};
    if (_selectedSubTab == 0) {
      return _buildTable(
        sectionTitle: 'TORQUE SPEC.',
        fields: _torqueSpecFields,
        data: merged,
      );
    }
    if (_selectedSubTab == 1) {
      return _buildAdditionalTorqueTable(merged);
    }
    return _buildTable(
      sectionTitle: 'TUNE-UP SPEC.',
      fields: _tuneUpFields,
      data: merged,
    );
  }
}

class _CastingNumbersTabState extends State<CastingNumbersTab> {
  String? _resolveCastingImageUrl(EngineDetailsCasting casting) {
    final image = (casting.imagePath ?? casting.imageName ?? '').trim();
    if (image.isEmpty) return null;
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    return '${AppConfig.apiBaseUrl}/$image';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                final items = widget.castings ?? const [];
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/engine_not_found.png',
                          width: 250,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          appText(context, 'No casting numbers available'),
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return _buildMobileTableRow(item, index);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTableRow(EngineDetailsCasting item, int index) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCastingImage(item),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '${appText(context, 'Casting Number')}: ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.number ?? '—',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.normal,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '${appText(context, 'Type')}: ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.type ?? '—',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.normal,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${appText(context, 'Comments')}: ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item.comment ?? '',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.normal,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCastingImage(EngineDetailsCasting item) {
    final imageUrl = _resolveCastingImageUrl(item);
    if (imageUrl == null) {
      return Container(
        width: 60,
        height: 60,
        margin: EdgeInsets.only(right: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: FaIcon(FontAwesomeIcons.fileImage, color: Colors.grey, size: 28),
      );
    }
    return Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: Colors.grey[200],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => FaIcon(
            FontAwesomeIcons.fileImage,
            color: Colors.grey[400],
            size: 28,
          ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
              ),
            );
          },
        ),
      ),
    );
  }
}

class PartsAndSupplementsTab extends StatefulWidget {
  final List<EngineDetailsPart>? parts;

  const PartsAndSupplementsTab({super.key, this.parts});

  @override
  State<PartsAndSupplementsTab> createState() => _PartsAndSupplementsTabState();
}

class _PartsAndSupplementsTabState extends State<PartsAndSupplementsTab> {
  List<bool> _isExpandedList = [];

  List<EngineDetailsPart> get _parts => widget.parts ?? const [];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                if (_parts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/engine_not_found.png',
                          width: 250,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          appText(context, 'No parts available'),
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _parts.length,
                        itemBuilder: (context, index) {
                          final item = _parts[index];
                          return _buildMobileTableRow(item, index);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _isExpandedList = List<bool>.filled(_parts.length, false);
  }

  @override
  void didUpdateWidget(covariant PartsAndSupplementsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parts?.length != widget.parts?.length) {
      setState(() {
        _isExpandedList = List<bool>.filled(_parts.length, false);
      });
    }
  }

  Widget _buildMobileTableRow(EngineDetailsPart item, int index) {
    // Define a reusable TextStyle for labels
    const TextStyle labelStyle = TextStyle(
      fontSize: 10, // Smaller font for labels
      color: Colors.black54, // Lighter color for labels
      fontWeight: FontWeight.bold,
    );

    // Define a reusable TextStyle for values
    const TextStyle valueStyle = TextStyle(
      fontSize: 11, // Smaller font for values
      fontWeight: FontWeight.w600, // Slightly bolder value to stand out
      color: Colors.black,
    );

    // Helper function for a highly condensed label/value pair
    Widget _buildInlineDetailItem({
      required String label,
      required String value,
      double flex = 1,
    }) {
      return Expanded(
        flex: flex.round(),
        child: Padding(
          padding: const EdgeInsets.only(right: 8.0), // Space between columns
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: labelStyle),
              const SizedBox(height: 1), // Minimal vertical spacing
              Text(
                value,
                style: valueStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      // Reduced padding and margin
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(
          5,
        ), // Slightly smaller border radius
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Row 1: Key Data (Part Number, Qty, Size) ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Part Number - Given more flex space as it's often longer
              _buildInlineDetailItem(
                label: 'Part No:',
                value: item.partNumber ?? '—',
                flex: 3.5,
              ),
              // Qty
              _buildInlineDetailItem(
                label: 'Qty:',
                value: item.quantity ?? '—',
                flex: 1.5,
              ),
              // Size
              _buildInlineDetailItem(
                label: 'Size:',
                value: item.size ?? '—',
                flex: 2,
              ),
            ],
          ),

          const SizedBox(height: 8), // Minimal separator
          // --- Row 2: Vendor ---
          Row(
            children: [
              Text(appText(context, 'Vendor: '), style: labelStyle),
              Expanded(
                child: Text(
                  item.vendor ?? '—',
                  style: valueStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8), // Minimal separator
          // --- Description Section (Kept mostly as is for 'View More' functionality) ---
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(appText(context, 'Description:'), style: labelStyle),
              const SizedBox(height: 2), // Minimal space
              LayoutBuilder(
                builder: (context, constraints) {
                  final description =
                      (item.description?.trim().isNotEmpty == true)
                      ? item.description!.trim()
                      : (item.notes ?? '');
                  final textSpan = TextSpan(
                    text: description.isNotEmpty ? description : '—',
                    style: valueStyle,
                  );

                  final textPainter = TextPainter(
                    text: textSpan,
                    maxLines: 2,
                    textDirection: TextDirection.ltr,
                  )..layout(maxWidth: constraints.maxWidth);

                  final bool isTextOverflowing = textPainter.didExceedMaxLines;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        textSpan,
                        // The maxLines logic still relies on external _isExpandedList and setState
                        maxLines: _isExpandedList[index] ? null : 2,
                        overflow: _isExpandedList[index]
                            ? null
                            : TextOverflow.ellipsis,
                      ),
                      if (isTextOverflowing)
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isExpandedList[index] = !_isExpandedList[index];
                            });
                          },
                          child: Text(
                            _isExpandedList[index] ? "View Less" : "View More",
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
