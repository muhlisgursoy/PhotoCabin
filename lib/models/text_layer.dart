enum TextAlignMode { left, center, right }

class TextLayer {
  final String id;
  final String text;
  final double x;
  final double y;
  final double fontSize;
  final int colorValue; // ARGB
  final TextAlignMode align;

  const TextLayer({
    required this.id,
    required this.text,
    this.x = 0,
    this.y = 0,
    this.fontSize = 32.0,
    this.colorValue = 0xFFFFFFFF,
    this.align = TextAlignMode.center,
  });

  TextLayer copyWith({
    String? id,
    String? text,
    double? x,
    double? y,
    double? fontSize,
    int? colorValue,
    TextAlignMode? align,
  }) {
    return TextLayer(
      id: id ?? this.id,
      text: text ?? this.text,
      x: x ?? this.x,
      y: y ?? this.y,
      fontSize: fontSize ?? this.fontSize,
      colorValue: colorValue ?? this.colorValue,
      align: align ?? this.align,
    );
  }
}
