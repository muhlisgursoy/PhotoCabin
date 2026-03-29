import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';

import '../providers/editor_provider.dart';
import '../models/background_layer.dart';
import '../models/text_layer.dart';
import '../utils/color_utils.dart';

class CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()..color = const Color(0xFFCFCFCF);
    final paint2 = Paint()..color = const Color(0xFFE0E0E0);
    const double squareSize = 20.0;

    for (int i = 0; i < size.width / squareSize; i++) {
      for (int j = 0; j < size.height / squareSize; j++) {
        final paint = (i + j) % 2 == 0 ? paint1 : paint2;
        canvas.drawRect(
          Rect.fromLTWH(i * squareSize, j * squareSize, squareSize, squareSize),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final GlobalKey _canvasKey = GlobalKey();

  Future<void> _pickImage(ImageSource source, {bool isBackground = false}) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      if (isBackground) {
        ref.read(editorProvider.notifier).setBackgroundLayer(BackgroundLayer.image(bytes));
      } else {
        ref.read(editorProvider.notifier).setOriginalImage(bytes);
        ref.read(editorProvider.notifier).setForegroundImage(bytes);
      }
    }
  }

  void _showImageSourceDialog({bool isBackground = false}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Select Image Source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, isBackground: isBackground);     
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, isBackground: isBackground);    
              },
            ),
          ],
        ),
      ),
    );
  }

  void _pickColor(BuildContext context) {
    final List<Color> colors = [
      Colors.transparent, Colors.white, Colors.black,
      Colors.redAccent, Colors.greenAccent, Colors.blueAccent,
      Colors.yellowAccent, Colors.orangeAccent, Colors.purpleAccent, Colors.pinkAccent
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          height: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Background Color', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: colors.length,
                  itemBuilder: (context, index) {
                    final color = colors[index];
                    return InkWell(
                      onTap: () {
                        if (color == Colors.transparent) {
                          ref.read(editorProvider.notifier).setBackgroundLayer(BackgroundLayer.transparent());
                        } else {
                          ref.read(editorProvider.notifier).setBackgroundLayer(BackgroundLayer.color(color));
                        }
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24, width: 2),  
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            )
                          ]
                        ),
                        child: color == Colors.transparent
                            ? const Center(child: Icon(Icons.format_color_reset, color: Colors.grey))
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRatioDialog(BuildContext context) {
    final ratios = {
      '1:1': 1.0,
      '4:3': 4/3,
      '3:4': 3/4,
      '16:9': 16/9,
      '9:16': 9/16,
    };

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Aspect Ratio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  children: ratios.entries.map((e) {
                    return ChoiceChip(
                      label: Text(e.key),
                      selected: ref.read(editorProvider).aspectRatio == e.value,
                      onSelected: (selected) {
                        ref.read(editorProvider.notifier).setAspectRatio(e.value);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showShadowDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return Consumer(builder: (context, ref, child) {
          final state = ref.watch(editorProvider);
          return SafeArea(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Shadow', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Switch(
                        value: state.hasShadow,
                        onChanged: (val) => ref.read(editorProvider.notifier).toggleShadow(),
                        activeColor: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                  if (state.hasShadow) ...[
                    const SizedBox(height: 16),
                    _buildSlider('Opacity', state.shadowOpacity, 0.0, 1.0, (val) {
                      ref.read(editorProvider.notifier).setShadowSettings(opacity: val);
                    }),
                    _buildSlider('Blur', state.shadowBlur, 0.0, 30.0, (val) {
                      ref.read(editorProvider.notifier).setShadowSettings(blur: val);
                    }),
                    _buildSlider('Offset X', state.shadowOffsetX, -30.0, 30.0, (val) {
                      ref.read(editorProvider.notifier).setShadowSettings(offsetX: val);
                    }),
                    _buildSlider('Offset Y', state.shadowOffsetY, -30.0, 30.0, (val) {
                      ref.read(editorProvider.notifier).setShadowSettings(offsetY: val);
                    }),
                  ]
                ],
              ),
            ),
          );
        });
      },
    );
  }

  void _showTuneDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return Consumer(builder: (context, ref, child) {
          final state = ref.watch(editorProvider);
          return SafeArea(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Adjustments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildSlider('Brightness', state.brightness, -1.0, 1.0, (val) {
                    ref.read(editorProvider.notifier).setAdjustments(brightness: val);
                  }),
                  _buildSlider('Contrast', state.contrast, 0.0, 2.0, (val) {
                    ref.read(editorProvider.notifier).setAdjustments(contrast: val);
                  }),
                  _buildSlider('Saturation', state.saturation, 0.0, 2.0, (val) {
                    ref.read(editorProvider.notifier).setAdjustments(saturation: val);
                  }),
                  _buildSlider('Hue', state.hue, -1.0, 1.0, (val) {
                    ref.read(editorProvider.notifier).setAdjustments(hue: val);
                  }),
                  _buildSlider('Exposure', state.exposure, -1.0, 1.0, (val) {
                    ref.read(editorProvider.notifier).setAdjustments(exposure: val);
                  }),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
          activeColor: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }

  void _addTextDialog(BuildContext context) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Text'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter text here'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (textController.text.isNotEmpty) {
                ref.read(editorProvider.notifier).addTextLayer(textController.text);
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportImage() async {
    try {
      ref.read(editorProvider.notifier).setProcessing(true);
      await Future.delayed(const Duration(milliseconds: 100));

      final boundary = _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      await Gal.putImageBytes(
        pngBytes,
        name: "PhotoCabin_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (mounted) {
        _showToast('Saved to Gallery!');
      }
    } catch (e) {
      if (mounted) _showToast('Error saving: $e', isError: true);
    } finally {
      ref.read(editorProvider.notifier).setProcessing(false);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), 
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editorProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Gorgeous Custom Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Text('PhotoCabin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                    ],
                  ),
                  if (state.originalImage != null)
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white70),
                          onPressed: () => ref.read(editorProvider.notifier).reset(),
                          tooltip: 'Start Over',
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          icon: const Icon(Icons.save_alt, size: 18),
                          label: const Text('Save'),
                          onPressed: state.isProcessing ? null : _exportImage,  
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Scaled Canvas Area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: state.originalImage == null
                      ? _buildEmptyState()
                      : Stack(
                          alignment: Alignment.center,
                          children: [
                            AspectRatio(
                              aspectRatio: state.aspectRatio,
                              child: RepaintBoundary(
                                key: _canvasKey,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Base Transparency Indicator
                                    Positioned.fill(child: CustomPaint(painter: CheckerboardPainter())),

                                    // Custom Background
                                    Positioned.fill(child: _buildBackground(state.backgroundLayer)),

                                    // Foreground Overlay that user can move      
                                    if (state.foregroundImage != null)
                                      InteractiveViewer(
                                        boundaryMargin: const EdgeInsets.all(double.infinity),
                                        minScale: 0.1,
                                        maxScale: 4.0,
                                        child: Stack(
                                          children: [
                                            if (state.hasShadow)
                                              Transform.translate(
                                                offset: Offset(state.shadowOffsetX, state.shadowOffsetY),
                                                child: ImageFiltered(
                                                  imageFilter: ui.ImageFilter.blur(sigmaX: state.shadowBlur, sigmaY: state.shadowBlur),
                                                  child: ColorFiltered(
                                                    colorFilter: ColorFilter.mode(Colors.black.withOpacity(state.shadowOpacity), BlendMode.srcATop),
                                                    child: Image.memory(state.foregroundImage!),
                                                  ),
                                                ),
                                              ),
                                            ColorFiltered(
                                              colorFilter: ColorFilter.matrix(ColorMatrixUtils.adjustColors(
                                                brightness: state.brightness,
                                                contrast: state.contrast,
                                                saturation: state.saturation,
                                                hue: state.hue,
                                                exposure: state.exposure,
                                              )),
                                              child: Image.memory(state.foregroundImage!),
                                            ),
                                          ],
                                        ),
                                      ),
                                    
                                    // Text Layers
                                    ...state.textLayers.map((layer) => Positioned(
                                      left: layer.x == 0 ? null : layer.x, // Simplified center default
                                      top: layer.y == 0 ? null : layer.y,
                                      child: GestureDetector(
                                        onPanUpdate: (details) {
                                          double newX = (layer.x == 0 ? 100 : layer.x) + details.delta.dx;
                                          double newY = (layer.y == 0 ? 100 : layer.y) + details.delta.dy;
                                          ref.read(editorProvider.notifier).updateTextLayer(layer.id, layer.copyWith(x: newX, y: newY));
                                        },
                                        onLongPress: () {
                                          ref.read(editorProvider.notifier).removeTextLayer(layer.id);
                                        },
                                        child: Text(
                                          layer.text,
                                          style: TextStyle(
                                            fontSize: layer.fontSize,
                                            color: Color(layer.colorValue),
                                            fontWeight: FontWeight.bold,
                                            shadows: const [Shadow(color: Colors.black54, blurRadius: 4)],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    )).toList(),
                                  ],
                                ),
                              ),
                            ),
                            if (state.isProcessing)
                              Container(
                                color: Colors.black54,
                                child: const Center(
                                  child: CircularProgressIndicator(color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ),

            // Sleek Floating Control Panel Bottom
            if (state.originalImage != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: state.isProcessing ? null : () async {
                        ref.read(editorProvider.notifier).setProcessing(true);  
                        try {
                          final service = ref.read(segmentationServiceProvider);
                          final result = await service.removeBackground(state.originalImage!);
                          if (result != null) {
                            ref.read(editorProvider.notifier).setForegroundImage(result);
                          } else {
                            if (context.mounted) _showToast('Failed to parse subject.', isError: true);
                          }
                        } catch (e) {
                          if (context.mounted) _showToast(e.toString(), isError: true);
                        } finally {
                          ref.read(editorProvider.notifier).setProcessing(false);
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),      
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_fix_high, color: Colors.white),     
                            SizedBox(width: 8),
                            Text('Remove Background', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildToolButton(Icons.color_lens_outlined, 'Color', () => _pickColor(context)),
                          _buildToolButton(Icons.image_outlined, 'Image', () => _showImageSourceDialog(isBackground: true)),
                          _buildToolButton(
                            state.hasShadow ? Icons.layers : Icons.layers_outlined,
                            'Shadow',
                            () => _showShadowDialog(context),
                          ),
                          _buildToolButton(Icons.aspect_ratio, 'Ratio', () => _showRatioDialog(context)),
                          _buildToolButton(Icons.tune, 'Tune', () => _showTuneDialog(context)),
                          _buildToolButton(Icons.text_fields, 'Text', () => _addTextDialog(context)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, size: 64, color: Colors.white.withOpacity(0.5)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => _showImageSourceDialog(),
            child: const Text('Upload Photo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(IconData icon, String label, VoidCallback onTap) {    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),   
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 28),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(BackgroundLayer layer) {
    switch (layer.type) {
      case BackgroundType.color:
        return Container(color: layer.color);
      case BackgroundType.image:
        return Image.memory(layer.imageBytes!, fit: BoxFit.cover);
      case BackgroundType.transparent:
      default:
        return const SizedBox.shrink(); // Handled by checkerboard in stack     
    }
  }
}