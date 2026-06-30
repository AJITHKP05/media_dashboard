import '../entities/media_content.dart';
import '../repositories/dashboard_repository.dart';

class GetMediaContentUseCase {
  final DashboardRepository repository;

  GetMediaContentUseCase({required this.repository});

  Future<MediaContent> execute() {
    return repository.getMediaContent();
  }
}
