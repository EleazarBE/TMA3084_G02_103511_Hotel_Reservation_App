import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'app_theme.dart';
import 'hotel.dart';
import 'location_service.dart';

class HotelMapWidget extends StatefulWidget {
  const HotelMapWidget({super.key, required this.hotels});

  final List<Hotel> hotels;

  static const LatLng fcsitLocation = LatLng(1.468375, 110.428875);

  @override
  State<HotelMapWidget> createState() => _HotelMapWidgetState();
}

class _HotelMapWidgetState extends State<HotelMapWidget> {
  final MapController _mapController = MapController();

  LatLng? _currentLocation;
  bool _isLocating = false;

  Future<void> _locateMe() async {
    setState(() {
      _isLocating = true;
    });

    try {
      final position = await LocationService().getCurrentLocation();

      final userLocation = LatLng(position.latitude, position.longitude);

      if (widget.hotels.isEmpty) {
        throw Exception('No hotels are available.');
      }

      final distanceCalculator = Distance();

      Hotel nearestHotel = widget.hotels.first;

      double nearestDistance = distanceCalculator.as(
        LengthUnit.Kilometer,
        userLocation,
        LatLng(nearestHotel.latitude, nearestHotel.longitude),
      );

      for (final hotel in widget.hotels.skip(1)) {
        final distance = distanceCalculator.as(
          LengthUnit.Kilometer,
          userLocation,
          LatLng(hotel.latitude, hotel.longitude),
        );

        if (distance < nearestDistance) {
          nearestDistance = distance;
          nearestHotel = hotel;
        }
      }

      if (!mounted) return;

      setState(() {
        _currentLocation = userLocation;
        _isLocating = false;
      });

      _mapController.move(userLocation, 16);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nearest hotel: ${nearestHotel.name} '
            '(${nearestDistance.toStringAsFixed(2)} km away)',
          ),
          backgroundColor: AppColors.forest,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLocating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[
      Marker(
        point: HotelMapWidget.fcsitLocation,
        width: 110,
        height: 65,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school, color: AppColors.forest, size: 32),
            Text(
              'FCSIT UNIMAS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.forest,
              ),
            ),
          ],
        ),
      ),

      ...widget.hotels.map(
        (hotel) => Marker(
          point: LatLng(hotel.latitude, hotel.longitude),
          width: 110,
          height: 65,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, color: AppColors.brass, size: 36),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  hotel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      if (_currentLocation != null)
        Marker(
          point: _currentLocation!,
          width: 45,
          height: 45,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 35),
        ),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: HotelMapWidget.fcsitLocation,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.hotel_reservation_app',
              ),
              MarkerLayer(markers: markers),
              ExpandableAttributionLayer(
                alignment: Alignment.bottomLeft,
                expandedBuilder: (context) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(fontSize: 11, color: Colors.black),
                    ),
                  );
                },
              ),
            ],
          ),

          Positioned(
            right: 12,
            bottom: 12,
            child: Tooltip(
              message: 'Locate Me',
              child: FloatingActionButton.small(
                heroTag: 'locateMeButton',
                backgroundColor: AppColors.forest,
                foregroundColor: Colors.white,
                onPressed: _isLocating ? null : _locateMe,
                child: _isLocating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.my_location),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
