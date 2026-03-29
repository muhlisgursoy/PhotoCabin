import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/background_layer.dart';
import '../models/text_layer.dart';
import '../services/segmentation_service.dart';

class EditorState {
  final Uint8List? originalImage;
  final Uint8List? foregroundImage;
  final BackgroundLayer backgroundLayer;
  final bool isProcessing;
  final bool hasShadow;

  // New states for improvements
  final double aspectRatio;
  final double brightness; // 0.0
  final double contrast; // 1.0
  final double saturation; // 1.0
  final double hue; // 0.0
  final double exposure; // 0.0

  // Shadow settings
  final double shadowOpacity; // 0.5
  final double shadowBlur; // 8.0
  final double shadowOffsetX; // 10.0
  final double shadowOffsetY; // 10.0

  final List<TextLayer> textLayers;

  const EditorState({
    this.originalImage,
    this.foregroundImage,
    this.backgroundLayer = const BackgroundLayer(type: BackgroundType.transparent),
    this.isProcessing = false,
    this.hasShadow = false,
    this.aspectRatio = 1.0,
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.hue = 0.0,
    this.exposure = 0.0,
    this.shadowOpacity = 0.5,
    this.shadowBlur = 8.0,
    this.shadowOffsetX = 10.0,
    this.shadowOffsetY = 10.0,
    this.textLayers = const [],
  });

  EditorState copyWith({
    Uint8List? originalImage,
    Uint8List? foregroundImage,
    BackgroundLayer? backgroundLayer,
    bool? isProcessing,
    bool? hasShadow,
    double? aspectRatio,
    double? brightness,
    double? contrast,
    double? saturation,
    double? hue,
    double? exposure,
    double? shadowOpacity,
    double? shadowBlur,
    double? shadowOffsetX,
    double? shadowOffsetY,
    List<TextLayer>? textLayers,
  }) {
    return EditorState(
      originalImage: originalImage ?? this.originalImage,
      foregroundImage: foregroundImage ?? this.foregroundImage,
      backgroundLayer: backgroundLayer ?? this.backgroundLayer,
      isProcessing: isProcessing ?? this.isProcessing,
      hasShadow: hasShadow ?? this.hasShadow,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      hue: hue ?? this.hue,
      exposure: exposure ?? this.exposure,
      shadowOpacity: shadowOpacity ?? this.shadowOpacity,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffsetX: shadowOffsetX ?? this.shadowOffsetX,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
      textLayers: textLayers ?? this.textLayers,
    );
  }
}

class EditorNotifier extends Notifier<EditorState> {
  final _uuid = const Uuid();

  @override
  EditorState build() {
    return const EditorState();
  }

  void setOriginalImage(Uint8List imageBytes) {
    state = state.copyWith(originalImage: imageBytes, foregroundImage: null, isProcessing: true);
  }

  void setForegroundImage(Uint8List imageBytes) {
    state = state.copyWith(foregroundImage: imageBytes, isProcessing: false);   
  }

  void setBackgroundLayer(BackgroundLayer layer) {
    state = state.copyWith(backgroundLayer: layer);
  }

  void setProcessing(bool processing) {
    state = state.copyWith(isProcessing: processing);
  }

  void toggleShadow() {
    state = state.copyWith(hasShadow: !state.hasShadow);
  }

  void setShadowSettings({double? opacity, double? blur, double? offsetX, double? offsetY}) {
    state = state.copyWith(
      shadowOpacity: opacity ?? state.shadowOpacity,
      shadowBlur: blur ?? state.shadowBlur,
      shadowOffsetX: offsetX ?? state.shadowOffsetX,
      shadowOffsetY: offsetY ?? state.shadowOffsetY,
      hasShadow: true,
    );
  }

  void setAspectRatio(double ratio) {
    state = state.copyWith(aspectRatio: ratio);
  }

  void setAdjustments({double? brightness, double? contrast, double? saturation, double? hue, double? exposure}) {
    state = state.copyWith(
      brightness: brightness ?? state.brightness,
      contrast: contrast ?? state.contrast,
      saturation: saturation ?? state.saturation,
      hue: hue ?? state.hue,
      exposure: exposure ?? state.exposure,
    );
  }

  void addTextLayer(String text) {
    final newLayer = TextLayer(id: _uuid.v4(), text: text);
    state = state.copyWith(textLayers: [...state.textLayers, newLayer]);        
  }

  void updateTextLayer(String id, TextLayer updatedLayer) {
    final updatedLayers = state.textLayers.map((e) => e.id == id ? updatedLayer : e).toList();
    state = state.copyWith(textLayers: updatedLayers);
  }

  void removeTextLayer(String id) {
    state = state.copyWith(textLayers: state.textLayers.where((e) => e.id != id).toList());
  }

  void reset() {
    state = const EditorState();
  }
}

final editorProvider = NotifierProvider<EditorNotifier, EditorState>(() {       
  return EditorNotifier();
});

final segmentationServiceProvider = Provider<SegmentationService>((ref) {       
  return SegmentationService();
});
