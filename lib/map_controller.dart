// lib/map_controller.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart'; // Ensure this path is correct

class MapController extends ChangeNotifier {

  static const LatLng _initialTargetLocation = LatLng(23.81, 90.41);
  static const CameraPosition initialCameraPosition = CameraPosition(
    target: _initialTargetLocation,
    zoom: 14,
  );

  LatLng? _origin;
  LatLng? _destination;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  bool _isSettingOrigin = true;
  bool _isLocating = false;
  GoogleMapController? _mapController;

  final LocationService _locationService;
  MapController(this._locationService) {

    _markers.add(
      Marker(

        markerId: const MarkerId('initial_view'),
          position: _initialTargetLocation,
         infoWindow: const InfoWindow(title: 'Initial View Center'),
          icon: BitmapDescriptor.defaultMarker,
      ),
    );
  }


  LatLng? get origin => _origin;
  LatLng? get destination => _destination;
  Set<Marker> get markers => _markers;
   Set<Polyline> get polylines => _polylines;
  bool get isSettingOrigin => _isSettingOrigin;
    bool get isLocating => _isLocating;
  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }void disposeMapController() {
    _mapController?.dispose();
  }




  void _updateMarkers() {
    final Set<Marker> existingCurrentLocationMarker = _markers.where((m) => m.markerId.value == 'current_location').toSet();
    _markers.clear();
    _markers.addAll(existingCurrentLocationMarker);

    if (_origin != null) {
      _markers.add(Marker(
        markerId: const MarkerId('origin'),
        position: _origin!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ));
    }
    if (_destination != null) {
      _markers.add(Marker(
        markerId: const MarkerId('destination'),
        position: _destination!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ));
    }
    notifyListeners();
  }

  Future<void> clearMap() async {
    _origin = null;
    _destination = null;
    _polylines.clear();
    _isSettingOrigin = true;
    _updateMarkers();
    _markers.add(
      Marker(
        markerId: const MarkerId('initial_view'),
        position: _initialTargetLocation,
        infoWindow: const InfoWindow(title: 'Initial View Center'),
        icon: BitmapDescriptor.defaultMarker,
      ),
    );
    notifyListeners();
  }

  Future<void> getDirections() async {
    _polylines.clear();
    if (_origin != null && _destination != null) {
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_origin!, _destination!],
          color: Colors.blue.shade700,
          width: 6,
        ),
      );
      _fitMapToRoute();
    }
    notifyListeners();
  }

  void _fitMapToRoute() {
    if (_origin == null || _destination == null || _mapController == null) return;
    final LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        _origin!.latitude < _destination!.latitude ? _origin!.latitude : _destination!.latitude,
        _origin!.longitude < _destination!.longitude ? _origin!.longitude : _destination!.longitude,
      ),
      northeast: LatLng(
        _origin!.latitude > _destination!.latitude ? _origin!.latitude : _destination!.latitude,
        _origin!.longitude > _destination!.longitude ? _origin!.longitude : _destination!.longitude,
      ),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 80),
    );
  }

  Future<void> handleSetPointAtCenter(
      Function(String title, String content) onSetError,
      Function(bool isOrigin) onPointSet,
      ) async {
    if (_mapController == null) return;

    final LatLngBounds visibleRegion = await _mapController!.getVisibleRegion();
    final LatLng centerPoint = LatLng(
      (visibleRegion.northeast.latitude + visibleRegion.southwest.latitude) / 2,
      (visibleRegion.northeast.longitude + visibleRegion.southwest.longitude) / 2,
    );

    if (_isSettingOrigin) {
      _origin = centerPoint;
    } else {
      _destination = centerPoint;
    }

    _isSettingOrigin = !_isSettingOrigin;

    _updateMarkers();
    onPointSet(!_isSettingOrigin);

    if (_origin != null && _destination != null) {
      await getDirections();
    } else {
      _polylines.clear();
      notifyListeners();
    }
  }

  Future<void> goToCurrentLocation(Function(String title, String content) onError) async {
    if (_mapController == null || _isLocating) return;

    _isLocating = true;
    notifyListeners();

    try {
      final Position? position = await _locationService.determinePosition(onError);

      if (position != null) {
        final target = LatLng(position.latitude, position.longitude);
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: target, zoom: 16),
          ),
        );

        _markers.removeWhere((m) => m.markerId.value == 'current_location');
        _markers.add(
          Marker(
            markerId: const MarkerId('current_location'),
            position: target,
            infoWindow: const InfoWindow(title: 'Your Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
          ),
        );
      }
    } catch (e) {

    }

    _isLocating = false;
    notifyListeners();
  }
}