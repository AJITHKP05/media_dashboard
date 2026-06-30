class MediaContent {
  final List<String> images;
  final String videoId;
  final List<String> ads;
  final String locationName;

  const MediaContent({
    required this.images,
    required this.videoId,
    required this.ads,
    required this.locationName,
  });

  MediaContent copyWith({
    List<String>? images,
    String? videoId,
    List<String>? ads,
    String? locationName,
  }) {
    return MediaContent(
      images: images ?? this.images,
      videoId: videoId ?? this.videoId,
      ads: ads ?? this.ads,
      locationName: locationName ?? this.locationName,
    );
  }
}
