import 'package:flutter/material.dart';
import 'dart:typed_data';

enum BackgroundType { transparent, color, image }

class BackgroundLayer {
  final BackgroundType type;
  final Color? color;
  final Uint8List? imageBytes;

  const BackgroundLayer({
    this.type = BackgroundType.transparent,
    this.color,
    this.imageBytes,
  });

  factory BackgroundLayer.color(Color color) {
    return BackgroundLayer(type: BackgroundType.color, color: color);
  }

  factory BackgroundLayer.image(Uint8List imageBytes) {
    return BackgroundLayer(type: BackgroundType.image, imageBytes: imageBytes);
  }

  factory BackgroundLayer.transparent() {
    return const BackgroundLayer(type: BackgroundType.transparent);
  }
}
