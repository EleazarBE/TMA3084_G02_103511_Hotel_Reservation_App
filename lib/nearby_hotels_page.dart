import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'firestore_service.dart';
import 'hotel.dart';
import 'hotel_map_widget.dart';

class NearbyHotelsPage extends StatelessWidget {
  const NearbyHotelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nearby Hotels',
          style: TextStyle(
            color: AppColors.forest,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppColors.ivory,
      ),
      body: StreamBuilder<List<Hotel>>(
        stream: FirestoreService().getHotels(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.forest),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load hotels. Please try again.'),
            );
          }

          final hotels = snapshot.data ?? [];

          if (hotels.isEmpty) {
            return const Center(
              child: Text('No hotels available at the moment.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Find Hotels Near You',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(height: 280, child: HotelMapWidget(hotels: hotels)),

              const SizedBox(height: 22),

              const Text(
                'Available Hotels',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(height: 12),

              ...hotels.map((hotel) {
                return Card(
                  color: AppColors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: Color(0xFFEAE7DE)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF2EC),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.hotel_rounded,
                                color: AppColors.forest,
                                size: 27,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Text(
                                hotel.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: AppColors.charcoal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          hotel.description,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.brass,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                '${hotel.latitude}, ${hotel.longitude}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
