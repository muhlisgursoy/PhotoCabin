import 'dart:math' as math;

class ColorMatrixUtils {
  static List<double> adjustColors({
    required double brightness,
    required double contrast,
    required double saturation,
    required double hue,
    required double exposure,
  }) {
    // Identity matrix
    List<double> matrix = [
      1, 0, 0, 0, 0,
      0, 1, 0, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 0, 1, 0,
    ];

    matrix = _multiplyMatrix(matrix, _brightnessMatrix(brightness));
    matrix = _multiplyMatrix(matrix, _contrastMatrix(contrast));
    matrix = _multiplyMatrix(matrix, _saturationMatrix(saturation));
    matrix = _multiplyMatrix(matrix, _hueMatrix(hue));
    matrix = _multiplyMatrix(matrix, _exposureMatrix(exposure));

    return matrix;
  }

  static List<double> _brightnessMatrix(double b) {
    // b is from -1.0 to 1.0. We map it to 0 to 255.
    double v = b * 255;
    return [
      1, 0, 0, 0, v,
      0, 1, 0, 0, v,
      0, 0, 1, 0, v,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _contrastMatrix(double c) {
    // c is from 0.0 to 2.0. 1.0 is normal.
    double t = (1.0 - c) * 255 / 2;
    return [
      c, 0, 0, 0, t,
      0, c, 0, 0, t,
      0, 0, c, 0, t,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _saturationMatrix(double s) {
    // s is from 0.0 to 2.0. 1.0 is normal.
    double invSat = 1 - s;
    double R = 0.213 * invSat;
    double G = 0.715 * invSat;
    double B = 0.072 * invSat;

    return [
      R + s, G,     B,     0, 0,
      R,     G + s, B,     0, 0,
      R,     G,     B + s, 0, 0,
      0,     0,     0,     1, 0,
    ];
  }

  static List<double> _hueMatrix(double h) {
    // h is from -1.0 to 1.0. Multiply by pi to get radians
    double angle = h * math.pi;
    double cosV = math.cos(angle);
    double sinV = math.sin(angle);
    double lumR = 0.213;
    double lumG = 0.715;
    double lumB = 0.072;

    return [
      lumR + cosV * (1 - lumR) + sinV * (-lumR), lumG + cosV * (-lumG) + sinV * (-lumG), lumB + cosV * (-lumB) + sinV * (1 - lumB), 0, 0,
      lumR + cosV * (-lumR) + sinV * (0.143), lumG + cosV * (1 - lumG) + sinV * (0.140), lumB + cosV * (-lumB) + sinV * (-0.283), 0, 0,
      lumR + cosV * (-lumR) + sinV * (-(1 - lumR)), lumG + cosV * (-lumG) + sinV * (lumG), lumB + cosV * (1 - lumB) + sinV * (lumB), 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _exposureMatrix(double e) {
    // e is from -1.0 to 1.0 (approximated conceptually as a multiplier relative to 1)
    // Exposure generally works like a multiplication of values
    double multiple = math.pow(2.0, e).toDouble();
    return [
      multiple, 0, 0, 0, 0,
      0, multiple, 0, 0, 0,
      0, 0, multiple, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _multiplyMatrix(List<double> a, List<double> b) {
    List<double> result = List.filled(20, 0);
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 5; j++) {
        double sum = 0;
        for (int k = 0; k < 4; k++) {
          sum += a[i * 5 + k] * b[k * 5 + j];
        }
        if (j == 4) {
          sum += a[i * 5 + 4];
        }
        result[i * 5 + j] = sum;
      }
    }
    return result;
  }
}
