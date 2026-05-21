import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/shop_tools/worksheet_details_models.dart';
import 'package:prosis_pro/routes/route_args.dart';
import 'package:prosis_pro/theme/app_theme.dart';

class WorkSheetsDetailsScreen extends StatefulWidget {
  final WorkSheetsDetailsArgs args;

  const WorkSheetsDetailsScreen({super.key, required this.args});

  @override
  State<WorkSheetsDetailsScreen> createState() =>
      _WorkSheetsDetailsScreenState();
}

class _WorkSheetsDetailsScreenState extends State<WorkSheetsDetailsScreen> {
  static const double _sheetRadius = 5;

  late Future<WorkSheetDetailsData?> _detailsFuture;

  @override
  void initState() {
    super.initState();
    _detailsFuture = _loadDetails();
  }

  Future<WorkSheetDetailsData?> _loadDetails() {
    return AppServices.shopToolsRepository.fetchWorksheetDetails(
      worksheetType: widget.args.worksheetType,
      worksheetId: widget.args.worksheetId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceVariantLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.args.worksheetType.isNotEmpty
              ? '${widget.args.worksheetType} #${widget.args.worksheetId}'
              : 'Worksheet #${widget.args.worksheetId}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            letterSpacing: 0.6,
          ),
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
      ),
      body: FutureBuilder<WorkSheetDetailsData?>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(
              child: CircularProgressIndicator(color: AppTheme.primaryBlue),
            );
          }
          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }
          final data = snapshot.data;
          final item = data?.items?.isNotEmpty == true
              ? data!.items!.first
              : null;
          if (data == null || item == null) {
            return const Center(child: Text('Worksheet details not found.'));
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 700) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                  child: Column(
                    children: [
                      _buildTopCard(item),
                      const SizedBox(height: 12),
                      _buildCrankshaftCard(item),
                      const SizedBox(height: 12),
                      _buildRodAssemblyCard(item),
                      const SizedBox(height: 12),
                      _buildPistonRingsCard(item),
                      const SizedBox(height: 12),
                      _buildBlockCard(item),
                      const SizedBox(height: 12),
                      _buildBlockMeasurementsSection(item),
                      // const SizedBox(height: 16),
                      // _buildRemainingDetailsCard(item),
                    ],
                  ),
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
                child: _buildReportLikeLayout(item),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              FontAwesomeIcons.triangleExclamation,
              size: 48,
              color: Colors.red.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load worksheet details.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red.shade800,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => setState(() => _detailsFuture = _loadDetails()),
              icon: const FaIcon(FontAwesomeIcons.rotateRight, size: 18),
              label: const Text('Retry'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryButton,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// White panel: light shadow, border, 3px primary accent at left (aligned with worksheet lists).
  Widget _buildElevatedSheetPanel({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_sheetRadius),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 3, color: AppTheme.primaryBlue),
          ),
          child,
        ],
      ),
    );
  }

  /// Section band: tinted header + label (report / wide layout).
  Widget _sheetAccentSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.08),
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return _buildElevatedSheetPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetAccentSectionTitle(title.toUpperCase()),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildReportLikeLayout(WorkSheetDetailsItem item) {
    return Container(
      width: double.infinity,
      color: AppTheme.surfaceVariantLight,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildElevatedSheetPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sheetAccentSectionTitle('WORKSHEET INFO'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: _buildTopInfoRows(item),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildBlockMeasurementsSection(item),
          const SizedBox(height: 12),
          _buildBottomSummary(item),
          // const SizedBox(height: 14),
          // _buildRemainingDetailsCard(item),
        ],
      ),
    );
  }

  Widget _buildTopInfoRows(WorkSheetDetailsItem item) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _topInfo('SOLD TO', item.textFrom(['Sold_to', 'sold_to'])),
            ),
            Expanded(child: _topInfo('WO#', item.textFrom(['Wo', 'wo']))),
            Expanded(
              child: _topInfo(
                'DATE',
                _formatDate(
                  item.textFrom([
                    'wsengbuild_date',
                    'wsdeck_date',
                    'createddate',
                  ]),
                ),
              ),
            ),
            Expanded(child: _topInfo('TECH#', item.textFrom(['tech']))),
            Expanded(
              child: _topInfo(
                'TECH NAME',
                item.textFrom(['techname', 'tech_name']),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _topInfo('MAKE', item.textFrom(['Make', 'make']))),
            Expanded(
              child: _topInfo('MODEL', item.textFrom(['Model', 'model'])),
            ),
            Expanded(child: _topInfo('UNIT', item.textFrom(['Unit', 'unit']))),
            Expanded(child: _topInfo('VIN', item.textFrom(['Vin', 'vin']))),
            Expanded(child: _topInfo('CLASS', item.textFrom(['class']))),
            Expanded(
              child: _topInfo('RACE TRACK', item.textFrom(['racetrack'])),
            ),
          ],
        ),
      ],
    );
  }

  /// Same elevated panel + accent title + muted body as other report sections.
  Widget _buildBlockMeasurementsSection(WorkSheetDetailsItem item) {
    return _buildElevatedSheetPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetAccentSectionTitle('BLOCK MEASUREMENTS'),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: _buildBlockMetricsRow(item),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: _buildBlockMeasureGridContent(item),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockMetricsRow(WorkSheetDetailsItem item) {
    return SizedBox(
      height: 175,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildImprovedMetricCard(
                  label: 'Mfg Spec Deck Height',
                  value: item.textFrom(['mfg_deckheight']),
                ),
                _buildImprovedMetricCard(
                  label: 'Block Casting #',
                  value: item.textFrom(['block_casting']),
                ),
                _buildImprovedMetricCard(
                  label: 'Build Date',
                  value: _formatDate(item.buildDate),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildImprovedMetricCard(
                  label: 'Main Bearing Housing Bore',
                  value: item.textFrom(['mainbearing_housingbore1']),
                ),
                _buildImprovedMetricCard(
                  label: '÷ 2 =',
                  value: item.textFrom(['mainbearing_housingbore2']),
                  isAccent: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImprovedMetricCard({
    required String label,
    String? value,
    bool isAccent = false,
  }) {
    final String displayValue = _display(value);
    final bool isEmpty = displayValue == '—';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurfaceVariantLight,
              letterSpacing: 0.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            displayValue,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isEmpty
                  ? AppTheme.onSurfaceVariantLight.withValues(alpha: 0.65)
                  : isAccent
                  ? AppTheme.primaryButton
                  : AppTheme.onSurfaceLight,
              letterSpacing: 0.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBlockMeasureGridContent(WorkSheetDetailsItem item) {
    Widget dsf() => _measureTable(
      title: 'Driver Side Front',
      upperBefore: item.dsfOuterHousingToDeckB,
      upperAfter: item.dsfOuterHousingToDeckA,
      halfBefore: item.dsfHalfOfHousingBoreB,
      halfAfter: item.dsfHalfOfHousingBoreA,
      clBefore: item.dsfOuterHousingToDeckTotalB,
      clAfter: item.dsfOuterHousingToDeckTotalA,
    );
    Widget psf() => _measureTable(
      title: 'Passenger Side Front',
      upperBefore: item.psfOuterHousingToDeckB,
      upperAfter: item.psfOuterHousingToDeckA,
      halfBefore: item.psfHalfOfHousingBoreB,
      halfAfter: item.psfHalfOfHousingBoreA,
      clBefore: item.psfOuterHousingToDeckTotalB,
      clAfter: item.psfOuterHousingToDeckTotalA,
    );
    Widget dsr() => _measureTable(
      title: 'Driver Side Rear',
      upperBefore: item.dsrOuterHousingToDeckB,
      upperAfter: item.dsrOuterHousingToDeckA,
      halfBefore: item.dsrHalfOfHousingBoreB,
      halfAfter: item.dsrHalfOfHousingBoreA,
      clBefore: item.dsrOuterHousingToDeckTotalB,
      clAfter: item.dsrOuterHousingToDeckTotalA,
    );
    Widget psr() => _measureTable(
      title: 'Passenger Side Rear',
      upperBefore: item.psrOuterHousingToDeckB,
      upperAfter: item.psrOuterHousingToDeckA,
      halfBefore: item.psrHalfOfHousingBoreB,
      halfAfter: item.psrHalfOfHousingBoreA,
      clBefore: item.psrOuterHousingToDeckTotalB,
      clAfter: item.psrOuterHousingToDeckTotalA,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 560;
        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              dsf(),
              const SizedBox(height: 12),
              psf(),
              const SizedBox(height: 12),
              dsr(),
              const SizedBox(height: 12),
              psr(),
            ],
          );
        }
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: dsf()),
                const SizedBox(width: 12),
                Expanded(child: psf()),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: dsr()),
                const SizedBox(width: 12),
                Expanded(child: psr()),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomSummary(WorkSheetDetailsItem item) {
    return _buildElevatedSheetPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetAccentSectionTitle('ADDITIONAL MEASUREMENTS'),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _metric(
                        'Piston Recession/Protrusion',
                        item.textFrom(['bl_pistontowall']),
                      ),
                      const SizedBox(height: 8),
                      _metric(
                        'Compression Height',
                        _displayNum(item.compressionLength),
                      ),
                      const SizedBox(height: 8),
                      _metric('1/2 Stroke', _displayNum(item.stroke)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _metric('Rod Length', _displayNum(item.rodLength)),
                      const SizedBox(height: 8),
                      _metric(
                        'C.L. Housing to Deck',
                        _displayNum(item.deckHeight),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _metric('Notes', item.textFrom(['note', 'ringnotes'])),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topInfo(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurfaceVariantLight,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _display(value),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.onSurfaceLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurfaceVariantLight,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _display(value),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.onSurfaceLight,
            ),
          ),
        ],
      ),
    );
  }

  static const Color _blockTableBorder = AppTheme.outlineLight;

  Widget _measureTable({
    required String title,
    required num? upperBefore,
    required num? upperAfter,
    required num? halfBefore,
    required num? halfAfter,
    required num? clBefore,
    required num? clAfter,
  }) {
    Widget dataCell(String text, {bool header = false}) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        alignment: Alignment.center,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: header ? FontWeight.w600 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      );
    }

    Widget labelCell(String text) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryBlue,
          ),
        ),
        const Divider(height: 1, thickness: 1, color: _blockTableBorder),
        const SizedBox(height: 6),
        Table(
          border: TableBorder.all(color: _blockTableBorder, width: 1),
          columnWidths: const {
            0: FlexColumnWidth(2.8),
            1: FlexColumnWidth(1.2),
            2: FlexColumnWidth(1.2),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                ),
                dataCell('Before', header: true),
                dataCell('After', header: true),
              ],
            ),
            TableRow(
              children: [
                labelCell('Upper Housing to Deck'),
                dataCell(_displayNum(upperBefore)),
                dataCell(_displayNum(upperAfter)),
              ],
            ),
            TableRow(
              children: [
                labelCell('Half of Housing Bore +'),
                dataCell(_displayNum(halfBefore)),
                dataCell(_displayNum(halfAfter)),
              ],
            ),
            TableRow(
              children: [
                labelCell('C.L. Housing to Deck'),
                dataCell(_displayNum(clBefore)),
                dataCell(_displayNum(clAfter)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTopCard(WorkSheetDetailsItem item) {
    return _buildSectionCard(
      title: 'WO #',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _display(item.textFrom(['Wo', 'wo'])),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.onSurfaceLight,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              _buildDatePill(
                item.textFrom([
                  'wsengbuild_date',
                  'wsdeck_date',
                  'createddate',
                  'build_date',
                ]),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field('SOLD TO', item.textFrom(['Sold_to', 'sold_to'])),
            _field(
              'TECH NAME',
              item.textFrom(['techname', 'tech_name', 'tech']),
            ),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field('MAKE', item.textFrom(['Make', 'make'])),
            _field('MODEL', item.textFrom(['Model', 'model'])),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field('VIN', item.textFrom(['Vin', 'vin'])),
            _field('CLASS', item.textFrom(['class'])),
          ),
        ],
      ),
    );
  }

  Widget _buildCrankshaftCard(WorkSheetDetailsItem item) {
    return _buildSectionCard(
      title: 'Crankshaft',
      child: Column(
        children: [
          _twoColumnFields(
            _field('TYPE & MFG.', item.textFrom(['cr_type_mfg']) ?? item.make),
            _field('SERIAL #', item.textFrom(['cr_serial']) ?? item.wo),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field(
              'STROKE',
              item.textFrom(['cr_stroke']) ?? _displayNum(item.stroke),
            ),
            _field('MAIN SIZE', item.textFrom(['cr_mainsize'])),
          ),
          const SizedBox(height: 14),
          _tableTitle('Main Oil Clearance'),
          _buildOilTable(
            shafts: [
              item.textFrom(['mainoil_shaft1']),
              item.textFrom(['mainoil_shaft2']),
              item.textFrom(['mainoil_shaft3']),
              item.textFrom(['mainoil_shaft4']),
            ],
            clears: [
              item.textFrom(['mainoil_oilclr1']),
              item.textFrom(['mainoil_oilclr2']),
              item.textFrom(['mainoil_oilclr3']),
              item.textFrom(['mainoil_oilclr4']),
            ],
            brgSizes: [
              item.textFrom(['mainoil_brgsize1']),
              item.textFrom(['mainoil_brgsize2']),
              item.textFrom(['mainoil_brgsize3']),
              item.textFrom(['mainoil_brgsize4']),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'Crankshaft End Play',
                style: TextStyle(
                  fontSize: 24 / 2,
                  color: AppTheme.onSurfaceLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                _display(item.textFrom(['cr_endplay'])),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _tableTitle('Rod Oil Clearance'),
          _buildOilTable(
            shafts: [
              item.textFrom(['rodoil_shaft1']),
              item.textFrom(['rodoil_shaft2']),
              item.textFrom(['rodoil_shaft3']),
              item.textFrom(['rodoil_shaft4']),
            ],
            clears: [
              item.textFrom(['rodoil_oilclr1']),
              item.textFrom(['rodoil_oilclr2']),
              item.textFrom(['rodoil_oilclr3']),
              item.textFrom(['rodoil_oilclr4']),
            ],
            brgSizes: [
              item.textFrom(['rodoil_brgsize1']),
              item.textFrom(['rodoil_brgsize2']),
              item.textFrom(['rodoil_brgsize3']),
              item.textFrom(['rodoil_brgsize4']),
            ],
          ),
          if ((item.note ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F2DC),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: const Color(0xFFE7DFC0)),
              ),
              child: Text(
                _display(item.note),
                style: const TextStyle(fontSize: 13, color: Color(0xFF5D5433)),
              ),
            ),
          ],
          const SizedBox(height: 10),
          _twoColumnFields(
            _field(
              'OIL PRESS. PRIMED',
              item.textFrom(['oilpress_primed', 'oilpress_rpm']),
            ),
            _field('PSI @', item.textFrom(['oilpress_psi'])),
          ),
        ],
      ),
    );
  }

  Widget _buildRodAssemblyCard(WorkSheetDetailsItem item) {
    return _buildSectionCard(
      title: 'Rod Assembly',
      child: Column(
        children: [
          _twoColumnFields(
            _field('TYPE & MFG.', item.textFrom(['rd_type_mfg'])),
            _field(' ', ''),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field('ROD C TO C', item.textFrom(['rd_ctoc'])),
            _field('HOUSING BORE', item.textFrom(['housingbore'])),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field('PIN BUSHING DIA', item.textFrom(['pinbushingdia'])),
            _field('PIN CLEARANCE', item.textFrom(['pinclearance'])),
          ),
        ],
      ),
    );
  }

  Widget _buildPistonRingsCard(WorkSheetDetailsItem item) {
    return _buildSectionCard(
      title: 'Piston Rings',
      child: Column(
        children: [
          _twoColumnFields(
            _field('TYPE & MFG.', item.textFrom(['ring_type_mfg'])),
            _field('RING PACK', item.textFrom(['ringpacks'])),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field('RING END GAPS', item.textFrom(['ringendgaps'])),
            _field('NOTES', item.textFrom(['note'])),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _ringTile('Top', item.textFrom(['ringtop']))),
              const SizedBox(width: 8),
              Expanded(
                child: _ringTile('Second', item.textFrom(['ringsecond'])),
              ),
              const SizedBox(width: 8),
              Expanded(child: _ringTile('Third', item.textFrom(['ringthird']))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBlockCard(WorkSheetDetailsItem item) {
    return _buildSectionCard(
      title: 'Block',
      child: Column(
        children: [
          _twoColumnFields(
            _field('TYPE & MFG.', item.textFrom(['bl_typr_mfg'])),
            _field('SERIAL #', item.textFrom(['bl_serail'])),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field(
              'DECK',
              item.textFrom(['deck']) ?? _displayNum(item.deckHeight),
            ),
            _field('#1', item.textFrom(['bl_1'])),
          ),
          const SizedBox(height: 10),
          _twoColumnFields(
            _field('BORE', item.textFrom(['bl_bore'])),
            _field('MAIN SIZE', item.textFrom(['bl_mainsize'])),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.cardLight,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              children: [
                const Text(
                  'Piston Status',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurfaceLight,
                  ),
                ),
                const Spacer(),
                _statusChip(
                  (item.textFrom(['piston']) ?? '').toLowerCase().contains(
                        'new',
                      )
                      ? 'New'
                      : 'Used',
                  selected: true,
                ),
                const SizedBox(width: 8),
                _statusChip(
                  (item.textFrom(['piston']) ?? '').toLowerCase().contains(
                        'new',
                      )
                      ? 'Used'
                      : 'New',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoColumnFields(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 18),
        Expanded(child: right),
      ],
    );
  }

  Widget _field(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.onSurfaceVariantLight,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _display(value),
          style: const TextStyle(
            fontSize: 27 / 2,
            color: AppTheme.onSurfaceLight,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _tableTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppTheme.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildOilTable({
    required List<String?> shafts,
    required List<String?> clears,
    required List<String?> brgSizes,
  }) {
    final rows = <Widget>[
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.cardLight,
          borderRadius: BorderRadius.circular(5),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 26,
              child: Text('#', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: Text(
                'Shaft',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: Text(
                'Oil Clr.',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: Text(
                'Brg. Size',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    ];

    final count = [
      shafts.length,
      clears.length,
      brgSizes.length,
    ].reduce((a, b) => a > b ? a : b);
    for (var i = 0; i < count; i++) {
      final hasData =
          _display(_at(shafts, i)) != '—' ||
          _display(_at(clears, i)) != '—' ||
          _display(_at(brgSizes, i)) != '—';
      if (!hasData) continue;
      rows.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.outlineLight)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 26,
                child: Text(
                  '${i + 1}.',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Expanded(child: Text(_display(_at(shafts, i)))),
              Expanded(child: Text(_display(_at(clears, i)))),
              Expanded(child: Text(_display(_at(brgSizes, i)))),
            ],
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _ringTile(String label, String? value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppTheme.outlineLight),
        color: AppTheme.cardLight.withValues(alpha: 0.5),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.onSurfaceLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _display(value),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String text, {bool selected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppTheme.primaryBlue : Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: selected ? AppTheme.primaryBlue : AppTheme.outlineLight,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: selected ? Colors.white : AppTheme.onSurfaceLight,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildDatePill(String? raw) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(
            FontAwesomeIcons.calendar,
            size: 11,
            color: AppTheme.primaryBlue,
          ),
          const SizedBox(width: 6),
          Text(
            _formatDate(raw),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  String? _at(List<String?> list, int i) {
    if (i < 0 || i >= list.length) return null;
    return list[i];
  }

  String _display(String? value) {
    if (value == null || value.trim().isEmpty) return '—';
    return value.trim();
  }

  String _displayNum(num? value) {
    if (value == null) return '—';
    return value.toString();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    return raw.split('T').first;
  }

  Widget _buildRemainingDetailsCard(WorkSheetDetailsItem item) {
    final usedKeys = <String>{
      'sold_to',
      'soldto',
      'wo',
      'wsdeck_date',
      'wsengbuild_date',
      'createddate',
      'build_date',
      'tech',
      'tech_name',
      'techname',
      'make',
      'model',
      'vin',
      'class',
      'cr_type_mfg',
      'cr_serial',
      'cr_stroke',
      'cr_mainsize',
      'mainoil_shaft1',
      'mainoil_shaft2',
      'mainoil_shaft3',
      'mainoil_shaft4',
      'mainoil_oilclr1',
      'mainoil_oilclr2',
      'mainoil_oilclr3',
      'mainoil_oilclr4',
      'mainoil_brgsize1',
      'mainoil_brgsize2',
      'mainoil_brgsize3',
      'mainoil_brgsize4',
      'cr_endplay',
      'rodoil_shaft1',
      'rodoil_shaft2',
      'rodoil_shaft3',
      'rodoil_shaft4',
      'rodoil_oilclr1',
      'rodoil_oilclr2',
      'rodoil_oilclr3',
      'rodoil_oilclr4',
      'rodoil_brgsize1',
      'rodoil_brgsize2',
      'rodoil_brgsize3',
      'rodoil_brgsize4',
      'note',
      'oilpress_primed',
      'oilpress_rpm',
      'oilpress_psi',
      'rd_type_mfg',
      'rd_ctoc',
      'housingbore',
      'pinbushingdia',
      'pinclearance',
      'ring_type_mfg',
      'ringpacks',
      'ringendgaps',
      'ringnotes',
      'ringtop',
      'ringsecond',
      'ringthird',
      'bl_typr_mfg',
      'bl_serail',
      'deck',
      'deckheight',
      'bl_1',
      'bl_bore',
      'bl_mainsize',
      'piston',
    };

    final remaining = <MapEntry<String, String>>[];
    item.raw.forEach((key, value) {
      final normalized = _normalizeRawKey(key);
      if (usedKeys.contains(normalized)) return;
      final displayValue = _displayRaw(value);
      if (displayValue == '—') return;
      remaining.add(MapEntry(_prettifyRawKey(key), displayValue));
    });

    if (remaining.isEmpty) {
      return const SizedBox.shrink();
    }
    remaining.sort((a, b) => a.key.compareTo(b.key));

    return _buildElevatedSheetPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetAccentSectionTitle('REMAINING DETAILS'),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: _buildSimpleGrid(remaining),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleGrid(List<MapEntry<String, String>> entries) {
    final rows = <Widget>[];
    for (var i = 0; i < entries.length; i += 2) {
      final left = entries[i];
      final right = i + 1 < entries.length ? entries[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _field(left.key.toUpperCase(), left.value)),
              const SizedBox(width: 18),
              Expanded(
                child: right == null
                    ? const SizedBox.shrink()
                    : _field(right.key.toUpperCase(), right.value),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < entries.length) {
        rows.add(const Divider(height: 1, color: AppTheme.outlineLight));
      }
    }
    return Column(children: rows);
  }

  String _displayRaw(dynamic value) {
    if (value == null) return '—';
    if (value is bool) return value ? 'Yes' : 'No';
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '—';
    return text;
  }

  String _normalizeRawKey(String key) =>
      key.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();

  String _prettifyRawKey(String key) {
    final snake = key.replaceAll('_', ' ');
    final spaced = snake.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (m) => '${m.group(1)} ${m.group(2)}',
    );
    final words = spaced.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
  }
}
