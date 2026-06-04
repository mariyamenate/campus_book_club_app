import 'dart:typed_data'; // Required for handling binary file bytes
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http; // Bypasses connection security rules

class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;
  final String bookTitle;

  const PdfViewerScreen({
    super.key,
    required this.pdfUrl,
    required this.bookTitle,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();

  Uint8List? _pdfBytes;
  bool _loading = true;
  bool _hasError = false;
  String _errorMessage = '';

  bool get _isEpub => widget.pdfUrl.toLowerCase().endsWith('.epub');

  @override
  void initState() {
    super.initState();
    if (!_isEpub) {
      _downloadPdfBytes();
    }
  }

  // Downloads file data chunks directly into phone RAM to completely bypass CORS blockages
  Future<void> _downloadPdfBytes() async {
    try {
      final response = await http.get(Uri.parse(widget.pdfUrl));
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _pdfBytes = response.bodyBytes;
            _loading = false;
            _hasError = false;
          });
        }
      } else {
        throw 'Server rejected connection with code: ${response.statusCode}';
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _loading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _openDirectlyInBrowser() async {
    final Uri url = Uri.parse(widget.pdfUrl);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not parse document destination.';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open external link: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // 1. EPUB FALLBACK LAYOUT SCREEN
    if (_isEpub) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.bookTitle, overflow: TextOverflow.ellipsis),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.menu_book, size: 80, color: theme.colorScheme.primary),
                const SizedBox(height: 24),
                Text(
                  widget.bookTitle,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'This book is in EPUB format',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'EPUB files cannot be rendered directly on this inner canvas. Press the button below to download and read it using your device\'s book reader.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Go Back'),
                    ),
                    const SizedBox(width: 16),
                    FilledButton.icon(
                      onPressed: _openDirectlyInBrowser,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Download EPUB'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. MAIN FULL-SCREEN PDF READER LAYOUT
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bookTitle, style: const TextStyle(fontSize: 15), overflow: TextOverflow.ellipsis),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            tooltip: 'Open in Browser',
            onPressed: _openDirectlyInBrowser,
          ),
          IconButton(
            icon: const Icon(Icons.first_page),
            onPressed: () => _pdfViewerController.jumpToPage(1),
          ),
          IconButton(
            icon: const Icon(Icons.last_page),
            onPressed: () => _pdfViewerController.lastPage(),
          ),
        ],
      ),
      body: _hasError
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load PDF inside app', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() { _hasError = false; _loading = true; });
                  _downloadPdfBytes();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : Stack(
        children: [
          // The document component now expands to 100% space naturally
          if (_pdfBytes != null)
            SfPdfViewer.memory(
              _pdfBytes!,
              controller: _pdfViewerController,
            ),
          if (_loading)
            Container(
              color: theme.colorScheme.surface,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Downloading textbook stream...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: (!_loading && !_hasError)
          ? BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.navigate_before),
              tooltip: 'Previous Page',
              onPressed: () => _pdfViewerController.previousPage(),
            ),
            IconButton(
              icon: const Icon(Icons.zoom_out),
              tooltip: 'Zoom Out',
              onPressed: () {
                if (_pdfViewerController.zoomLevel > 0.75) {
                  _pdfViewerController.zoomLevel -= 0.25;
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.zoom_in),
              tooltip: 'Zoom In',
              onPressed: () {
                if (_pdfViewerController.zoomLevel < 3.0) {
                  _pdfViewerController.zoomLevel += 0.25;
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.navigate_next),
              tooltip: 'Next Page',
              onPressed: () => _pdfViewerController.nextPage(),
            ),
          ],
        ),
      )
          : null,
    );
  }
}