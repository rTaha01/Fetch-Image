import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/image_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ImageService _imageService = ImageService();
  String? _imageUrl;
  List<Color> _gradientColors = [
    const Color(0xFFF5F5F5),
    const Color(0xFFE0E0E0)
  ];
  bool _isLoadingApi = false;
  bool _isImageLoaded = false;
  String? _errorMessage;
  late AnimationController _gradientController;
  List<Color> _previousGradientColors = [
    const Color(0xFFF5F5F5),
    const Color(0xFFE0E0E0)
  ];

  @override
  void initState() {
    super.initState();
    _gradientController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fetchImage();
  }

  @override
  void dispose() {
    _gradientController.dispose();
    super.dispose();
  }

  Future<void> _fetchImage() async {
    setState(() {
      _isLoadingApi = true;
      _isImageLoaded = false;
      _errorMessage = null;
    });

    try {
      final imageUrl = await _imageService.fetchRandomImageUrl();

      if (mounted) {
        setState(() {
          _imageUrl = imageUrl;
          _isLoadingApi = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingApi = false;
          _isImageLoaded = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  Future<void> _onImageLoaded() async {
    setState(() {
      _isImageLoaded = true;
    });

    if (_imageUrl != null) {
      await _extractImageColors(_imageUrl!);
    }
  }

  Future<void> _extractImageColors(String imageUrl) async {
    try {
      final imageProvider = CachedNetworkImageProvider(imageUrl);
      final paletteGenerator = await PaletteGenerator.fromImageProvider(
        imageProvider,
        size: const Size(200, 200),
        maximumColorCount: 20,
      );

      List<PaletteColor> sortedColors = [];

      
      if (paletteGenerator.dominantColor != null) {
        sortedColors.add(paletteGenerator.dominantColor!);
      }
      if (paletteGenerator.vibrantColor != null) {
        sortedColors.add(paletteGenerator.vibrantColor!);
      }
      if (paletteGenerator.darkVibrantColor != null) {
        sortedColors.add(paletteGenerator.darkVibrantColor!);
      }
      if (paletteGenerator.lightVibrantColor != null) {
        sortedColors.add(paletteGenerator.lightVibrantColor!);
      }
      if (paletteGenerator.mutedColor != null) {
        sortedColors.add(paletteGenerator.mutedColor!);
      }
      if (paletteGenerator.darkMutedColor != null) {
        sortedColors.add(paletteGenerator.darkMutedColor!);
      }

      
      sortedColors.sort((a, b) => b.population.compareTo(a.population));

      List<Color> extractedColors = [];

      
      for (final paletteColor in sortedColors) {
        if (extractedColors.length >= 3) break;
        if (!_isSimilarColor(paletteColor.color, extractedColors)) {
          extractedColors.add(paletteColor.color);
        }
      }

      
      if (extractedColors.length < 2) {
        final allColors = paletteGenerator.colors.toList();
        for (final color in allColors) {
          if (extractedColors.length >= 3) break;
          if (!_isSimilarColor(color, extractedColors)) {
            extractedColors.add(color);
          }
        }
      }

      if (extractedColors.isNotEmpty && mounted) {
        
        final adjustedColors = extractedColors.map((color) {
          return _adjustColorBrightness(
            color,
            Theme.of(context).brightness,
          );
        }).toList();

        
        if (adjustedColors.length == 1) {
          final baseColor = adjustedColors[0];
          final hsl = HSLColor.fromColor(baseColor);
          
          adjustedColors.add(
            hsl.withHue((hsl.hue + 30) % 360).toColor(),
          );
        }

        setState(() {
          _previousGradientColors = List.from(_gradientColors);
          _gradientColors = adjustedColors;
        });

        _gradientController.reset();
        _gradientController.forward();
      }
    } catch (e) {
      
      if (mounted) {
        final brightness = Theme.of(context).brightness;
        final fallbackColors = brightness == Brightness.dark
            ? [const Color(0xFF1A1A1A), const Color(0xFF2A2A2A)]
            : [const Color(0xFFF5F5F5), const Color(0xFFE0E0E0)];

        setState(() {
          _previousGradientColors = List.from(_gradientColors);
          _gradientColors = fallbackColors;
        });

        _gradientController.reset();
        _gradientController.forward();
      }
    }
  }

  bool _isSimilarColor(Color color, List<Color> colors) {
    if (colors.isEmpty) return false;

    for (final existingColor in colors) {
      final rDiff =
          ((color.r * 255.0).round() - (existingColor.r * 255.0).round()).abs();
      final gDiff =
          ((color.g * 255.0).round() - (existingColor.g * 255.0).round()).abs();
      final bDiff =
          ((color.b * 255.0).round() - (existingColor.b * 255.0).round()).abs();

      
      if (rDiff < 50 && gDiff < 50 && bDiff < 50) {
        return true;
      }
    }
    return false;
  }

  Color _adjustColorBrightness(Color color, Brightness brightness) {
    final hsl = HSLColor.fromColor(color);

    if (brightness == Brightness.dark) {
      
      return hsl
          .withLightness((hsl.lightness * 0.4).clamp(0.15, 0.5))
          .withSaturation((hsl.saturation * 0.8).clamp(0.3, 1.0))
          .toColor();
    } else {
      
      return hsl
          .withLightness((0.6 + hsl.lightness * 0.3).clamp(0.5, 0.85))
          .withSaturation((hsl.saturation * 0.6).clamp(0.2, 1.0))
          .toColor();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _gradientController,
      builder: (context, child) {
        
        final interpolatedColors = <Color>[];
        final maxLength = _gradientColors.length > _previousGradientColors.length
            ? _gradientColors.length
            : _previousGradientColors.length;

        for (int i = 0; i < maxLength; i++) {
          final prevColor = i < _previousGradientColors.length
              ? _previousGradientColors[i]
              : _previousGradientColors.last;
          final nextColor =
              i < _gradientColors.length ? _gradientColors[i] : _gradientColors.last;

          interpolatedColors.add(
            Color.lerp(prevColor, nextColor, _gradientController.value) ??
                nextColor,
          );
        }

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: interpolatedColors.isNotEmpty
                  ? interpolatedColors
                  : _gradientColors,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isLoadingApi && _imageUrl == null)
                        _buildInitialLoadingState(isDark)
                      else if (_errorMessage != null)
                        _buildErrorState(isDark)
                      else if (_imageUrl != null)
                        _buildImageContent(isDark),
                      const SizedBox(height: 40),
                      _buildFetchButton(isDark),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInitialLoadingState(bool isDark) {
    return Semantics(
      label: 'Loading image',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading image...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(bool isDark) {
    return Semantics(
      label: 'Error: ${_errorMessage ?? 'An error occurred'}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: isDark ? Colors.red[300] : Colors.red[700],
            semanticLabel: 'Error icon',
          ),
          const SizedBox(height: 20),
          Text(
            _errorMessage ?? 'An error occurred',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.red[300] : Colors.red[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildImageContent(bool isDark) {
    return Semantics(
      label: 'Random image from Unsplash',
      image: true,
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: AspectRatio(
          aspectRatio: 1.0,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _gradientColors,
              ),
              boxShadow: [
                BoxShadow(
                  color: _gradientColors.first.withValues(alpha: 0.4),
                  blurRadius: 30,
                  spreadRadius: 15,
                  offset: const Offset(-5, -5),
                ),
                BoxShadow(
                  color: _gradientColors.last.withValues(alpha: 0.4),
                  blurRadius: 30,
                  spreadRadius: 15,
                  offset: const Offset(10, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
              imageUrl: _imageUrl!,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Loading...',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        color: isDark ? Colors.red[300] : Colors.red[700],
                        size: 60,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load image',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.red[300] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              fadeInDuration: const Duration(milliseconds: 400),
              fadeOutDuration: const Duration(milliseconds: 200),
              imageBuilder: (context, imageProvider) {
                
                if (!_isImageLoaded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _onImageLoaded();
                  });
                }
                return Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeOut)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          duration: 400.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _buildFetchButton(bool isDark) {
    final isLoading = _isLoadingApi || !_isImageLoaded;

    return Semantics(
      label: 'Fetch another random image',
      hint: 'Loads a new random image from the API',
      button: true,
      enabled: !isLoading,
      child: SizedBox(
        width: 140,
        height: 56,
        child: ElevatedButton(
          onPressed: isLoading ? null : _fetchImage,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? Colors.grey[800] : Colors.black,
            foregroundColor: Colors.white,
            disabledBackgroundColor: isDark ? Colors.grey[700] : Colors.grey[400],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            elevation: 6,
            shadowColor: Colors.black.withValues(alpha: 0.3),
          ),
          child: isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'Another',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms);
  }
}
