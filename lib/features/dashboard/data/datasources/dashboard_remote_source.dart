import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/media_content_model.dart';

abstract class DashboardRemoteSource {
  Future<MediaContentModel> getMediaContent();
}

class DashboardRemoteSourceImpl implements DashboardRemoteSource {
  final FirebaseFirestore? _firestore;

  DashboardRemoteSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore;

  FirebaseFirestore get firestore {
    if (_firestore != null) return _firestore;
    return FirebaseFirestore.instance;
  }

  bool get _isFirebaseConfigured {
    try {
      final app = firestore.app;
      return app.options.apiKey.isNotEmpty &&
          app.options.apiKey != 'mock-api-key';
    } catch (_) {
      return false;
    }
  }

  @override
  Future<MediaContentModel> getMediaContent() async {
    if (_isFirebaseConfigured) {
      try {
        final doc = await firestore
            .collection('dashboard_config')
            .doc('main')
            .get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          return MediaContentModel.fromJson(data);
        }
      } catch (_) {
        // Fallback to mock data on Firestore fetch failure
      }
    }

    // Default High-Fidelity Mock Data (Runs out of the box immediately!)
    await Future.delayed(
      const Duration(milliseconds: 1000),
    ); // Simulate loading
    return const MediaContentModel(
      videoId: 'ScMzIvxBSi4', // A high-quality 4K nature cinematic stream
      images: [
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1447752875215-b2761acb3c5d?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1472214222541-d510753a4907?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=800&q=80',
      ],
      ads: [
        '🚀 SPECIAL PROMOTION: Get 20% off on all Premium Subscriptions this week! Use code TVPREMIUM20.',
        '🌍 ENVIRONMENT DIRECTIVE: Learn more about our carbon offset initiatives and how you can join the green revolution.',
        '📈 MARKET BULLETIN: Technical updates and platform upgrades scheduled for Sunday, July 5th between 02:00 and 04:00 UTC.',
        '✨ NEW ARRIVALS: Exploring cinematic travel vlogs in 4K resolution. Tune in every Friday night for premium features.',
      ],
      locationName: 'Kochi, Kerala',
    );
  }
}
