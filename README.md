# Fetch Image App (Flutter)

A beautiful Flutter mobile app that fetches random images from an API and displays them with an adaptive background that matches the image's colors.

## Features

- 🖼️ **Random Image Display**: Fetches random images from the API endpoint
- 🎨 **Adaptive Background**: Background color automatically adapts to the dominant colors of the displayed image
- ✨ **Smooth Animations**: Fade-in transitions for images and smooth background color changes
- 🌓 **Light/Dark Mode**: Automatically respects system theme preferences
- ♿ **Accessibility**: Full support for screen readers and accessibility features
- 🔄 **Loading States**: Clear loading indicators during image fetch
- ⚠️ **Error Handling**: Graceful error handling with retry functionality
- 💾 **Image Caching**: Efficient image caching for better performance

## API Endpoint

The app uses the following API endpoint:
```
GET https://november7-730026606190.europe-west1.run.app/image
```

**Response Format:**
```json
{
  "url": "https://images.unsplash.com/photo-1506744038136-46273834b3fb"
}
```

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / Xcode (for mobile development)
- An iOS Simulator, Android Emulator, or physical device

## Setup Instructions

### 1. Install Flutter

If you haven't installed Flutter yet, follow the official guide:
- [Flutter Installation Guide](https://docs.flutter.dev/get-started/install)

Verify your installation:
```bash
flutter doctor
```

### 2. Clone the Repository

```bash
git clone <repository-url>
cd Fetch-Image
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

**iOS:**
```bash
flutter run -d ios
```

**Android:**
```bash
flutter run -d android
```

**Web (for testing):**
```bash
flutter run -d chrome
```

**List available devices:**
```bash
flutter devices
```

## Usage

1. Launch the app - it will automatically fetch and display a random image
2. Tap the "Another" button to fetch a new random image
3. The background color will smoothly transition to match the new image's colors
4. The app respects your device's light/dark mode settings

## Project Structure

```
Fetch-Image/
├── lib/
│   ├── main.dart              # App entry point
│   ├── screens/
│   │   └── home_screen.dart   # Main screen with image display
│   └── services/
│       └── image_service.dart # API service for fetching images
├── pubspec.yaml               # Dependencies and configuration
└── README.md                 # This file
```

## Dependencies

- **http**: For making API requests
- **cached_network_image**: For efficient image loading and caching
- **palette_generator**: For extracting dominant colors from images
- **flutter_animate**: For smooth animations and transitions

## Features Implementation

### Image Fetching
- Uses `http` package to call the API endpoint
- Handles network errors gracefully with timeout
- Shows loading states during fetch operations

### Color Extraction
- Extracts dominant colors from images using `palette_generator`
- Adjusts color brightness based on light/dark mode
- Smoothly animates background color transitions using `AnimatedBuilder`

### Animations
- Fade-in animation for images (500ms)
- Scale animation for image appearance
- Smooth background color transitions (800ms)
- Button animations using `flutter_animate`

### Accessibility
- Proper semantic labels for all interactive elements
- Screen reader support
- High contrast support

## Building for Release

### Android
```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Demo Video

[Link to demo video will be added here]

## Troubleshooting

### Common Issues

1. **Dependencies not installing:**
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Build errors:**
   ```bash
   flutter doctor
   flutter upgrade
   ```

3. **API connection issues:**
   - Ensure you have an active internet connection
   - Check if the API endpoint is accessible
   - Verify CORS settings if testing on web

## License

MIT License

## Author

Created for the Fetch Image assignment.
