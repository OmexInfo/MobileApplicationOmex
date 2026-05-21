import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/shop_tools/worksheets_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/routes/route_args.dart';
import 'package:prosis_pro/theme/app_theme.dart';

class WorkSheetsTab extends StatefulWidget {
  const WorkSheetsTab({super.key});

  @override
  State<WorkSheetsTab> createState() => _WorkSheetsTabState();
}

class _WorkSheetsTabState extends State<WorkSheetsTab> {
  List<WorkSheetItem> _worksheets = const [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadWorkSheets();
  }

  Future<void> _loadWorkSheets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await AppServices.shopToolsRepository.fetchWorkSheets();
      if (!mounted) return;
      setState(() {
        _worksheets = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _getTypeIcon(String type, Color color) {
    switch (type) {
      case 'Engine Build':
        return FaIcon(FontAwesomeIcons.gears, color: color, size: 11);
      case 'Deck Height':
        return FaIcon(FontAwesomeIcons.rulerVertical, color: color, size: 11);
      case 'Cylinder Head Check':
        return FaIcon(FontAwesomeIcons.microscope, color: color, size: 11);
      default:
        return FaIcon(FontAwesomeIcons.fileLines, color: color, size: 11);
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Engine Build':
        return AppTheme.primaryBlue;
      case 'Deck Height':
        return const Color(0xFF2E7D32);
      case 'Cylinder Head Check':
        return AppTheme.primaryButton;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.surfaceVariantLight,
      child: Column(
        children: [
          _WorkSheetsTabHeader(
            title: appText(context, 'Work Sheets'),
            subtitleLabel: appText(context, 'Records'),
            count: _worksheets.length,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryBlue),
      );
    }
    if (_errorMessage != null) {
      return RefreshIndicator(
        color: AppTheme.primaryBlue,
        onRefresh: _loadWorkSheets,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            SizedBox(height: MediaQuery.paddingOf(context).top + 24),
            Text(
              appText(context, 'Unable to load worksheets.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
            const SizedBox(height: 20),
            Center(
              child: OutlinedButton(
                onPressed: _loadWorkSheets,
                child: Text(appText(context, 'Retry')),
              ),
            ),
          ],
        ),
      );
    }
    if (_worksheets.isEmpty) {
      return RefreshIndicator(
        color: AppTheme.primaryBlue,
        onRefresh: _loadWorkSheets,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 32),
          children: [
            SizedBox(height: MediaQuery.paddingOf(context).top + 48),
            FaIcon(
              FontAwesomeIcons.folderOpen,
              size: 56,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              appText(context, 'No worksheets found.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AppTheme.primaryBlue,
      onRefresh: _loadWorkSheets,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
        itemCount: _worksheets.length,
        itemBuilder: (context, index) {
          return _buildWorkSheetCard(_worksheets[index]);
        },
      ),
    );
  }

  Widget _buildWorkSheetCard(WorkSheetItem sheet) {
    final type = sheet.type?.trim().isNotEmpty == true
        ? sheet.type!.trim()
        : 'Worksheet';
    final typeColor = _getTypeColor(type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.white,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.worksheetsdetails,
              arguments: WorkSheetsDetailsArgs(
                worksheetId: sheet.id ?? 0,
                worksheetType: type,
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: typeColor, width: 3)),
            ),
            padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: typeColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: typeColor.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Row(
                            children: [
                              _getTypeIcon(type, typeColor),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  type,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: typeColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    FaIcon(
                      FontAwesomeIcons.calendar,
                      size: 10,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _formatDate(sheet.date),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      appText(context, 'View'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryButton,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildInfoGrid(sheet),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoGrid(WorkSheetItem sheet) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildInfoItem('WO#', sheet.wo ?? '')),
            const SizedBox(width: 6),
            Expanded(child: _buildInfoItem('Sold To', sheet.soldTo ?? '')),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: _buildInfoItem('Tech#', sheet.tech ?? '')),
            const SizedBox(width: 6),
            Expanded(child: _buildInfoItem('Make', sheet.make ?? '')),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: _buildInfoItem('Model', sheet.model ?? '')),
            const SizedBox(width: 6),
            Expanded(child: _buildInfoItem('VIN', sheet.vin ?? '')),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label :',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          Flexible(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.normal,
                color: Colors.black,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    return raw.split('T').first;
  }
}

class _WorkSheetsTabHeader extends StatelessWidget {
  const _WorkSheetsTabHeader({
    required this.title,
    required this.subtitleLabel,
    required this.count,
  });

  final String title;
  final String subtitleLabel;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$subtitleLabel · $count',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey.shade900,
                  ),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: AppTheme.primaryBlue.withValues(alpha: 0.25),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
