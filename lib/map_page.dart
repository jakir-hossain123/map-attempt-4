import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'map_controller.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  void _showErrorDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showStatusSnackbar(BuildContext context, bool isOriginSet) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isOriginSet
            ? 'Origin Set (Green). Ready to set Destination.'
            : 'Destination Set (Red). Drawing straight path.'
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<MapController>(
      builder: (context, controller, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Map Direction Simulator'),
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
          ),
          body: Stack(
            children: [
              GoogleMap(
                zoomControlsEnabled: false,
                initialCameraPosition: MapController.initialCameraPosition,
                markers: controller.markers,
                polylines: controller.polylines,
                onMapCreated: controller.onMapCreated,
              ),

              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 48,
                    color: controller.isSettingOrigin ? Colors.green.shade700 : Colors.red.shade700,
                    shadows: const [Shadow(blurRadius: 8.0, color: Colors.black54, offset: Offset(0, 4))],
                  ),
                ),
              ),


              if (controller.isLocating)
                Container(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            'Finding your location...',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          floatingActionButton: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              FloatingActionButton(
                heroTag: 'clearMap',
                onPressed: () async {
                  await controller.clearMap();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Map cleared. Ready to set Origin.')),
                  );
                },
                backgroundColor: Colors.grey.shade700,
                foregroundColor: Colors.white,
                tooltip: 'Clear Origin, Destination and Route',
                child: const Icon(Icons.clear),
              ),

              const SizedBox(height: 16),

              FloatingActionButton(
                heroTag: 'setPoint',
                onPressed: () => controller.handleSetPointAtCenter(
                      (t, c) => _showErrorDialog(context, t, c),
                      (isOrigin) => _showStatusSnackbar(context, isOrigin),
                ),
                backgroundColor: controller.isSettingOrigin ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
                tooltip: controller.isSettingOrigin ? 'Set Origin' : 'Set Destination',
                child: const Icon(Icons.add_location_alt),
              ),

              const SizedBox(height: 16),

              FloatingActionButton(
                heroTag: 'recenter',
                onPressed: () => controller.goToCurrentLocation(
                      (t, c) => _showErrorDialog(context, t, c),
                ),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                tooltip: 'Go to Current Location',
                child: controller.isLocating
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : const Icon(Icons.gps_fixed),
              ),
            ],
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }
}