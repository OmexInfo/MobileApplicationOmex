import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Downloads a remote PDF into a temporary file for local viewing.
Future<File> downloadWorksheetPdf(String url) async {
  final uri = Uri.parse(url);
  final response = await http.get(uri);
  if (response.statusCode != 200) {
    throw HttpException('HTTP ${response.statusCode}', uri: uri);
  }
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/worksheet_${DateTime.now().millisecondsSinceEpoch}.pdf');
  await file.writeAsBytes(response.bodyBytes);
  return file;
}
