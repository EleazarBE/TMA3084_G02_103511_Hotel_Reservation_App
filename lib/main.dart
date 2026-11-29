
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'booking_form_page.dart';

void main() {
  runApp(const HotelReservationApp());
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Verdant Hotel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const BookingFormPage(),
    );
  }
}
