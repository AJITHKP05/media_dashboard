import '../../domain/entities/media_content.dart';

abstract class DashboardState {
  const DashboardState();
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final MediaContent content;
  final String locationText;
  
  const DashboardLoaded({
    required this.content,
    required this.locationText,
  });

  DashboardLoaded copyWith({
    MediaContent? content,
    String? locationText,
  }) {
    return DashboardLoaded(
      content: content ?? this.content,
      locationText: locationText ?? this.locationText,
    );
  }
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
}
