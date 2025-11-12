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
  Color _backgroundColor = const Color(0xFFF5F5F5);
  bool _isLoading = true;
  String? _errorMessage;
  late AnimationController _backgroundColorController;
  late Animation<Color?> _backgroundColorAnimation;

  @override
  void initState() {
    super.initState();
    _backgroundColorController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _backgroundColorAnimation = ColorTween().animate(
      CurvedAnimation(
        parent: _backgroundColorController,
        curve: Curves.easeInOut,
      ),
    );
    _fetchImage();
  }

  @override
  void dispose() {
    _backgroundColorController.dispose();
    super.dispose();
  }

  Future<void> _fetchImage() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final imageUrl = await _imageService.fetchRandomImageUrl();
      
      if (mounted) {
        setState(() {
          _imageUrl = imageUrl;
        });
        
        await _extractImageColor(imageUrl);
        
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  Future<void> _extractImageColor(String imageUrl) async {
    try {
      final imageProvider = CachedNetworkImageProvider(imageUrl);
      final paletteGenerator = await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: 5,
      );

      Color? dominantColor;
      
      if (paletteGenerator.dominantColor != null) {
        dominantColor = paletteGenerator.dominantColor!.color;
      } else if (paletteGenerator.vibrantColor != null) {
        dominantColor = paletteGenerator.vibrantColor!.color;
      } else if (paletteGenerator.mutedColor != null) {
        dominantColor = paletteGenerator.mutedColor!.color;
      } else if (paletteGenerator.colors.isNotEmpty) {
        dominantColor = paletteGenerator.colors.first;
      }

      if (dominantColor != null && mounted) {
        final adjustedColor = _adjustColorBrightness(
          dominantColor,
          Theme.of(context).brightness,
        );
        
        _backgroundColorController.reset();
        _backgroundColorAnimation = ColorTween(
          begin: _backgroundColor,
          end: adjustedColor,
        ).animate(
          CurvedAnimation(
            parent: _backgroundColorController,
            curve: Curves.easeInOut,
          ),
        );
        
        setState(() {
          _backgroundColor = adjustedColor;
        });
        
        _backgroundColorController.forward();
      }
    } catch (e) {
      // Fallback to default color if extraction fails
      if (mounted) {
        final brightness = Theme.of(context).brightness;
        final fallbackColor = brightness == Brightness.dark
            ? const Color(0xFF1A1A1A)
            : const Color(0xFFF5F5F5);
        
        _backgroundColorController.reset();
        _backgroundColorAnimation = ColorTween(
          begin: _backgroundColor,
          end: fallbackColor,
        ).animate(
          CurvedAnimation(
            parent: _backgroundColorController,
            curve: Curves.easeInOut,
          ),
        );
        
        setState(() {
          _backgroundColor = fallbackColor;
        });
        
        _backgroundColorController.forward();
      }
    }
  }

  Color _adjustColorBrightness(Color color, Brightness brightness) {
    if (brightness == Brightness.dark) {
      // Darken for dark mode
      final hsl = HSLColor.fromColor(color);
      return hsl.withLightness((hsl.lightness * 0.3).clamp(0.0, 1.0)).toColor();
    } else {
      // Lighten for light mode
      final hsl = HSLColor.fromColor(color);
      return hsl.withLightness((0.7 + hsl.lightness * 0.3).clamp(0.0, 1.0)).toColor();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _backgroundColorAnimation,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _backgroundColorAnimation.value ?? _backgroundColor,
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isLoading && _imageUrl == null)
                      _buildLoadingState(isDark)
                    else if (_errorMessage != null)
                      _buildErrorState(isDark)
                    else
                      _buildImageContent(isDark),
                    const SizedBox(height: 40),
                    _buildFetchButton(isDark),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Semantics(
      label: 'Loading image',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: isDark ? Colors.white : Colors.black,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading image...',
            style: TextStyle(
              fontSize: 16,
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
            size: 64,
            color: isDark ? Colors.red[300] : Colors.red[700],
            semanticLabel: 'Error icon',
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'An error occurred',
            style: TextStyle(
              fontSize: 16,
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
    if (_imageUrl == null) return const SizedBox.shrink();

    return Semantics(
      label: 'Random image',
      image: true,
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: AspectRatio(
          aspectRatio: 1.0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: _imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: Center(
                      child: CircularProgressIndicator(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                  ),
                  fadeInDuration: const Duration(milliseconds: 500),
                  fadeOutDuration: const Duration(milliseconds: 300),
                )
                    .animate()
                    .fadeIn(duration: 500.ms, curve: Curves.easeOut)
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1.0, 1.0),
                      duration: 500.ms,
                      curve: Curves.easeOut,
                    ),
                if (_isLoading)
                  Container(
                    color: Colors.black.withValues(alpha: 0.1),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .shimmer(delay: 200.ms, duration: 1000.ms)
        .then()
        .fadeIn(duration: 500.ms);
  }

  Widget _buildFetchButton(bool isDark) {
    return Semantics(
      label: 'Fetch another random image',
      hint: 'Loads a new random image from the API',
      button: true,
      enabled: !_isLoading,
      child: SizedBox(
        width: 120,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _fetchImage,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? Colors.grey[800] : Colors.black,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 5,
            disabledBackgroundColor: isDark ? Colors.grey[700] : Colors.grey[400],
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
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
    ).animate().fadeIn(delay: 300.ms);
  }
}

