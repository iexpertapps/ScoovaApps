import 'package:equatable/equatable.dart';

/// School image entity
class SchoolImage extends Equatable {
  final String id;
  final String imageUrl;
  final String? caption;
  final int order;
  final DateTime? uploadedAt;

  const SchoolImage({
    required this.id,
    required this.imageUrl,
    this.caption,
    required this.order,
    this.uploadedAt,
  });

  @override
  List<Object?> get props => [id, imageUrl, caption, order, uploadedAt];
}
