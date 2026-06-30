import '../../domain/entities/media_content.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteSource remoteSource;

  DashboardRepositoryImpl({required this.remoteSource});

  @override
  Future<MediaContent> getMediaContent() {
    return remoteSource.getMediaContent();
  }
}
