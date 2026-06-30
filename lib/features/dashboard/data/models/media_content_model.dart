import '../../domain/entities/media_content.dart';

class MediaContentModel extends MediaContent {
  const MediaContentModel({
    required super.images,
    required super.videoId,
    required super.ads,
    required super.locationName,
  });

  factory MediaContentModel.fromJson(Map<String, dynamic> json) {
    return MediaContentModel(
      images: List<String>.from(json['images'] ?? []),
      videoId: json['videoId'] ?? '',
      ads: List<String>.from(json['ads'] ?? []),
      locationName: json['locationName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'images': images,
      'videoId': videoId,
      'ads': ads,
      'locationName': locationName,
    };
  }
}
