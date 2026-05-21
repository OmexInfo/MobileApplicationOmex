import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prosis_pro/core/app_navigator.dart';
import 'package:screen_protector/screen_protector.dart';

const MethodChannel _secureDisplayChannel = MethodChannel(
  'com.omex.prosis_pro/secure_display',
);

const String _captureBlockedMessage =
    'Screenshot and screen recording are disabled.';

DateTime? _lastFeedbackAt;

void _showCaptureBlockedMessage() {
  final now = DateTime.now();
  if (_lastFeedbackAt != null &&
      now.difference(_lastFeedbackAt!) < const Duration(seconds: 2)) {
    return;
  }
  _lastFeedbackAt = now;

  final ctx = appNavigatorKey.currentContext;
  if (ctx == null || !ctx.mounted) return;

  final messenger = ScaffoldMessenger.maybeOf(ctx);
  if (messenger == null) return;

  messenger
    ..clearSnackBars()
    ..showSnackBar(
      const SnackBar(
        content: Text(_captureBlockedMessage),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// Registers platform → Flutter callbacks so users see a message when capture
/// is attempted, in addition to [ScreenProtector] blocking content.
Future<void> installScreenCaptureFeedback() async {
  if (kIsWeb) return;

  _secureDisplayChannel.setMethodCallHandler((call) async {
    if (call.method == 'captureBlocked') {
      _showCaptureBlockedMessage();
    }
  });

  if (defaultTargetPlatform == TargetPlatform.iOS) {
    ScreenProtector.addListener(
      _showCaptureBlockedMessage,
      (isRecording) {
        if (isRecording) {
          _showCaptureBlockedMessage();
        }
      },
    );
  }
}
