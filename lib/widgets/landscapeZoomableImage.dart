import 'dart:typed_data';

import 'package:flutter/material.dart';

class LandscapeZoomableImage extends StatefulWidget {
  const LandscapeZoomableImage({super.key, required this.data, required this.height});

  final Uint8List data;
  final double height;

  @override
  State<LandscapeZoomableImage> createState() => _LandscapeZoomableImageState();
}

class _LandscapeZoomableImageState extends State<LandscapeZoomableImage> {
  double rotationTurns = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: Color(0xfff2f2f2), height: widget.height, width: double.maxFinite),
        InteractiveViewer(
          child: Center(
            child: AnimatedRotation(
              turns: rotationTurns,
              duration: const Duration(milliseconds: 300),
              child: Image.memory(
                height: widget.height,
                widget.data,
              ),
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
