import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../../../controllers/chapter_controller.dart';
import '../../../core/responsive_helper.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../models/chapter_model.dart';
import '../../../models/topic_content_data.dart';
import '../../../models/topics_model.dart';
import '../models/chapter_models.dart';
import '../service/highlight_service.dart';
import 'package:get/get.dart';

const int ANIMATION_DURATION = 1300;

class ReadChapterDynamic extends StatefulWidget {
  final ChapterModel chapter;

  const ReadChapterDynamic({super.key, required this.chapter});

  @override
  State<ReadChapterDynamic> createState() => _ReadChapterDynamicState();
}

class _ReadChapterDynamicState extends State<ReadChapterDynamic>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ThemeController themeController = Get.put(ThemeController());
  final ChapterController chapterController = Get.put(ChapterController());
  final GlobalKey<_TopicReaderViewWithHighlightState> _readerKey =
      GlobalKey<_TopicReaderViewWithHighlightState>();
  TopicModel? _currentTopic;
  TopicContentData? _topicContentData;
  bool _isLoadingTopicContent = false;
  TopicData? _previousTopicData;
  bool _isTopicAnimating = false;
  bool _topicAnimationForward = true;
  AnimationController? _topicAnimController;

  // Performance optimization
  late final int _animationDuration;

  @override
  void initState() {
    super.initState();

    // Use configured duration
    _animationDuration = ANIMATION_DURATION;

    if (kDebugMode) {
      print('🎬 Animation Duration: ${_animationDuration}ms');
      _printDeviceInfo();
    }

    _topicAnimController = AnimationController(
      duration: Duration(milliseconds: _animationDuration),
      vsync: this,
    );
    _loadInitialChapter();
  }

  void _printDeviceInfo() {
    try {
      final view = WidgetsBinding.instance.platformDispatcher.views.first;
      final size = view.physicalSize;
      final devicePixelRatio = view.devicePixelRatio;
      final logicalWidth = size.width / devicePixelRatio;
      final logicalHeight = size.height / devicePixelRatio;
      final refreshRate = view.display.refreshRate;

      print('📱 Device Info:');
      print(
        '  - Screen: ${logicalWidth.toStringAsFixed(0)}x${logicalHeight.toStringAsFixed(0)} dp',
      );
      print('  - Pixel Ratio: ${devicePixelRatio.toStringAsFixed(1)}x');
      print('  - Refresh Rate: ${refreshRate.toStringAsFixed(0)} Hz');
    } catch (e) {
      print('⚠️ Could not read device info: $e');
    }
  }

  @override
  void dispose() {
    _topicAnimController?.dispose();
    super.dispose();
  }

  Future<void> _loadInitialChapter() async {
    await chapterController.loadChaptersTopics(widget.chapter.chapterId);
    if (chapterController.chaptersTopics.isNotEmpty) {
      await _onTopicSelected(chapterController.chaptersTopics.first);

      // ✅ Show tutorial only on first launch
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final prefs = await SharedPreferences.getInstance();
        final bool hasSeenTutorial =
            prefs.getBool('has_seen_reader_tutorial') ?? false;

        if (!hasSeenTutorial) {
          _readerKey.currentState?.showPageTutorial();
          await prefs.setBool('has_seen_reader_tutorial', true);
        }
      });
    }
  }

  Future<void> _onTopicSelected(
    TopicModel topic, {
    bool isForward = true,
  }) async {
    if (_currentTopic == null) {
      setState(() {
        _currentTopic = topic;
        _isLoadingTopicContent = true;
      });

      await chapterController.loadChaptersTopicsContant(
        topic.topicId.toString(),
      );

      if (mounted) {
        setState(() {
          _topicContentData = chapterController.topicContentData;
          _isLoadingTopicContent = false;
        });
      }
      return;
    }

    _previousTopicData ??= _mapApiTopic(_currentTopic, _topicContentData);

    setState(() => _topicAnimationForward = isForward);

    await chapterController.loadChaptersTopicsContant(topic.topicId.toString());

    if (!mounted) return;

    setState(() {
      _currentTopic = topic;
      _topicContentData = chapterController.topicContentData;
      _isTopicAnimating = true;
    });

    _topicAnimController?.reset();
    await _topicAnimController?.forward();

    if (mounted) {
      setState(() {
        _isTopicAnimating = false;
        _previousTopicData = null;
      });
    }
  }

  Future<void> _onChapterChanged(int chapterId) async {
    if (_currentTopic != null) {
      _previousTopicData = _mapApiTopic(_currentTopic, _topicContentData);
    }

    await chapterController.loadChaptersTopics(chapterId);

    if (chapterController.chaptersTopics.isEmpty) return;

    await _onTopicSelected(
      chapterController.chaptersTopics.first,
      isForward: true,
    );
  }

  void _showChapterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Obx(() {
        if (chapterController.chapters.isEmpty) {
          return const Center(child: Text("No Chapters Found"));
        }

        return _buildChapterList(chapterController.chapters);
      }),
    );
  }

  Widget _buildChapterList(List<ChapterModel> chapters) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Select Chapter",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: chapters.length,
              itemBuilder: (context, index) {
                final chapter = chapters[index];
                final isCurrentChapter =
                    chapter.chapterId == _currentTopic?.chapterId;

                return ListTile(
                  title: Text(
                    chapter.title,
                    style: TextStyle(
                      fontWeight: isCurrentChapter
                          ? FontWeight.bold
                          : FontWeight.w600,
                    ),
                  ),
                  trailing: isCurrentChapter
                      ? const Icon(Icons.check_circle, color: Colors.blue)
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    _onChapterChanged(chapter.chapterId);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showTopicSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Obx(() {
        if (chapterController.isLoadingChaptersTopics.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (chapterController.chaptersTopics.isEmpty) {
          return const Center(child: Text("No Topics Found"));
        }

        return _buildTopicList(chapterController.chaptersTopics);
      }),
    );
  }

  Widget _buildTopicList(List<TopicModel> topics) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Chapter Topics",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                final isCurrentTopic = topic.topicId == _currentTopic?.topicId;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isCurrentTopic
                        ? Colors.green
                        : Colors.blue,
                    child: Text(
                      topic.number.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    topic.title,
                    style: TextStyle(
                      fontWeight: isCurrentTopic
                          ? FontWeight.bold
                          : FontWeight.w600,
                    ),
                  ),
                  trailing: isCurrentTopic
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    _onTopicSelected(topic);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TopicData activeTopic = _mapApiTopic(
      _currentTopic,
      _topicContentData,
    );

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        _readerKey.currentState?.dismissTutorial();
        Get.back();
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: themeController.backgroundColor,
          appBar: _buildAppBar(),
          endDrawer: _buildEndDrawer(activeTopic),
          body: (_currentTopic == null || _isLoadingTopicContent)
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    _buildTopicHeader(),
                    Expanded(
                      child: _isTopicAnimating && _previousTopicData != null
                          ? Stack(
                              children: [
                                TopicReaderViewWithHighlight(
                                  key: _readerKey, // ← ADD
                                  topic: activeTopic,
                                  chapterId: _currentTopic!.chapterId,
                                  topicId: _currentTopic!.topicId,
                                  onNextTopic: _onNextTopic,
                                  onPreviousTopic: _onPreviousTopic,
                                ),
                                BookPageTurnAnimation(
                                  controller: _topicAnimController!,
                                  isForward: _topicAnimationForward,
                                  child: _buildStaticSpiralPage(
                                    _previousTopicData!,
                                  ),
                                ),
                              ],
                            )
                          : TopicReaderViewWithHighlight(
                              key: _readerKey, // ← ADD
                              topic: activeTopic,
                              chapterId: _currentTopic!.chapterId,
                              topicId: _currentTopic!.topicId,
                              onNextTopic: _onNextTopic,
                              onPreviousTopic: _onPreviousTopic,
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildStaticSpiralPage(TopicData topicData) {
    if (topicData.pages.isEmpty) {
      return Container(
        color: Colors.white,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      );
    }

    final lastPage = topicData.pages.last;
    final int lastIndex = topicData.pages.length - 1;
    final horizontalPadding = ResponsiveHelper.getHorizontalPadding(context);
    final isTablet = ResponsiveHelper.isTablet(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const SizedBox(width: 24),
                        Expanded(
                          child: Container(
                            color: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                              vertical: 30,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: lastPage.blocks.map<Widget>((block) {
                                return _buildStaticContentBlock(block);
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: isTablet ? 70 : 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: Colors.grey.shade100),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          onPressed: null,
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: isTablet ? 22 : 18,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        Text(
                          "PAGE ${lastIndex + 1} / ${topicData.pages.length}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                            fontSize: isTablet ? 14 : 12,
                          ),
                        ),
                        IconButton(
                          onPressed: null,
                          icon: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: isTablet ? 22 : 18,
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Always show spiral binding (it's part of the design)
          Positioned(
            left: 0,
            top: 0,
            bottom: 60,
            width: 24,
            child: CustomPaint(painter: SpiralBindingPainter(isLeftSide: true)),
          ),
          Positioned(
            left: 23,
            top: 0,
            bottom: 60,
            child: Container(
              width: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.grey.shade400,
                    Colors.grey.shade300,
                    Colors.grey.shade400,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaticContentBlock(dynamic block) {
    switch (block.type) {
      case ContentBlockType.header:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            block.content,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(context, 22, 26),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2B3A42),
              fontFamily: 'Georgia',
            ),
          ),
        );
      case ContentBlockType.description:
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Text(
            block.content,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(context, 16, 18),
              height: 1.7,
              color: const Color(0xFF2D2D2D),
              fontFamily: 'Georgia',
            ),
          ),
        );
      case ContentBlockType.figure:
        return _buildStaticFigure(block);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStaticFigure(dynamic block) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: Image.network(
              block.imagePath!,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 150,
                  color: Colors.grey.shade200,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => Image.network(
                'http://71.87.5.35/eduresponsive_PreLive/ClientBin/certImages/1560973341-FIG.3-01%20New.jpg',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  height: 150,
                  color: Colors.grey.shade200,
                  child: const Center(child: Icon(Icons.image_not_supported)),
                ),
              ),
            ),
          ),
        ),
        if (block.imageCaption != null && block.imageCaption!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            block.imageCaption!,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              fontSize: ResponsiveHelper.getFontSize(context, 13, 15),
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: themeController.appBarBgColor,
      foregroundColor: Colors.white,
      title: Obx(() {
        final currentChapter = chapterController.chapters.firstWhereOrNull(
          (c) => c.chapterId == _currentTopic?.chapterId,
        );
        return Text(
          currentChapter?.title ?? widget.chapter.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        );
      }),
      actions: [
        if (_currentTopic != null &&
            _topicContentData != null &&
            _topicContentData!.images.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.image_search_rounded, color: Colors.white),
            tooltip: 'Related Images',
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        Obx(() {
          if (chapterController.chapters.isEmpty) return const SizedBox();

          return IconButton(
            icon: const Icon(Icons.menu_book_rounded),
            tooltip: 'Select Chapter',
            onPressed: () => _showChapterSheet(context),
          );
        }),
      ],
    );
  }

  Widget _buildTopicHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _currentTopic!.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: themeController.textColorDark,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          FloatingActionButton.small(
            heroTag: "topics_btn",
            backgroundColor: Colors.blue,
            onPressed: () => _showTopicSheet(context),
            child: const Icon(Icons.list, color: Colors.white),
          ),
        ],
      ),
    );
  }

  int get _currentTopicIndex {
    return chapterController.chaptersTopics.indexWhere(
      (t) => t.topicId == _currentTopic?.topicId,
    );
  }

  void _onNextTopic() {
    final idx = _currentTopicIndex;
    if (idx < 0 || idx >= chapterController.chaptersTopics.length - 1) return;
    _onTopicSelected(
      chapterController.chaptersTopics[idx + 1],
      isForward: true,
    );
  }

  void _onPreviousTopic() {
    final idx = _currentTopicIndex;
    if (idx <= 0) return;
    _onTopicSelected(
      chapterController.chaptersTopics[idx - 1],
      isForward: false,
    );
  }

  Widget _buildEndDrawer(TopicData activeTopic) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
      ),
      child: ChapterRelatedImagesWidget(currentTopic: activeTopic),
    );
  }

  List<String> _parseXmlContent(String xml) {
    final List<String> paragraphs = [];
    final paragraphRegex = RegExp(
      r'<Paragraph[^>]*>(.*?)</Paragraph>',
      dotAll: true,
    );
    final runTextRegex = RegExp(
      r'<Run[^>]*\sText\s*=\s*"([^"]*)"',
      dotAll: true,
    );

    for (final pMatch in paragraphRegex.allMatches(xml)) {
      final paragraphBody = pMatch.group(1) ?? '';
      final StringBuffer sb = StringBuffer();

      for (final rMatch in runTextRegex.allMatches(paragraphBody)) {
        sb.write(rMatch.group(1) ?? '');
      }

      final line = sb.toString().trim();
      if (line.isNotEmpty) paragraphs.add(line);
    }

    return paragraphs;
  }

  TopicData _mapApiTopic(TopicModel? topic, TopicContentData? contentData) {
    final String title = topic?.title ?? '';

    if (contentData == null || contentData.texts.isEmpty) {
      return TopicData(title: title, pages: [], relatedImages: []);
    }

    final List<String> allLines = [];
    for (final topicText in contentData.texts) {
      final raw = (topicText.content ?? '').trim();
      if (raw.isEmpty) continue;

      if (raw.contains('<Paragraph') || raw.contains('<Section')) {
        allLines.addAll(_parseXmlContent(raw));
      } else {
        for (final line in raw.split('\n')) {
          final trimmed = line.trim();
          if (trimmed.isNotEmpty) allLines.add(trimmed);
        }
      }
    }

    final List<ContentBlock> allBlocks = [];
    final List<String> pendingBody = [];

    void flushBody() {
      if (pendingBody.isEmpty) return;
      allBlocks.add(ContentBlock.description(pendingBody.join('\n')));
      pendingBody.clear();
    }

    for (final line in allLines) {
      final lineForMatch = line.trimLeft();

      final figMatch = RegExp(
        r'^(FIG(?:URE)?\.?\s*\d{1,3}[-–—]\d{1,3})',
        caseSensitive: false,
      ).firstMatch(lineForMatch);

      if (figMatch != null) {
        flushBody();
        final figTitle = figMatch.group(1)!.trim();

        String? imagePath;

        if (contentData.images.isNotEmpty) {
          final normalizedFigTitle = figTitle
              .replaceAll(RegExp(r'[\s.]'), '')
              .toUpperCase();

          final matchingImage = contentData.images.firstWhereOrNull((img) {
            final normalizedImgTitle = img.title
                .trim()
                .replaceAll(RegExp(r'[\s.]'), '')
                .toUpperCase();
            return normalizedImgTitle == normalizedFigTitle ||
                normalizedImgTitle.contains(normalizedFigTitle) ||
                normalizedFigTitle.contains(normalizedImgTitle);
          });

          if (matchingImage != null) {
            imagePath = matchingImage.path;
          }
        }

        imagePath ??=
            '${figTitle.replaceAll(RegExp(r'FIGURE', caseSensitive: false), 'FIG').replaceAll(RegExp(r'\s+'), '.').toUpperCase()}.jpg';

        allBlocks.add(
          ContentBlock.figure(
            path:
                'http://71.87.5.35/eduresponsive_PreLive/ClientBin/certImages/$imagePath',
            caption: line,
          ),
        );
        continue;
      }

      final bool isBullet =
          line.startsWith('•') || line.startsWith('-') || line.startsWith('–');
      final bool isShort = line.length <= 60;

      if (isShort && !isBullet) {
        flushBody();
        allBlocks.add(ContentBlock.header(line));
      } else {
        pendingBody.add(line);
      }
    }

    flushBody();

    const int linesPerPage = 10;
    const int charsPerLine = 48;

    int estimateLines(String text) =>
        (text.length / charsPerLine).ceil().clamp(1, 999);

    final List<ContentBlock> splitBlocks = [];
    for (final block in allBlocks) {
      if (block.type != ContentBlockType.description) {
        splitBlocks.add(block);
        continue;
      }

      final lines = block.content.split('\n');
      final List<String> chunk = [];
      int chunkLines = 0;

      for (final line in lines) {
        final lineWrapped = estimateLines(line);

        if (chunkLines + lineWrapped > linesPerPage && chunk.isNotEmpty) {
          splitBlocks.add(ContentBlock.description(chunk.join('\n')));
          chunk.clear();
          chunkLines = 0;
        }

        chunk.add(line);
        chunkLines += lineWrapped;
      }

      if (chunk.isNotEmpty) {
        splitBlocks.add(ContentBlock.description(chunk.join('\n')));
      }
    }

    final List<ContentPage> pages = [];
    List<ContentBlock> currentPageBlocks = [];
    int currentLines = 0;

    for (final block in splitBlocks) {
      final int blockLines = block.type == ContentBlockType.header
          ? 2
          : block.type == ContentBlockType.figure
          ? 8
          : estimateLines(block.content);

      if (currentLines + blockLines > linesPerPage &&
          currentPageBlocks.isNotEmpty) {
        pages.add(ContentPage(blocks: currentPageBlocks));
        currentPageBlocks = [];
        currentLines = 0;
      }

      currentPageBlocks.add(block);
      currentLines += blockLines;
    }

    if (currentPageBlocks.isNotEmpty) {
      pages.add(ContentPage(blocks: currentPageBlocks));
    }

    return TopicData(
      title: title,
      pages: pages,
      relatedImages: contentData.images
          .map(
            (img) => FigureData(
              imagePath:
                  'http://71.87.5.35/eduresponsive_PreLive/ClientBin/certImages/${img.path}',
              title: img.title,
            ),
          )
          .toList(),
    );
  }
}

class SpiralBindingPainter extends CustomPainter {
  final bool isLeftSide;

  SpiralBindingPainter({this.isLeftSide = true});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final x = isLeftSide ? 8.0 : size.width - 8.0;
    final spiralCount = (size.height / 40).floor();
    final spacing = size.height / spiralCount;

    for (int i = 0; i < spiralCount; i++) {
      final y = spacing * i + spacing / 2;
      canvas.drawCircle(Offset(x + 1, y + 1), 4, shadowPaint);
      canvas.drawCircle(Offset(x, y), 4, paint);

      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x - 1, y - 1), 1.5, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PageTurnCurve extends Curve {
  @override
  double transform(double t) => 0.5 - (math.cos(math.pi * t) / 2);
}

class BookPageTurnAnimation extends StatelessWidget {
  final Widget child;
  final AnimationController controller;
  final bool isForward;

  const BookPageTurnAnimation({
    super.key,
    required this.child,
    required this.controller,
    required this.isForward,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = controller.value;
        final curvedValue = _PageTurnCurve().transform(value);

        // Always use full 3D animation
        return _buildPageTurnAnimation(curvedValue, child);
      },
      child: child,
    );
  }

  Widget _buildPageTurnAnimation(double curvedValue, Widget? child) {
    final rotationY = isForward
        ? -math.pi * (2 - curvedValue)
        : math.pi * (1 - curvedValue);

    final opacity = _calculateOpacity(curvedValue, isForward);
    final scale = _calculateScale(curvedValue, isForward);
    final shadowBlur = 8.0 + (math.sin(curvedValue * math.pi) * 30.0);
    final shadowOpacity = 0.12 + (math.sin(curvedValue * math.pi) * 0.28);
    final shadowOffset = _calculateShadowOffset(curvedValue, isForward);
    final perspective = 0.0008 + (math.sin(curvedValue * math.pi) * 0.0004);

    return Transform(
      alignment: Alignment.centerLeft,
      transform: Matrix4.identity()
        ..setEntry(3, 2, perspective)
        ..rotateY(rotationY)
        ..scale(scale, scale),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: shadowOpacity),
              blurRadius: shadowBlur,
              offset: shadowOffset,
              spreadRadius: 0.5,
            ),
          ],
        ),
        child: Stack(
          children: [
            Opacity(opacity: opacity.clamp(0.0, 1.0), child: child),
            if (curvedValue > 0.05 && curvedValue < 0.95)
              _buildPageCurlGradient(curvedValue, isForward),
            if (curvedValue > 0.3 && curvedValue < 0.7)
              _buildPageEdgeHighlight(curvedValue, isForward),
          ],
        ),
      ),
    );
  }

  double _calculateOpacity(double progress, bool isForward) {
    if (isForward) {
      if (progress < 0.2) return 1.0 - (progress * 0.4);
      if (progress < 0.5) return 0.92 - ((progress - 0.2) * 0.8);
      if (progress < 0.8) return 0.68 - ((progress - 0.5) * 1.0);
      return 0.38 - ((progress - 0.8) * 1.9);
    } else {
      if (progress < 0.2) return 0.0 + (progress * 2.0);
      if (progress < 0.5) return 0.4 + ((progress - 0.2) * 1.0);
      if (progress < 0.8) return 0.7 + ((progress - 0.5) * 0.7);
      return 0.91 + ((progress - 0.8) * 0.45);
    }
  }

  double _calculateScale(double progress, bool isForward) {
    final scaleCurve = math.sin(progress * math.pi);
    return isForward ? 1.0 - (scaleCurve * 0.001) : 1.0 + (scaleCurve * 0.001);
  }

  Offset _calculateShadowOffset(double progress, bool isForward) {
    final curlProgress = math.sin(progress * math.pi);
    return isForward
        ? Offset(-curlProgress * 15, 6 + (curlProgress * 10))
        : Offset(curlProgress * 15, 6 + (curlProgress * 10));
  }

  Widget _buildPageCurlGradient(double progress, bool isForward) {
    final curlIntensity = math.sin(progress * math.pi);

    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: isForward ? Alignment.centerRight : Alignment.centerLeft,
            end: isForward ? Alignment.centerLeft : Alignment.centerRight,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(curlIntensity * 0.12),
              Colors.black.withOpacity(curlIntensity * 0.20),
              Colors.white.withOpacity(curlIntensity * 0.08),
            ],
            stops: const [0.0, 0.4, 0.75, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _buildPageEdgeHighlight(double progress, bool isForward) {
    final edgeIntensity = math.sin(progress * math.pi);

    return Positioned(
      left: isForward ? null : 0,
      right: isForward ? 0 : null,
      top: 0,
      bottom: 60,
      width: 3,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withOpacity(edgeIntensity * 0.6),
              Colors.white.withOpacity(edgeIntensity * 0.4),
              Colors.white.withOpacity(edgeIntensity * 0.6),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }
}

class TopicReaderViewWithHighlight extends StatefulWidget {
  final TopicData topic;
  final int chapterId;
  final int topicId;
  final VoidCallback? onNextTopic;
  final VoidCallback? onPreviousTopic;
  final VoidCallback? onTutorialFinished; // ← ADD THIS

  const TopicReaderViewWithHighlight({
    super.key,
    required this.topic,
    required this.chapterId,
    required this.topicId,
    this.onNextTopic,
    this.onPreviousTopic,
    this.onTutorialFinished,
  });

  @override
  State<TopicReaderViewWithHighlight> createState() =>
      _TopicReaderViewWithHighlightState();
}

class _TopicReaderViewWithHighlightState
    extends State<TopicReaderViewWithHighlight>
    with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  int _nextPage = 0;
  final HighlightService _highlightService = HighlightService();
  List<TextHighlight> _highlights = [];
  final Color _selectedHighlightColor = Colors.yellow;

  final GlobalKey _prevPageKey = GlobalKey();
  final GlobalKey _nextPageKey = GlobalKey();
  final GlobalKey _pageCounterKey = GlobalKey();
  final GlobalKey _swipeAreaKey = GlobalKey();

  late TutorialCoachMark _pageTutorial;
  late AnimationController _animationController;
  bool _isAnimating = false;
  bool _isForward = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: ANIMATION_DURATION),
      vsync: this,
    );
    _loadHighlights();
  }

  @override
  void didUpdateWidget(covariant TopicReaderViewWithHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chapterId != widget.chapterId ||
        oldWidget.topicId != widget.topicId) {
      // Clear highlights immediately so old topic's highlights don't flash
      setState(() {
        _highlights = [];
        _currentPage = 0; // reset page back to first page
        _nextPage = 0;
        _isAnimating = false;
      });
      _loadHighlights(); // load highlights for the new topic
    }
  }

  void showPageTutorial() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initPageTutorial(startIndex: 0);
      _pageTutorial.show(context: context);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadHighlights() async {
    final highlights = await _highlightService.loadHighlightsForTopic(
      chapterId: widget.chapterId,
      topicId: widget.topicId,
    );
    if (mounted) setState(() => _highlights = highlights);
  }

  void _changePage(int direction) {
    if (_isAnimating) return;

    final totalPages = widget.topic.pages.length;
    final newPage = _currentPage + direction;

    if (newPage < 0 || newPage >= totalPages) {
      return;
    }

    setState(() {
      _isAnimating = true;
      _isForward = direction > 0;
      _nextPage = newPage;
    });

    _animationController.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() {
          _currentPage = _nextPage;
          _isAnimating = false;
        });
        _animationController.reset();
      }
    });
  }

  void _handleSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    const threshold = 500;

    if (velocity < -threshold) {
      _changePage(1);
    } else if (velocity > threshold) {
      _changePage(-1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.topic.pages.isEmpty) {
      return const Center(child: Text("No Content"));
    }

    return GestureDetector(
      onHorizontalDragEnd: _handleSwipe,
      child: Stack(
        children: [
          _buildSpiralPage(
            _isAnimating && _isForward ? _nextPage : _currentPage,
            false,
          ),
          if (_isAnimating)
            BookPageTurnAnimation(
              controller: _animationController,
              isForward: _isForward,
              child: _buildSpiralPage(
                _isForward ? _currentPage : _nextPage,
                true,
              ),
            ),

          // Center(child: SizedBox(key: _swipeAreaKey, width: 300, height: 300)),
        ],
      ),
    );
  }

  Widget _buildSpiralPage(int index, bool isAnimating) {
    if (index < 0 || index >= widget.topic.pages.length) {
      return Container(
        color: Colors.white,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      );
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(2, 0, 15, 12),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isAnimating ? 0.25 : 0.15),
                    blurRadius: isAnimating ? 25 : 15,
                    offset: Offset(0, isAnimating ? 10 : 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const SizedBox(width: 24),
                          Expanded(
                            child: _buildPageContent(
                              widget.topic.pages[index],
                              index,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildBottomBar(index),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 60,
            width: 24,
            child: CustomPaint(painter: SpiralBindingPainter(isLeftSide: true)),
          ),
          Positioned(
            left: 23,
            top: 0,
            bottom: 60,
            child: Container(
              width: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.grey.shade400,
                    Colors.grey.shade300,
                    Colors.grey.shade400,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(int index) {
    final isTablet = ResponsiveHelper.isTablet(context);

    return Container(
      height: isTablet ? 70 : 60,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            onPressed: (index > 0 && !_isAnimating)
                ? () => _changePage(-1)
                : null,
            key: _prevPageKey,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: isTablet ? 22 : 18,
              color: (index > 0 && !_isAnimating)
                  ? Colors.black
                  : Colors.grey.shade300,
            ),
          ),
          KeyedSubtree(
            child: Text(
              key: _pageCounterKey,
              "PAGE ${index + 1} / ${widget.topic.pages.length}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black54,
                fontSize: isTablet ? 14 : 12,
              ),
            ),
          ),
          IconButton(
            key: _nextPageKey,
            onPressed: (index < widget.topic.pages.length - 1 && !_isAnimating)
                ? () => _changePage(1)
                : null,
            icon: Icon(
              Icons.arrow_forward_ios_rounded,
              size: isTablet ? 22 : 18,
              color: (index < widget.topic.pages.length - 1 && !_isAnimating)
                  ? Colors.black
                  : Colors.grey.shade300,
            ),
          ),
        ],
      ),
    );
  }

  void _initPageTutorial({int startIndex = 0}) {
    final allTargets = [
      TargetFocus(
        identify: 'nextPage',
        keyTarget: _nextPageKey,
        shape: ShapeLightFocus.Circle,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) => _buildTip(
              icon: Icons.arrow_forward_ios_rounded,
              title: 'Next Page',
              body: 'Tap the button to go to next page.',
              controller: controller,
            ),
          ),
        ],
      ),

      TargetFocus(
        identify: 'prevPage',
        keyTarget: _prevPageKey,
        shape: ShapeLightFocus.Circle,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) => _buildTip(
              icon: Icons.arrow_back_ios_new_rounded,
              title: 'Previous Page',
              body: 'Tap the button to go back.',
              controller: controller,
            ),
          ),
        ],
      ),

      TargetFocus(
        identify: 'swipeArea',
        keyTarget: _swipeAreaKey,
        shape: ShapeLightFocus.Circle,
        enableTargetTab: false,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) => Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.swipe_rounded,
                        color: Colors.blue,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Swipe to Turn Pages',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _swipeChip(
                        icon: Icons.arrow_back_ios_rounded,
                        label: '← Prev',
                        color: Colors.blueAccent,
                      ),
                      const SizedBox(width: 8),
                      _swipeChip(
                        icon: Icons.arrow_forward_ios_rounded,
                        label: 'Next →',
                        color: Colors.deepPurpleAccent,
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: controller.next,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 16,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Done',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ];

    // ✅ Slice targets from startIndex so tutorial resumes at correct step
    final targets = allTargets.sublist(startIndex);

    _pageTutorial = TutorialCoachMark(
      onClickTarget: (target) {
        if (target.identify == 'nextPage') {
          _pageTutorial.finish();
          Future.delayed(const Duration(milliseconds: 80), () {
            _changePage(1);
          });
          // ✅ After next page flip, resume tutorial at prevPage (index 1)
          Future.delayed(Duration(milliseconds: ANIMATION_DURATION + 300), () {
            if (mounted) {
              _initPageTutorial(startIndex: 1); // start at prevPage
              _pageTutorial.show(context: context);
            }
          });
        } else if (target.identify == 'prevPage') {
          if (_currentPage <= 0) {
            // can't go back, just advance tutorial to swipe step
            _pageTutorial.next();
            return;
          }
          _pageTutorial.finish();
          Future.delayed(const Duration(milliseconds: 80), () {
            _changePage(-1);
          });
          // ✅ After prev page flip, resume tutorial at swipeArea (index 2)
          Future.delayed(Duration(milliseconds: ANIMATION_DURATION + 300), () {
            if (mounted) {
              _initPageTutorial(startIndex: 2); // start at swipeArea
              _pageTutorial.show(context: context);
            }
          });
        }
      },
      targets: targets,
      colorShadow: Colors.black,
      opacityShadow: 0.7,
      paddingFocus: 8,
      textSkip: 'SKIP',
      textStyleSkip: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _swipeChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip({
    required IconData icon,
    required String title,
    required String body,
    required TutorialCoachMarkController controller,
    bool isLast = false,
    VoidCallback? onTargetTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue, size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ✅ "Try it" button that performs the real action
              if (onTargetTap != null)
                TextButton.icon(
                  onPressed: () {
                    onTargetTap(); // perform page change
                    controller.next(); // advance tutorial
                  },
                  icon: const Icon(
                    Icons.touch_app,
                    color: Colors.orange,
                    size: 16,
                  ),
                  label: const Text(
                    'Try it',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.next,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isLast) ...[
                        const Text(
                          'Next',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blue,
                          size: 12,
                        ),
                      ] else ...[
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(dynamic page, int pageIndex) {
    final horizontalPadding = ResponsiveHelper.getHorizontalPadding(context);
    return ClipRect(
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: page.blocks
              .asMap()
              .entries
              .map<Widget>(
                (entry) =>
                    _buildContentBlock(entry.value, pageIndex, entry.key),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildContentBlock(dynamic block, int pageIndex, int blockIndex) {
    switch (block.type) {
      case ContentBlockType.header:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildHighlightableText(
            block.content,
            pageIndex,
            blockIndex,
            TextStyle(
              fontSize: ResponsiveHelper.getFontSize(context, 22, 26),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2B3A42),
              fontFamily: 'Georgia',
            ),
          ),
        );

      case ContentBlockType.description:
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: _buildHighlightableText(
            block.content,
            pageIndex,
            blockIndex,
            TextStyle(
              fontSize: ResponsiveHelper.getFontSize(context, 16, 18),
              height: 1.7,
              color: const Color(0xFF2D2D2D),
              fontFamily: 'Georgia',
            ),
          ),
        );

      case ContentBlockType.figure:
        return _buildFigure(block);

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFigure(dynamic block) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: Image.network(
              block.imagePath!,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 150,
                  color: Colors.grey.shade200,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Image.network(
                'http://71.87.5.35/eduresponsive_PreLive/ClientBin/certImages/1430078265-no-image.jpg',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 150,
                  color: Colors.grey.shade200,
                  child: const Center(child: Icon(Icons.image_not_supported)),
                ),
              ),
            ),
          ),
        ),
        if (block.imageCaption != null && block.imageCaption!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            block.imageCaption!,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              fontSize: ResponsiveHelper.getFontSize(context, 13, 15),
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHighlightableText(
    String text,
    int pageIndex,
    int blockIndex,
    TextStyle baseStyle,
  ) {
    final spans = _buildTextSpans(text, pageIndex, blockIndex, baseStyle);

    return SelectableText.rich(
      TextSpan(children: spans),
      contextMenuBuilder: (context, editableTextState) {
        return _buildContextMenu(
          context,
          editableTextState,
          text,
          pageIndex,
          blockIndex,
        );
      },
    );
  }

  List<TextSpan> _buildTextSpans(
    String text,
    int pageIndex,
    int blockIndex,
    TextStyle baseStyle,
  ) {
    final blockHighlights =
        _highlights
            .where(
              (h) => h.pageIndex == pageIndex && h.blockIndex == blockIndex,
            )
            .toList()
          ..sort((a, b) => a.startIndex.compareTo(b.startIndex));

    if (blockHighlights.isEmpty) {
      return [TextSpan(text: text, style: baseStyle)];
    }

    final List<TextSpan> spans = [];
    int cursor = 0;

    for (var highlight in blockHighlights) {
      if (highlight.startIndex >= text.length ||
          highlight.endIndex > text.length ||
          highlight.startIndex < 0 ||
          highlight.endIndex <= highlight.startIndex ||
          highlight.startIndex < cursor) {
        continue;
      }

      if (highlight.startIndex > cursor) {
        spans.add(
          TextSpan(
            text: text.substring(cursor, highlight.startIndex),
            style: baseStyle,
          ),
        );
      }

      spans.add(
        TextSpan(
          text: text.substring(highlight.startIndex, highlight.endIndex),
          style: baseStyle.copyWith(
            backgroundColor: highlight.color.withValues(alpha: 0.4),
          ),
        ),
      );

      cursor = highlight.endIndex;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: baseStyle));
    }

    return spans.isEmpty ? [TextSpan(text: text, style: baseStyle)] : spans;
  }

  Widget _buildContextMenu(
    BuildContext context,
    EditableTextState editableTextState,
    String fullText,
    int pageIndex,
    int blockIndex,
  ) {
    return AdaptiveTextSelectionToolbar(
      anchors: editableTextState.contextMenuAnchors,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black26)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildToolbarButton(
                icon: Icons.brush,
                color: Colors.black,
                onPressed: () => _handleHighlightAction(
                  fullText,
                  editableTextState,
                  pageIndex,
                  blockIndex,
                  isRemove: false,
                ),
              ),
              Container(width: 1, height: 30, color: Colors.grey.shade300),
              _buildToolbarButton(
                icon: Icons.format_clear,
                color: Colors.red,
                onPressed: () => _handleHighlightAction(
                  fullText,
                  editableTextState,
                  pageIndex,
                  blockIndex,
                  isRemove: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolbarButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return TextSelectionToolbarTextButton(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onPressed: onPressed,
      child: Icon(icon, size: 22, color: color),
    );
  }

  Future<void> _handleHighlightAction(
    String fullText,
    EditableTextState editableTextState,
    int pageIndex,
    int blockIndex, {
    required bool isRemove,
  }) async {
    final selection = editableTextState.textEditingValue.selection;

    if (!selection.isValid || selection.isCollapsed) {
      editableTextState.hideToolbar();
      return;
    }

    int start = math.min(selection.start, selection.end);
    int end = math.max(selection.start, selection.end);

    while (start < end && fullText[start] == ' ') start++;
    while (end > start && fullText[end - 1] == ' ') end--;

    if (start == end) {
      editableTextState.hideToolbar();
      return;
    }

    final overlaps = _highlights
        .where(
          (h) =>
              h.pageIndex == pageIndex &&
              h.blockIndex == blockIndex &&
              h.startIndex < end &&
              h.endIndex > start,
        )
        .toList();

    if (isRemove) {
      await _removeOverlappingHighlights(
        overlaps,
        fullText,
        start,
        end,
        pageIndex,
        blockIndex,
      );
    } else {
      await _addMergedHighlight(
        overlaps,
        fullText,
        start,
        end,
        pageIndex,
        blockIndex,
      );
    }

    editableTextState.userUpdateTextEditingValue(
      editableTextState.textEditingValue.copyWith(
        selection: const TextSelection.collapsed(offset: 0),
      ),
      SelectionChangedCause.toolbar,
    );
    editableTextState.hideToolbar();

    await _loadHighlights();
  }

  Future<void> _removeOverlappingHighlights(
    List<TextHighlight> overlaps,
    String fullText,
    int start,
    int end,
    int pageIndex,
    int blockIndex,
  ) async {
    for (var h in overlaps) {
      await _highlightService.removeHighlight(
        chapterId: h.chapterId,
        topicId: h.topicId,
        startIndex: h.startIndex,
        endIndex: h.endIndex,
      );

      if (h.startIndex < start) {
        final leftText = fullText.substring(h.startIndex, start);
        await _addHighlight(
          leftText,
          pageIndex,
          blockIndex,
          h.startIndex,
          start,
        );
      }

      if (h.endIndex > end) {
        final rightText = fullText.substring(end, h.endIndex);
        await _addHighlight(rightText, pageIndex, blockIndex, end, h.endIndex);
      }
    }
  }

  Future<void> _addMergedHighlight(
    List<TextHighlight> overlaps,
    String fullText,
    int start,
    int end,
    int pageIndex,
    int blockIndex,
  ) async {
    int newStart = start;
    int newEnd = end;

    for (var h in overlaps) {
      await _highlightService.removeHighlight(
        chapterId: h.chapterId,
        topicId: h.topicId,
        startIndex: h.startIndex,
        endIndex: h.endIndex,
      );
      newStart = math.min(newStart, h.startIndex);
      newEnd = math.max(newEnd, h.endIndex);
    }

    final newText = fullText.substring(newStart, newEnd);
    await _addHighlight(newText, pageIndex, blockIndex, newStart, newEnd);
  }

  Future<void> _addHighlight(
    String text,
    int pageIndex,
    int blockIndex,
    int start,
    int end,
  ) async {
    final highlight = TextHighlight(
      chapterId: widget.chapterId,
      topicId: widget.topicId,
      topicTitle: widget.topic.title,
      pageIndex: pageIndex,
      blockIndex: blockIndex,
      text: text,
      startIndex: start,
      endIndex: end,
      color: _selectedHighlightColor,
      createdAt: DateTime.now(),
    );

    await _highlightService.addHighlight(highlight);
  }

  void dismissTutorial() {
    try {
      _pageTutorial.finish();
    } catch (_) {}
  }
}

class ChapterRelatedImagesWidget extends StatelessWidget {
  final TopicData? currentTopic;

  const ChapterRelatedImagesWidget({super.key, this.currentTopic});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTablet(context);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          Expanded(
            child: currentTopic == null
                ? _buildShimmerGrid(isTablet)
                : currentTopic!.relatedImages.isEmpty
                ? _buildEmptyState()
                : _buildImageGrid(context, isTablet),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Related Figures",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context, bool isTablet) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 2 : 1,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: isTablet ? 1.15 : 1.4,
      ),
      itemCount: currentTopic!.relatedImages.length,
      itemBuilder: (context, index) {
        final item = currentTopic!.relatedImages[index];
        return _buildImageCard(context, item, index);
      },
    );
  }

  Widget _buildImageCard(BuildContext context, FigureData item, int index) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenGallery(
            images: currentTopic!.relatedImages,
            initialIndex: index,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.network(
                  item.imagePath,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(Icons.broken_image, size: 48),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, size: 72, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            "No related images available",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerGrid(bool isTablet) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 2 : 1,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: isTablet ? 1.15 : 1.4,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => _shimmerCard(),
    );
  }

  Widget _shimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class FullScreenGallery extends StatefulWidget {
  final List<FigureData> images;
  final int initialIndex;

  const FullScreenGallery({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<FullScreenGallery> {
  late PageController _controller;
  late int _currentIndex;
  late final ThemeController themeController = Get.put(ThemeController());

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65.0),
        child: AppBar(
          backgroundColor: themeController.appBarBgColor,
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            "${_currentIndex + 1} / ${widget.images.length}",
            style: const TextStyle(color: Colors.white),
          ),
          centerTitle: true,
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, i) => Center(
          child: InteractiveViewer(
            clipBehavior: Clip.none,
            minScale: 0.5,
            maxScale: 5.0,
            child: Image.network(
              widget.images[i].imagePath,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                        : null,
                    color: Colors.white,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Image.network(
                'http://71.87.5.35/eduresponsive_PreLive/ClientBin/certImages/1430078265-no-image.jpg',
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.broken_image,
                  size: 100,
                  color: Colors.white54,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
