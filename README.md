# PhotoCabin 📸

**PhotoCabin** is a free, locally-processed, cross-platform alternative to popular photo editing and background removal tools like Photoroom. Built entirely with Flutter, it utilizes on-device machine learning to cleanly extract subjects from photos without requiring a server connection or exposing user data.

## Features ✨

* **Offline Background Removal:** Uses Google's ML Kit Subject Segmentation to instantly remove backgrounds completely locally.
* **Canvas Customization:** Replace removed backgrounds with solid colors, imported images, or transparent checkerboards.
* **Advanced Drop Shadows:** Generate dynamic shadows for your extracted subjects with full control over opacity, blur radius, and X/Y offsets.
* **Image Tuning:** Fine-tune your photos with an array of adjustment tools perfectly synced via Color Matrices:
  * Brightness
  * Contrast
  * Saturation
  * Hue
  * Exposure
* **Text Layers:** Add, drag, drop, and overlay multiple text nodes onto your canvas.
* **Export to Gallery:** Save your newly composited masterpieces at high-resolution directly to your device's photo gallery.
* **Aspect Ratios:** Quickly frame your scene into useful formats like 1:1, 4:3, 16:9, etc.

## Tech Stack 🛠

* **Framework:** [Flutter](https://flutter.dev/)
* **State Management:** [Riverpod](https://riverpod.dev/) (`flutter_riverpod`)
* **Machine Learning:** `google_mlkit_subject_segmentation`
* **Local Storage:** `gal`

## Getting Started 🚀

### Prerequisites
* Flutter SDK (3.x+)
* To view background removal natively, it must be run on an Android or iOS device/emulator (ML Kit constraints).

### Installation
1. Clone the repository
   ```bash
   git clone https://github.com/your-username/PhotoCabin.git
   ```
2. Navigate into the directory
   ```bash
   cd PhotoCabin
   ```
3. Get packages
   ```bash
   flutter pub get
   ```
4. Run the app on your connected device or emulator!
   ```bash
   flutter run
   ```

## Note on Desktop Support 💻
While the UI, canvas, text, and adjustments are fully compatible with Windows/macOS, Google ML Kit Subject Segmentation does not currently have native desktop wrappers. Running background removal on desktop targets will prompt an unsupported alert. Use a mobile target for full functionality!
