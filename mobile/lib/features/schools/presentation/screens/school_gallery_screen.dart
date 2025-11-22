import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/image_viewer/image_viewer_screen.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/school_bloc.dart';
import '../../domain/entities/school_image.dart';

class SchoolGalleryScreen extends StatefulWidget {
  final String schoolId;
  final bool isOwner;

  const SchoolGalleryScreen({
    super.key,
    required this.schoolId,
    this.isOwner = false,
  });

  @override
  State<SchoolGalleryScreen> createState() => _SchoolGalleryScreenState();
}

class _SchoolGalleryScreenState extends State<SchoolGalleryScreen> {
  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<SchoolBloc>(
          context,
          (bloc) => bloc.add(LoadSchoolGalleryEvent(widget.schoolId)),
        );
      }
    });
  }

  void _handleDeleteImage(String imageId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Image'),
        content: const Text('Are you sure you want to delete this image?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<SchoolBloc>().add(
                    RemoveSchoolImageEvent(
                      schoolId: widget.schoolId,
                      imageId: imageId,
                    ),
                  );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'School Gallery',
        actions: widget.isOwner
            ? [
                AppButton(
                  label: 'Upload',
                  variant: ButtonVariant.text,
                  onPressed: () {
                    context.push('/schools/${widget.schoolId}/upload-image');
                  },
                ),
              ]
            : null,
      ),
      body: BlocConsumer<SchoolBloc, SchoolState>(
        listener: (context, state) {
          if (state is SchoolImageRemoved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Image deleted successfully'),
                backgroundColor: AppColors.success500,
              ),
            );
          } else if (state is SchoolError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SchoolLoading) {
            return const Center(child: AppLoader());
          } else if (state is SchoolGalleryLoaded) {
            final images = state.images;

            if (images.isEmpty) {
              return AppEmptyState(
                title: 'No images',
                description: widget.isOwner
                    ? 'Upload images to showcase your school'
                    : 'This school has no images yet',
                ctaLabel: widget.isOwner ? 'Upload Image' : null,
                onCta: widget.isOwner
                    ? () {
                        context.push('/schools/${widget.schoolId}/upload-image');
                      }
                    : null,
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<SchoolBloc>()
                    .add(LoadSchoolGalleryEvent(widget.schoolId));
              },
              child: GridView.builder(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.spacing4,
                  mainAxisSpacing: AppSpacing.spacing4,
                  childAspectRatio: 1.0,
                ),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  final image = images[index];
                  return _buildImageCard(image, images);
                },
              ),
            );
          } else if (state is SchoolError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error500,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    'Error: ${state.message}',
                    style: AppTypography.bodyM(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Retry',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      context
                          .read<SchoolBloc>()
                          .add(LoadSchoolGalleryEvent(widget.schoolId));
                    },
                  ),
                ],
              ),
            );
          }

          return AppEmptyState(
            title: 'No images',
            description: 'Pull to refresh',
            ctaLabel: 'Load Gallery',
            onCta: () {
              context
                  .read<SchoolBloc>()
                  .add(LoadSchoolGalleryEvent(widget.schoolId));
            },
          );
        },
      ),
    );
  }

  Widget _buildImageCard(SchoolImage image, List<SchoolImage> allImages) {
    return Semantics(
      label: 'View image: ${image.caption ?? "School image"}',
      image: true,
      button: true,
      child: GestureDetector(
        onTap: () {
          // Show image viewer with gallery
          final imageUrls = allImages.map((img) => img.imageUrl).toList();
          final captions = allImages.map((img) => img.caption ?? '').toList();
          final currentIndex =
              allImages.indexWhere((img) => img.id == image.id);

          ImageViewerScreen.showGallery(
            context,
            imageUrls,
            initialIndex: currentIndex >= 0 ? currentIndex : 0,
            captions: captions,
          );
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
                  borderRadius: AppRadius.all(AppRadius.radius_8),
              child: Image.network(
                image.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: AppColors.neutral100,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.neutral100,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      size: 48,
                      color: AppColors.neutral500,
                    ),
                  );
                },
              ),
            ),
            // Gradient overlay for caption
            if (image.caption != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: AppSpacing.allDirectional(AppSpacing.space_8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.textPrimary.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppRadius.radius_8),
                      bottomRight: Radius.circular(AppRadius.radius_8),
                    ),
                  ),
                  child: Text(
                    image.caption!,
                    style: AppTypography.caption(
                      color: AppColors.neutral0,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            // Delete button for owners
            if (widget.isOwner)
              Positioned(
                top: AppSpacing.spacing2,
                right: AppSpacing.spacing2,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: AppColors.neutral0,
                      size: 20,
                    ),
                    onPressed: () => _handleDeleteImage(image.id),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
