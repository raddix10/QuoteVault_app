import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum QuoteCardStyle { gradient, dark, minimal }

class ShareQuoteCardScreen extends StatefulWidget {
  final String quote;
  final String author;
  final bool autoSave;

  const ShareQuoteCardScreen({
    super.key,
    required this.quote,
    required this.author,
    this.autoSave = false,
  });

  @override
  State<ShareQuoteCardScreen> createState() => _ShareQuoteCardScreenState();
}

class _ShareQuoteCardScreenState extends State<ShareQuoteCardScreen> {
  final GlobalKey repaintKey = GlobalKey();
  QuoteCardStyle selectedStyle = QuoteCardStyle.gradient;

  @override
  void initState() {
    super.initState();
    if (widget.autoSave) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        saveImage();
      });
    }
  }

  Future<void> shareImage() async {
    final file = await _captureImage();
    Share.shareXFiles([XFile(file.path)]);
  }

  Future<void> saveImage() async {
    await Permission.storage.request();
    final file = await _captureImage();
    debugPrint("Saved at ${file.path}");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Image saved successfully")),
    );
  }

  Future<File> _captureImage() async {
    final boundary =
    repaintKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData =
    await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();

    final directory = await getTemporaryDirectory();
    final file =
    File('${directory.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png');

    await file.writeAsBytes(bytes);
    return file;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color(0xFF0B1220),
        title: const Text("Share Quote",style: TextStyle(color: Colors.white),),
        actions: [
          IconButton(
            icon: const Icon(Icons.share,color: Colors.white,),
            onPressed: shareImage,
          ),
          IconButton(
            icon: const Icon(Icons.download,color: Colors.white),
            onPressed: saveImage,
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          RepaintBoundary(
            key: repaintKey,
            child: QuoteCard(
              quote: widget.quote,
              author: widget.author,
              style: selectedStyle,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: QuoteCardStyle.values.map((style) {
              return IconButton(
                icon: const Icon(Icons.style, color: Colors.white),
                onPressed: () {
                  setState(() {
                    selectedStyle = style;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class QuoteCard extends StatelessWidget {
  final String quote;
  final String author;
  final QuoteCardStyle style;

  const QuoteCard({
    super.key,
    required this.quote,
    required this.author,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    BoxDecoration decoration;

    switch (style) {
      case QuoteCardStyle.gradient:
        decoration = BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4F46E5), Color(0xFF1E3A8A)],
          ),
          borderRadius: BorderRadius.circular(24),
        );
        break;
      case QuoteCardStyle.dark:
        decoration = BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(24),
        );
        break;
      case QuoteCardStyle.minimal:
        decoration = BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        );
        break;
    }

    return Container(
      width: 320,
      padding: const EdgeInsets.all(24),
      decoration: decoration,
      child: Column(
        children: [
          Text(
            '“$quote”',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: style == QuoteCardStyle.minimal
                  ? Colors.black
                  : Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '— $author',
            style: TextStyle(
              color: style == QuoteCardStyle.minimal
                  ? Colors.black54
                  : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

