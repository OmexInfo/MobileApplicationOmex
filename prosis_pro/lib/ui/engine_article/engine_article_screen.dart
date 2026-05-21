import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/articles/articles_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/theme/app_theme.dart';

// --- Global Constants (for colors and data) ---

const List<String> _categories = [
  'ALL',
  'Business',
  'Cleaning',
  'Engines',
  'Parts',
];

Color _categoryAccent(String? categoryName) {
  switch ((categoryName ?? '').trim()) {
    case 'Business':
      return const Color(0xFF1565C0);
    case 'Cleaning':
      return const Color(0xFF00897B);
    case 'Engines':
      return const Color(0xFFE65100);
    case 'Parts':
      return const Color(0xFF6A1B9A);
    default:
      return AppTheme.primaryBlue;
  }
}

// --- Reusable Components ---

/// Article row: accent stripe, category chip, title, date, PDF hint.
class _ArticleCard extends StatelessWidget {
  const _ArticleCard({
    required this.article,
    required this.categoryColor,
    this.onTap,
  });

  final ArticleItem article;
  final Color categoryColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final categoryLabel = article.categoryName ?? '—';
    final title = article.pdfCaption ?? '—';
    final dateRaw = article.createdAt?.split('T').first ?? '—';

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
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: categoryColor, width: 3)),
            ),
            padding: const EdgeInsets.fromLTRB(9, 6, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: categoryColor.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          categoryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                            color: categoryColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.15,
                          color: Colors.grey.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    FaIcon(
                      FontAwesomeIcons.calendar,
                      size: 10,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dateRaw,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
                    FaIcon(
                      FontAwesomeIcons.filePdf,
                      size: 11,
                      color: AppTheme.primaryButton,
                    ),
                    const SizedBox(width: 4),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticlesListHeader extends StatelessWidget {
  const _ArticlesListHeader({required this.label, required this.count});

  final String label;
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
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${appText(context, 'Articles')} · $count',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey.shade900,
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

// --- Global Filter Modal ---

class GlobalArticleFilter extends StatefulWidget {
  final String initialCategory;
  final String initialQuery;
  final Function(String category, String query) onApplyFilter;
  final VoidCallback onClearFilter;

  const GlobalArticleFilter({
    super.key,
    required this.initialCategory,
    required this.initialQuery,
    required this.onApplyFilter,
    required this.onClearFilter,
  });

  @override
  State<GlobalArticleFilter> createState() => _GlobalArticleFilterState();
}

class _GlobalArticleFilterState extends State<GlobalArticleFilter> {
  late String _selectedCategory;
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appText(context, 'ARTICLE SEARCH FILTER'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryBlue,
            ),
          ),
          const Divider(height: 24),

          // Category Dropdown
          _buildLabeledDropdown(
            label: appText(context, 'Category'),
            value: _selectedCategory,
            items: _categories,
            onChanged: (value) {
              setState(() {
                _selectedCategory = value!;
              });
            },
          ),
          const SizedBox(height: 12),

          // Article Title Search
          _buildLabeledTextField(
            label: appText(context, 'Article Title'),
            controller: _searchController,
          ),
          const SizedBox(height: 20),

          // Buttons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  widget.onClearFilter();
                  Navigator.pop(context);
                },
                child: Text(
                  appText(context, 'Clear Filter'),
                  style: TextStyle(fontSize: 13, color: AppTheme.primaryBlue),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  widget.onApplyFilter(
                    _selectedCategory,
                    _searchController.text.trim(),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryButton,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  appText(context, 'Apply Filter'),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Extracted function for the labeled dropdown
  Widget _buildLabeledDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: const BorderSide(color: Colors.grey, width: 1),
            ),
            isDense: true,
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                appText(context, item),
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildLabeledTextField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 14, color: Colors.black),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: const BorderSide(color: Colors.grey, width: 1),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            isDense: true,
            prefixIcon: SizedBox(
              width: 40,
              child: Center(
                child: FaIcon(
                  FontAwesomeIcons.magnifyingGlass,
                  color: Colors.grey,
                  size: 14,
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
          ),
        ),
      ],
    );
  }
}

// --- Main Screen ---

class EngineArticleScreen extends StatefulWidget {
  const EngineArticleScreen({super.key});

  @override
  State<EngineArticleScreen> createState() => _EngineArticleScreenState();
}

class _EngineArticleScreenState extends State<EngineArticleScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  // Centralized Global Search State
  String _searchCategory = 'ALL';
  String _searchQuery = '';
  String _latestCategory = 'ALL';
  String _latestQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showFilterModal() {
    final isSearchTab = _tabController.index == 0;
    final initialCategory = isSearchTab ? _searchCategory : _latestCategory;
    final initialQuery = isSearchTab ? _searchQuery : _latestQuery;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: GlobalArticleFilter(
            initialCategory: initialCategory,
            initialQuery: initialQuery,
            onApplyFilter: (category, query) {
              setState(() {
                if (isSearchTab) {
                  _searchCategory = category;
                  _searchQuery = query;
                } else {
                  _latestCategory = category;
                  _latestQuery = query;
                }
              });
            },
            onClearFilter: () {
              setState(() {
                if (isSearchTab) {
                  _searchCategory = 'ALL';
                  _searchQuery = '';
                } else {
                  _latestCategory = 'ALL';
                  _latestQuery = '';
                }
              });
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceVariantLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        title: Text(
          appText(context, 'Engine Article'),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: FaIcon(FontAwesomeIcons.arrowLeft, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        // ACTION BUTTON TO OPEN GLOBAL FILTER
        actions: [
          IconButton(
            icon: const FaIcon(
              FontAwesomeIcons.sliders,
              size: 20,
              fontWeight: FontWeight.normal,
              color: Colors.white,
            ),
            onPressed: _showFilterModal,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            isScrollable: false,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            tabs: [
              Tab(child: Text(appText(context, 'Search Results'))),
              Tab(child: Text(appText(context, 'Latest Articles'))),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Pass the global filter state to both tabs
          SearchResultsTab(
            categoryFilter: _searchCategory,
            queryFilter: _searchQuery,
          ),
          LatestArticlesTab(
            categoryFilter: _latestCategory,
            queryFilter: _latestQuery,
          ),
        ],
      ),
    );
  }
}

// --- Tab Views ---

class SearchResultsTab extends StatefulWidget {
  final String categoryFilter;
  final String queryFilter;

  const SearchResultsTab({
    super.key,
    required this.categoryFilter,
    required this.queryFilter,
  });

  @override
  State<SearchResultsTab> createState() => _SearchResultsTabState();
}

class _SearchResultsTabState extends State<SearchResultsTab> {
  List<ArticleItem> _articles = const [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  @override
  void didUpdateWidget(covariant SearchResultsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryFilter != widget.categoryFilter ||
        oldWidget.queryFilter != widget.queryFilter) {
      _loadArticles();
    }
  }

  Future<void> _loadArticles() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final hasFilter =
          widget.categoryFilter != 'ALL' ||
          widget.queryFilter.trim().isNotEmpty;
      final items = hasFilter
          ? await AppServices.articlesRepository.searchArticles(
              categoryName: widget.categoryFilter == 'ALL'
                  ? ''
                  : widget.categoryFilter,
              articleTitle: widget.queryFilter,
            )
          : await AppServices.articlesRepository.fetchArticles();
      if (!mounted) return;
      setState(() {
        _articles = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _articles = const [];
        _loading = false;
      });
    }
  }

  Future<void> _openArticle(ArticleItem article) async {
    final file = await AppServices.articlesRepository.fetchArticleFile(
      article.id ?? 0,
    );
    final fileUrl = file?.fileUrl?.trim();
    if (fileUrl == null || fileUrl.isEmpty) {
      _showSnackBar(appText(context, 'Unable to load article PDF.'));
      return;
    }
    String url = '${AppConfig.fileBaseUrl}${file!.fileUrl}';
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ArticlePdfViewerPage(
          title: article.pdfCaption?.trim().isNotEmpty == true
              ? article.pdfCaption!.trim()
              : appText(context, 'Engine Article'),
          url: url,
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _articles;
    return Column(
      children: [
        _ArticlesListHeader(
          label: appText(context, 'Search Results'),
          count: filteredList.length,
        ),
        if (_loading)
          const LinearProgressIndicator(minHeight: 3)
        else if (_errorMessage != null)
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadArticles,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    _errorMessage ?? 'Unable to load articles.',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ],
              ),
            ),
          )
        else if (filteredList.isEmpty)
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadArticles,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 28),
                children: [
                  SizedBox(height: MediaQuery.paddingOf(context).top + 48),
                  Image.asset(
                    'assets/images/engine_not_found.png',
                    height: 200,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    appText(context, 'No articles to display'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade900,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadArticles,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final article = filteredList[index];
                  return _ArticleCard(
                    article: article,
                    categoryColor: _categoryAccent(article.categoryName),
                    onTap: () => _openArticle(article),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class LatestArticlesTab extends StatefulWidget {
  final String categoryFilter;
  final String queryFilter;

  const LatestArticlesTab({
    super.key,
    required this.categoryFilter,
    required this.queryFilter,
  });

  @override
  State<LatestArticlesTab> createState() => _LatestArticlesTabState();
}

class _LatestArticlesTabState extends State<LatestArticlesTab> {
  List<ArticleItem> _articles = const [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final items = await AppServices.articlesRepository.fetchLatestArticles();
      if (!mounted) return;
      setState(() {
        _articles = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _articles = const [];
        _loading = false;
      });
    }
  }

  Future<void> _openArticle(ArticleItem article) async {
    final file = await AppServices.articlesRepository.fetchArticleFile(
      article.id ?? 0,
    );
    final fileUrl = file?.fileUrl?.trim();
    if (fileUrl == null || fileUrl.isEmpty) {
      _showSnackBar(appText(context, 'Unable to load article PDF.'));
      return;
    }
    String url = '${AppConfig.fileBaseUrl}${file!.fileUrl}';
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ArticlePdfViewerPage(
          title: article.pdfCaption?.trim().isNotEmpty == true
              ? article.pdfCaption!.trim()
              : appText(context, 'Engine Article'),
          url: url,
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  List<ArticleItem> get _filteredArticles {
    return _articles.where((article) {
      final category = article.categoryName ?? '';
      final title = article.pdfCaption ?? '';
      final categoryMatch =
          widget.categoryFilter == 'ALL' || category == widget.categoryFilter;
      final titleMatch = title.toLowerCase().contains(
        widget.queryFilter.toLowerCase(),
      );
      return categoryMatch && titleMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredArticles;
    return Column(
      children: [
        _ArticlesListHeader(
          label: appText(context, 'Latest Articles'),
          count: filteredList.length,
        ),
        if (_loading)
          const LinearProgressIndicator(minHeight: 3)
        else if (_errorMessage != null)
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadArticles,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    _errorMessage ?? 'Unable to load articles.',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ],
              ),
            ),
          )
        else if (filteredList.isEmpty)
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadArticles,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 28),
                children: [
                  SizedBox(height: MediaQuery.paddingOf(context).top + 48),
                  Image.asset(
                    'assets/images/engine_not_found.png',
                    height: 200,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    appText(context, 'No articles to display'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade900,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadArticles,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final article = filteredList[index];
                  return _ArticleCard(
                    article: article,
                    categoryColor: _categoryAccent(article.categoryName),
                    onTap: () => _openArticle(article),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ArticlePdfViewerPage extends StatefulWidget {
  const _ArticlePdfViewerPage({required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<_ArticlePdfViewerPage> createState() => _ArticlePdfViewerPageState();
}

class _ArticlePdfViewerPageState extends State<_ArticlePdfViewerPage> {
  String? _localPath;
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _downloadPdf();
  }

  Future<void> _downloadPdf() async {
    try {
      final uri = Uri.parse(widget.url);
      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/article_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      await file.writeAsBytes(response.bodyBytes);
      if (!mounted) return;
      setState(() {
        _localPath = file.path;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to open article PDF.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(appText(context, _errorMessage!)))
          : PDFView(
              filePath: _localPath!,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
            ),
    );
  }
}
