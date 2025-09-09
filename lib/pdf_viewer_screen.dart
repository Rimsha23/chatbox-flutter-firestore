import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;
  final String pdfName;
  const PdfViewerScreen({Key? key, required this.pdfUrl, required this.pdfName})
    : super(key: key);

  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  PDFViewController? _pdfViewController;
  bool _isLoading = true;
  String? _localFilePath;
  int? pages = 0;
  int? indexPage = 0;

  @override
  void initState() {
    super.initState();
    _downloadPdfFile();
  }

  Future<void> _downloadPdfFile() async {
    final url = widget.pdfUrl;
    final filename = url.split('/').last;
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/$filename';

    final response = await http.get(Uri.parse(url));
    final pdfFile = File(filePath);
    await pdfFile.writeAsBytes(response.bodyBytes);

    if (mounted) {
      setState(() {
        _localFilePath = filePath;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = '${(indexPage ?? 0) + 1} of $pages';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pdfName),
        actions:
            pages != null && pages! > 1
                ? [
                  Center(child: Text(text)),
                  IconButton(
                    icon: Icon(Icons.chevron_left, size: 32),
                    onPressed: () {
                      if (_pdfViewController != null) {
                        final page =
                            indexPage == 0 ? (pages! - 1) : (indexPage! - 1);
                        _pdfViewController!.setPage(page);
                      }
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, size: 32),
                    onPressed: () {
                      if (_pdfViewController != null) {
                        final page =
                            indexPage == (pages! - 1) ? 0 : (indexPage! + 1);
                        _pdfViewController!.setPage(page);
                      }
                    },
                  ),
                ]
                : null,
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : PDFView(
                filePath: _localFilePath!,
                enableSwipe: true,
                autoSpacing: true,
                pageFling: true,
                pageSnap: true,
                onRender: (_pages) {
                  setState(() {
                    pages = _pages;
                    _isLoading = false;
                  });
                },
                onViewCreated: (controller) {
                  _pdfViewController = controller;
                },
                onPageChanged: (int? page, int? total) {
                  setState(() {
                    indexPage = page;
                  });
                },
              ),
    );
  }
}
