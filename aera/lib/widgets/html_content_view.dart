import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import '../core/theme/theme_controller.dart';

class HtmlContentView extends StatefulWidget {
  final String html;
  final int maxLines;
  final bool showReadMore;

  const HtmlContentView({
    super.key,
    required this.html,
    this.maxLines = 3,
    this.showReadMore = true,
  });

  @override
  State<HtmlContentView> createState() => _HtmlContentViewState();
}

class _HtmlContentViewState extends State<HtmlContentView> {
  bool _isExpanded = false;
  bool _showButton = true; // Always show button initially

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // HTML Content with smooth animation
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Html(
            data: widget.html,
            style: {
              "body": Style(
                fontSize: FontSize(14),
                lineHeight: LineHeight.number(1.5),
                color: themeController.textColorDark,
                padding: HtmlPaddings.zero,
                margin: Margins.zero,
                maxLines: _isExpanded ? null : widget.maxLines,
                textOverflow: _isExpanded ? null : TextOverflow.ellipsis,
              ),
              "p": Style(
                margin: Margins.only(bottom: 8),
              ),
              "a": Style(
                color: Colors.blue,
                fontWeight: FontWeight.w600,
                textDecoration: TextDecoration.underline,
              ),
              "h1": Style(
                fontSize: FontSize(20),
                fontWeight: FontWeight.bold,
                margin: Margins.only(top: 8, bottom: 8),
              ),
              "h2": Style(
                fontSize: FontSize(18),
                fontWeight: FontWeight.bold,
                margin: Margins.only(top: 8, bottom: 8),
              ),
              "h3": Style(
                fontSize: FontSize(16),
                fontWeight: FontWeight.bold,
                margin: Margins.only(top: 8, bottom: 8),
              ),
              "ul": Style(
                margin: Margins.only(bottom: 8, left: 16),
              ),
              "ol": Style(
                margin: Margins.only(bottom: 8, left: 16),
              ),
              "li": Style(
                margin: Margins.only(bottom: 4),
              ),
              "strong": Style(fontWeight: FontWeight.bold),
              "b": Style(fontWeight: FontWeight.bold),
              "em": Style(fontStyle: FontStyle.italic),
              "i": Style(fontStyle: FontStyle.italic),
            },
            onAnchorTap: (url, attributes, element) async {
              if (url == null || url.isEmpty || url == "undefined") return;

              final uri = Uri.tryParse(url);
              if (uri == null) return;

              try {
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  _showErrorSnackbar(context, 'Cannot open link');
                }
              } catch (e) {
                _showErrorSnackbar(context, 'Failed to open link');
              }
            },
          ),
        ),

        // Read More / View Less Button
        if (widget.showReadMore && _showButton)
          Row(mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: _toggleExpanded,
                borderRadius: BorderRadius.circular(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isExpanded ? 'View Less' : 'Read More',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.blue.shade700,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}