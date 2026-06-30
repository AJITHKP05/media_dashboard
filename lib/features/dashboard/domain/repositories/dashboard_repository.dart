import '../entities/media_content.dart';

abstract class DashboardRepository {
  Future<MediaContent> getMediaContent();
}
