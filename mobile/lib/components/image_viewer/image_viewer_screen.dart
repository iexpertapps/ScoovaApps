import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import '../../theme/motion.dart';

/// Full-screen image viewer with zoom, pan, and gallery support
class ImageViewerScreen extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  final List<String>? captions;
  final bool showShareButton;

  const ImageViewerScreen({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
    this.captions,
    this.showShareButton = true,
  });

  /// Show single image
  static void show(
    BuildContext context,
    String imageUrl, {
    String? caption,
    bool showShareButton = true,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ImageViewerScreen(
          imageUrls: [imageUrl],
          captions: caption != null ? [caption] : null,
          showShareButton: showShareButton,
        ),
      ),
    );
  }

  /// Show image gallery
  static void showGallery(
    BuildContext context,
    List<String> imageUrls, {
    int initialIndex = 0,
    List<String>? captions,
    bool showShareButton = true,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ImageViewerScreen(
          imageUrls: imageUrls,
          initialIndex: initialIndex,
          captions: captions,
          showShareButton: showShareButton,
        ),
      ),
    );
  }

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  late PageController _pageController;
  late int _currentIndex;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _shareImage() {
    final imageUrl = widget.imageUrls[_currentIndex];
    Share.share(imageUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Image viewer with PageView
          PageView.builder(
            controller: _pageController,
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Semantics(
                label: 'Image ${index + 1} of ${widget.imageUrls.length}',
                image: true,
                child: GestureDetector(
                  onTap: _toggleControls,
                  child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: Image.network(
                      widget.imageUrls[index],
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            color: Colors.white,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.broken_image_outlined,
                                size: 64,
                                color: Colors.white70,
                              ),
                              const SizedBox(height: AppSpacing.spacing4),
                              Text(
                                'Failed to load image',
                                style: AppTypography.bodyM(color: Colors.white70),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
            },
          ),

          // Top controls (App Bar)
          if (_showControls)
            SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    if (widget.imageUrls.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spacing4,
                          vertical: AppSpacing.spacing2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: AppRadius.all(AppRadius.xlarge),
                        ),
                        child: Text(
                          '${_currentIndex + 1} / ${widget.imageUrls.length}',
                          style: AppTypography.bodyM(color: Colors.white),
                        ),
                      ),
                    if (widget.showShareButton) ...[
                      const SizedBox(width: AppSpacing.spacing2),
                      Semantics(
                        label: 'Share image',
                        button: true,
                        child: IconButton(
                          icon: const Icon(Icons.share, color: Colors.white),
                          onPressed: _shareImage,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

          // Bottom controls (Caption)
          if (_showControls &&
              widget.captions != null &&
              _currentIndex < widget.captions!.length &&
              widget.captions![_currentIndex].isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.spacing4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Text(
                    widget.captions![_currentIndex],
                    style: AppTypography.bodyM(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

          // Navigation arrows (if multiple images)
          if (_showControls && widget.imageUrls.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentIndex > 0)
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white, size: 40),
                    onPressed: () {
                      _pageController.previousPage(
                        duration: AppMotion.motionDefault, // 250ms
                        curve: AppMotion.motionDefaultCurve,
                      );
                    },
                  )
                else
                  const SizedBox(width: 48),
                if (_currentIndex < widget.imageUrls.length - 1)
                  Semantics(
                    label: 'Next image',
                    button: true,
                    child: IconButton(
                      icon: const Icon(Icons.chevron_right, color: Colors.white, size: 40),
                      onPressed: () {
                        _pageController.nextPage(
                          duration: AppMotion.motionDefault, // 250ms
                          curve: AppMotion.motionDefaultCurve,
                        );
                      },
                    ),
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
        ],
      ),
    );
  }
}

