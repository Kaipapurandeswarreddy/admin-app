import 'dart:typed_data';

import 'package:admin/utils/requests.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LandscapeZoomableImage extends StatefulWidget {
  const LandscapeZoomableImage({super.key, this.data, this.imageUrl, required this.height});

  final Uint8List? data;
  final String? imageUrl;
  final double height;

  @override
  State<LandscapeZoomableImage> createState() => _LandscapeZoomableImageState();
}

class _LandscapeZoomableImageState extends State<LandscapeZoomableImage> {
  double rotationTurns = 0;
  String? resolvedUrl;

  @override
  void initState() {
    super.initState();
    _prepareUrl();
  }

  @override
  void didUpdateWidget(covariant LandscapeZoomableImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _prepareUrl();
    }
  }

  Future<void> _prepareUrl() async {
    if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      String url = widget.imageUrl!;
      if (url.contains("storage.googleapis.com/ambigo-driver-docs/")) {
        final idx = url.indexOf("ambigo-driver-docs/");
        final objectPath = url.substring(idx + "ambigo-driver-docs/".length);
        url = "$domain/api/v2/media/view?path=$objectPath";
      } else if (!url.startsWith("http://") && !url.startsWith("https://")) {
        url = "$domain${url.startsWith('/') ? '' : '/'}$url";
      }
      if (url.contains("/api/v2/media/view")) {
        if (!url.contains("api_key=")) {
          url += (url.contains("?") ? "&" : "?") + "api_key=$apiKey";
        }
        if (!url.contains("token=")) {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString("access_token");
          if (token != null) {
            url += "&token=${Uri.encodeComponent(token)}";
          }
        }
      }
      if (mounted) {
        setState(() {
          resolvedUrl = url;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    if (resolvedUrl != null && (resolvedUrl!.startsWith("http://") || resolvedUrl!.startsWith("https://"))) {
      imageWidget = Image.network(
        resolvedUrl!,
        height: widget.height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    } else if (widget.imageUrl != null && (widget.imageUrl!.startsWith("http://") || widget.imageUrl!.startsWith("https://"))) {
      imageWidget = Image.network(
        widget.imageUrl!,
        height: widget.height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    } else if (widget.data != null) {
      imageWidget = Image.memory(
        widget.data!,
        height: widget.height,
      );
    } else {
      imageWidget = SizedBox();
    }

    return Stack(
      children: [
        Container(color: Color(0xfff2f2f2), height: widget.height, width: double.maxFinite),
        InteractiveViewer(
          child: Center(
            child: AnimatedRotation(
              turns: rotationTurns,
              duration: const Duration(milliseconds: 300),
              child: imageWidget,
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          right: 10,
          child: IconButton.filled(
            onPressed: () {
              setState(() {
                rotationTurns -= 0.25; // rotate 90 degrees
              });
            },
            icon: const Icon(Icons.rotate_left, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
