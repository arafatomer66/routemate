import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../../../core/constants/app_colors.dart';

class PinPickerScreen extends StatefulWidget {
  final LatLng initial;
  final String title;

  const PinPickerScreen({
    super.key,
    required this.initial,
    required this.title,
  });

  @override
  State<PinPickerScreen> createState() => _PinPickerScreenState();
}

class _PinPickerScreenState extends State<PinPickerScreen> {
  MapLibreMapController? _map;
  late LatLng _picked = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          MapLibreMap(
            styleString: 'https://demotiles.maplibre.org/style.json',
            initialCameraPosition: CameraPosition(target: widget.initial, zoom: 13),
            onMapCreated: (c) => _map = c,
            onCameraIdle: () {
              final pos = _map?.cameraPosition;
              if (pos != null) setState(() => _picked = pos.target);
            },
          ),
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: Icon(Icons.location_on,
                    size: 48, color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: () => Get.back(result: _picked),
            child: const Text('Confirm pin'),
          ),
        ),
      ),
    );
  }
}
