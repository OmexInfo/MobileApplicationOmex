import 'dart:io';

import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/widget/network_image_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:video_player/video_player.dart';
import 'package:path/path.dart' as p;

class DocumentViewer extends StatefulWidget {
  final String filePath; // Path of the file (can be a local or network path)
  final String fileExtension; // Extension of the file (e.g., .png, .pdf)

  const DocumentViewer({
    Key? key,
    required this.filePath,
    required this.fileExtension,
  }) : super(key: key);

  @override
  _DocumentViewerState createState() => _DocumentViewerState();
}

class _DocumentViewerState extends State<DocumentViewer> {
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    printData(widget.fileExtension, widget.filePath);
    if (_isVideo(widget.fileExtension)) {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.filePath))
        ..initialize().then((_) {
          setState(() {});
          _videoController?.play();
        });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String filePath = widget.filePath;
    final String fileExtension = p.extension(widget.filePath);

    if (_isImage(fileExtension)) {
      return NetworkImageHandler(imageUrl: filePath, fit: BoxFit.contain);
    } else if (_isDoc(fileExtension)) {
      return Center(
        child: ElevatedButton(
          onPressed: () {
            // Download or open with external app.
          },
          child: const Text('Open .doc file externally'),
        ),
      );
    } else if (_isText(fileExtension)) {
      return FutureBuilder<String>(
        future: _loadTextFile(filePath),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error loading text file: ${snapshot.error}'));
          } else {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Text(snapshot.data ?? 'No content available.'),
            );
          }
        },
      );
    } else if (_isPdf(fileExtension)) {
      printData("error + --- > >  < < --- $filePath", _isPdf(fileExtension));
      return PDFView(
        fitPolicy: FitPolicy.BOTH,
        filePath: filePath,
        onError: (error) => {
          printData("error", error),
          Center(child: Text('Error loading PDF: $error')),
        },
      );
    } else if (_isVideo(fileExtension)) {
      return _videoController != null && _videoController!.value.isInitialized
          ? AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            )
          : const Center(child: CircularProgressIndicator());
    } else {
      return const Center(child: Text('Unsupported file type.'));
    }
  }

  bool _isImage(String extension) {
    final lowerExt = extension.toLowerCase();
    return lowerExt == '.png' || lowerExt == '.jpg' || lowerExt == '.jpeg';
  }

  bool _isPdf(String extension) {
    return extension.toLowerCase() == '.pdf';
  }

  bool _isVideo(String extension) {
    final lowerExt = extension.toLowerCase();
    return lowerExt == '.mp4' || lowerExt == '.mkv' || lowerExt == '.avi';
  }

  Future<String> _loadTextFile(String path) async {
    try {
      return await File(path).readAsString();
    } catch (e) {
      return 'Error reading text file: $e';
    }
  }

  bool _isText(String extension) {
    return extension.toLowerCase() == '.txt';
  }

  bool _isDoc(String extension) {
    final lowerExt = extension.toLowerCase();
    return lowerExt == '.doc' || lowerExt == '.docx';
  }
}
