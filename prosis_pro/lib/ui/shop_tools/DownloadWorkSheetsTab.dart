import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/shop_tools/worksheet_download_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/theme/app_theme.dart';
import 'package:prosis_pro/ui/shop_tools/worksheet_pdf_storage.dart';

enum WorksheetSectionKind { printOnly, printEditable }

class DownloadWorkSheetsTab extends StatefulWidget {
  const DownloadWorkSheetsTab({super.key});

  @override
  State<DownloadWorkSheetsTab> createState() => _DownloadWorkSheetsTabState();
}

class _DownloadWorkSheetsTabState extends State<DownloadWorkSheetsTab> {
  List<WorksheetDownloadItem> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;

  static const Color _pageBg = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    _loadWorksheets();
  }

  Future<void> _loadWorksheets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await AppServices.shopToolsRepository
          .fetchDownloadWorksheets();
      if (!mounted) return;
      setState(() {
        _items = data;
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

  void _openPdfViewer(String name, String url, {String? initialFilePath}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PDFViewerPage(
          title: name,
          url: url,
          initialFilePath: initialFilePath,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTopHeader(context),
        Expanded(child: _buildMainContent(context)),
      ],
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    final count = _items.length;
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
                  'PDF templates',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _headerSubtitle(context),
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

  String _headerSubtitle(BuildContext context) {
    if (_isLoading) return 'Loading…';
    if (_errorMessage != null) return 'Could not load list';
    if (_items.isEmpty) return 'No templates yet';
    final n = _items.length;
    return '${appText(context, 'Articles')} · $n';
  }

  Widget _buildMainContent(BuildContext context) {
    if (_isLoading && _items.isEmpty) {
      return const ColoredBox(
        color: _pageBg,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppTheme.primaryBlue),
              SizedBox(height: 16),
              Text(
                'Loading worksheets…',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.onSurfaceVariantLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_errorMessage != null) {
      return ColoredBox(
        color: _pageBg,
        child: RefreshIndicator(
          color: AppTheme.primaryBlue,
          onRefresh: _loadWorksheets,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top + 24),
              FaIcon(
                FontAwesomeIcons.solidCloud,
                size: 56,
                color: Colors.red.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'Unable to load worksheets',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red.shade800,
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
                child: FilledButton.icon(
                  onPressed: _loadWorksheets,
                  icon: const FaIcon(FontAwesomeIcons.rotateRight),
                  label: Text(appText(context, 'Try again')),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryButton,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return ColoredBox(
        color: _pageBg,
        child: RefreshIndicator(
          color: AppTheme.primaryBlue,
          onRefresh: _loadWorksheets,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 32),
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top + 48),
              FaIcon(
                FontAwesomeIcons.folder,
                size: 52,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'No worksheet templates found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final printOnly = _items
        .where((item) => item.section == 'Print Only PDF')
        .toList();
    final printEditable = _items
        .where((item) => item.section == 'Print & Editable PDF')
        .toList();

    return ColoredBox(
      color: _pageBg,
      child: RefreshIndicator(
        color: AppTheme.primaryBlue,
        onRefresh: _loadWorksheets,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            10,
            8,
            10,
            12 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (printOnly.isNotEmpty)
                _buildSection(
                  context: context,
                  title: 'Print only',
                  subtitle: 'PDFs for printing',
                  kind: WorksheetSectionKind.printOnly,
                  items: printOnly,
                  accent: AppTheme.primaryBlue,
                ),
              if (printOnly.isNotEmpty && printEditable.isNotEmpty)
                const SizedBox(height: 16),
              if (printEditable.isNotEmpty)
                _buildSection(
                  context: context,
                  title: 'Print & editable',
                  subtitle: 'PDFs you can fill in',
                  kind: WorksheetSectionKind.printEditable,
                  items: printEditable,
                  accent: const Color(0xFF1565C0),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required String subtitle,
    required WorksheetSectionKind kind,
    required List<WorksheetDownloadItem> items,
    required Color accent,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppTheme.outlineLight.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, Color.lerp(accent, Colors.black, 0.08)!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: FaIcon(
                    kind == WorksheetSectionKind.printOnly
                        ? FontAwesomeIcons.print
                        : FontAwesomeIcons.marker,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    '${items.length}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final url = _resolveDefaultUrl(item);
              final name = item.label?.trim().isNotEmpty == true
                  ? item.label!.trim()
                  : 'Worksheet';
              final hasUrl = url != null && url.isNotEmpty;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < items.length - 1 ? 6 : 0,
                ),
                child: _buildWorksheetRow(
                  context: context,
                  name: name,
                  accent: accent,
                  enabled: hasUrl,
                  onOpen: hasUrl ? () => _openPdfViewer(name, url) : null,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWorksheetRow({
    required BuildContext context,
    required String name,
    required Color accent,
    required bool enabled,
    required VoidCallback? onOpen,
  }) {
    return Material(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onOpen : null,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accent, width: 3)),
          ),
          padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FaIcon(
                  FontAwesomeIcons.filePdf,
                  color: accent,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: enabled
                            ? Colors.grey.shade900
                            : Colors.grey.shade500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!enabled) ...[
                      const SizedBox(height: 2),
                      Text(
                        'File not available',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              FaIcon(
                FontAwesomeIcons.filePdf,
                size: 11,
                color:
                    enabled ? AppTheme.primaryButton : Colors.grey.shade400,
              ),
              const SizedBox(width: 4),
              Text(
                appText(context, 'View'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color:
                      enabled ? AppTheme.primaryButton : Colors.grey.shade400,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _resolveDefaultUrl(WorksheetDownloadItem item) {
    final englishUrl = _resolveUrl(item.english?.downloadUrl);
    if (englishUrl != null) return englishUrl;
    return _resolveUrl(item.spanish?.downloadUrl);
  }

  String? _resolveUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parsed = Uri.tryParse(raw);
    if (parsed == null) {
      return AppConfig.rewriteWorksheetPdfUrl(raw);
    }
    if (parsed.hasScheme) {
      return AppConfig.rewriteWorksheetPdfUrl(raw);
    }
    final base = AppConfig.apiBaseUri;
    if (base == null) {
      return AppConfig.rewriteWorksheetPdfUrl(raw);
    }
    return AppConfig.rewriteWorksheetPdfUrl(base.resolve(raw).toString());
  }
}

class PDFViewerPage extends StatefulWidget {
  final String title;
  final String url;
  final String? initialFilePath;

  const PDFViewerPage({
    super.key,
    required this.title,
    required this.url,
    this.initialFilePath,
  });

  @override
  State<PDFViewerPage> createState() => _PDFViewerPageState();
}

class _PDFViewerPageState extends State<PDFViewerPage> {
  String? _filePath;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _filePath = widget.initialFilePath;
    if (_filePath == null) {
      _loadFile();
    } else {
      _loading = false;
    }
  }

  Future<void> _loadFile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = await downloadWorksheetPdf(widget.url);
      if (!mounted) return;
      setState(() {
        _filePath = file.path;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Expanded(child: _buildBody())],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppTheme.primaryBlue),
            SizedBox(height: 16),
            Text(
              'Opening PDF…',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurfaceVariantLight,
              ),
            ),
          ],
        ),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(
                FontAwesomeIcons.fileImage,
                size: 48,
                color: Colors.red.shade300,
              ),
              const SizedBox(height: 12),
              Text(
                'Unable to load PDF.',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadFile,
                icon: const FaIcon(FontAwesomeIcons.rotateRight),
                label: Text(appText(context, 'Retry')),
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
    if (_filePath == null) {
      return Center(child: Text(appText(context, 'PDF not available.')));
    }
    return Padding(
      padding: const EdgeInsets.all(8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: SizedBox.expand(child: PDFView(filePath: _filePath!)),
        ),
      ),
    );
  }
}
