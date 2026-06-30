import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../domain/usecases/get_media_content_usecase.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final GetMediaContentUseCase getMediaContentUseCase;

  DashboardCubit({required this.getMediaContentUseCase}) : super(const DashboardInitial());

  Future<void> loadDashboard() async {
    emit(const DashboardLoading());
    try {
      final content = await getMediaContentUseCase.execute();
      
      // Default fallback location text from FireStore/Mock
      String locationText = content.locationName;
      
      try {
        final position = await _determinePosition();
        final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final city = place.locality ?? place.subAdministrativeArea ?? '';
          final state = place.administrativeArea ?? '';
          final country = place.country ?? '';
          
          if (city.isNotEmpty && state.isNotEmpty) {
            locationText = "$city, $state";
          } else if (city.isNotEmpty) {
            locationText = "$city, $country";
          } else {
            locationText = "${position.latitude.toStringAsFixed(4)}°, ${position.longitude.toStringAsFixed(4)}°";
          }
        } else {
          locationText = "${position.latitude.toStringAsFixed(4)}°, ${position.longitude.toStringAsFixed(4)}°";
        }
      } catch (e) {
        // Log or handle location permission/fetch failures silently, use Firestore locationName fallback
        print("Geolocator location retrieval bypassed: $e");
      }

      emit(DashboardLoaded(content: content, locationText: locationText));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 5),
      ),
    );
  }
}
