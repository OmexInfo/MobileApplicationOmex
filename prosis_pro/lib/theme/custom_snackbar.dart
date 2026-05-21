import 'dart:ui';
import 'package:flutter/material.dart';

enum SnackBarType { success, error, info }

void showCustomSnackBar(
  BuildContext context, {
  required String message,
  String? subtitle,
  SnackBarType type = SnackBarType.success,
  Duration duration = const Duration(seconds: 4),
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      duration: duration,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      content: Builder(
        builder: (context) {
          return SnackBarContent(
            title: message,
            subtitle: subtitle,
            type: type,
            duration: duration,
            onClose: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
          );
        },
      ),
    ),
  );
}

class SnackBarContent extends StatefulWidget {
  final String title;
  final String? subtitle;
  final SnackBarType type;
  final Duration duration;
  final VoidCallback onClose;

  const SnackBarContent({
    super.key,
    required this.title,
    this.subtitle,
    required this.type,
    required this.duration,
    required this.onClose,
  });

  @override
  State<SnackBarContent> createState() => _SnackBarContentState();
}

class _SnackBarContentState extends State<SnackBarContent>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _entranceController;
  late AnimationController _exitController;

  late Animation<Offset> _entranceSlide;
  late Animation<double> _entranceFade;
  late Animation<Offset> _exitSlide;
  late Animation<double> _exitFade;

  bool _isClosing = false;

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..forward();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    // Entrance: fade in + slide down from top
    _entranceFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _entranceSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(_entranceFade);

    // Exit: fade out + slide off to the right
    final exitCurve = CurvedAnimation(
      parent: _exitController,
      curve: Curves.easeInCubic,
    );
    _exitSlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1.2, 0),
    ).animate(exitCurve);
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(exitCurve);
  }

  @override
  void dispose() {
    _progressController.dispose();
    _entranceController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  Future<void> _handleClose() async {
    if (_isClosing) return;
    setState(() => _isClosing = true);
    _progressController.stop();
    await _exitController.forward();
    if (mounted) widget.onClose();
  }

  // --- Colors per type ---

  Color get _bgColor {
    switch (widget.type) {
      case SnackBarType.success:
        return const Color(0xFFEAFFF2).withOpacity(0.45);
      case SnackBarType.error:
        return const Color(0xFFFFEAEA).withOpacity(0.45);
      case SnackBarType.info:
        return const Color(0xFFE6F1FF).withOpacity(0.45);
    }
  }

  Color get _borderColor {
    switch (widget.type) {
      case SnackBarType.success:
        return const Color(0xFF64DC8C).withOpacity(0.35);
      case SnackBarType.error:
        return const Color(0xFFDC6464).withOpacity(0.35);
      case SnackBarType.info:
        return const Color(0xFF5AA0F0).withOpacity(0.35);
    }
  }

  Color get _iconBgColor {
    switch (widget.type) {
      case SnackBarType.success:
        return const Color(0xFF34C864).withOpacity(0.18);
      case SnackBarType.error:
        return const Color(0xFFDC3C3C).withOpacity(0.18);
      case SnackBarType.info:
        return const Color(0xFF3A8CF0).withOpacity(0.18);
    }
  }

  Color get _iconColor {
    switch (widget.type) {
      case SnackBarType.success:
        return const Color(0xFF22AA50);
      case SnackBarType.error:
        return const Color(0xFFDC4444);
      case SnackBarType.info:
        return const Color(0xFF3A7FE8);
    }
  }

  List<Color> get _progressGradient {
    switch (widget.type) {
      case SnackBarType.success:
        return [const Color(0xFF34C864), const Color(0xFF5DE88A)];
      case SnackBarType.error:
        return [const Color(0xFFE04444), const Color(0xFFF07070)];
      case SnackBarType.info:
        return [const Color(0xFF3A8CF0), const Color(0xFF6FB3F7)];
    }
  }

  IconData get _icon {
    switch (widget.type) {
      case SnackBarType.success:
        return Icons.check_circle_outline_rounded;
      case SnackBarType.error:
        return Icons.error_outline_rounded;
      case SnackBarType.info:
        return Icons.info_outline_rounded;
    }
  }

  Widget _buildCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: _borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                child: Row(
                  children: [
                    // Icon circle
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _iconBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_icon, color: _iconColor, size: 16),
                    ),
                    const SizedBox(width: 10),

                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              color: Color(0xE6141414),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 1),
                            Text(
                              widget.subtitle!,
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.45),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _handleClose,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.06),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black.withOpacity(0.07),
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          size: 12,
                          color: Colors.black.withOpacity(0.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Gradient progress bar
              AnimatedBuilder(
                animation: _progressController,
                builder: (context, _) {
                  return SizedBox(
                    height: 3,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width =
                            constraints.maxWidth *
                            (1.0 - _progressController.value);
                        return Stack(
                          children: [
                            Container(color: Colors.black.withOpacity(0.06)),
                            Container(
                              width: width,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _progressGradient,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = _buildCard();

    if (_isClosing) {
      return SlideTransition(
        position: _exitSlide,
        child: FadeTransition(opacity: _exitFade, child: card),
      );
    }

    return SlideTransition(
      position: _entranceSlide,
      child: FadeTransition(opacity: _entranceFade, child: card),
    );
  }
}
