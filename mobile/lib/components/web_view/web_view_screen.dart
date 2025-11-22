import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../navigation/app_app_bar.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/colors.dart';
import '../loaders/app_loader.dart';

/// Web view screen for displaying external URLs
/// Uses url_launcher to open URLs in external browser or in-app browser
class WebViewScreen extends StatefulWidget {
  final String url;
  final String? title;
  final bool openInBrowser;

  const WebViewScreen({
    super.key,
    required this.url,
    this.title,
    this.openInBrowser = false,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.openInBrowser) {
      _launchInBrowser();
    }
  }

  Future<void> _launchInBrowser() async {
    try {
      final uri = Uri.parse(widget.url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        // Close screen after launching
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = 'Cannot open URL: ${widget.url}';
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Error opening URL: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.openInBrowser) {
      return Scaffold(
        appBar: AppAppBar(title: widget.title ?? 'Opening...'),
        body: const Center(child: AppLoader()),
      );
    }

    return Scaffold(
      appBar: AppAppBar(
        title: widget.title ?? 'Web View',
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            onPressed: _launchInBrowser,
            tooltip: 'Open in browser',
          ),
        ],
      ),
      body: _hasError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error500,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    _errorMessage ?? 'Failed to load page',
                    style: AppTypography.bodyM(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _hasError = false;
                      });
                      _launchInBrowser();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AppLoader(),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    'Opening in browser...',
                    style: AppTypography.bodyM(color: AppColors.neutral500),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
    );
  }
}

