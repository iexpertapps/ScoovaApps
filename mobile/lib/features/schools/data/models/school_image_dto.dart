import '../../domain/entities/school_image.dart';

/// School image DTO
class SchoolImageDTO {
  final String id;
  final String image;
  final String? caption;
  final int order;
  final String? uploadedAt;

  SchoolImageDTO({
    required this.id,
    required this.image,
    this.caption,
    required this.order,
    this.uploadedAt,
  });

  factory SchoolImageDTO.fromJson(Map<String, dynamic> json) {
    return SchoolImageDTO(
      id: json['id'] as String,
      image: json['image'] as String,
      caption: json['caption'] as String?,
      order: json['order'] as int? ?? 0,
      uploadedAt: json['uploaded_at'] as String?,
    );
  }

  SchoolImage toEntity() {
    return SchoolImage(
      id: id,
      imageUrl:
          image.startsWith('http') ? image : 'https://api.scoovapro.com$image',
      caption: caption,
      order: order,
      uploadedAt: uploadedAt != null ? DateTime.parse(uploadedAt!) : null,
    );
  }
}
