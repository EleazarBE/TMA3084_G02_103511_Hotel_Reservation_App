import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_theme.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';
import 'nearby_hotels_page.dart';
import 'ai_assistant_page.dart';

typedef ReservationWriter = Future<void> Function(Map<String, dynamic> data);

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    this.currentUserIdProvider,
    this.reservationWriter,
  });

  final String? Function()? currentUserIdProvider;
  final ReservationWriter? reservationWriter;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();

  DateTime? _checkInDate;
  int _guestCount = 1;
  RoomType _selectedRoom = RoomType.single;
  bool _breakfastIncluded = false;
  bool _acceptedPolicy = false;
  bool _showPolicyError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectCheckInDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _checkInDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
      helpText: 'SELECT CHECK-IN DATE',
    );

    if (selectedDate != null) {
      setState(() {
        _checkInDate = selectedDate;
        _dateController.text =
            '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
      });
    }
  }

  Future<void> _reserveRoom() async {
    final formIsValid = _formKey.currentState!.validate();

    setState(() {
      _showPolicyError = !_acceptedPolicy;
    });

    if (!formIsValid || !_acceptedPolicy) {
      return;
    }

    final userId =
        widget.currentUserIdProvider?.call() ??
        FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in before making a reservation.'),
        ),
      );
      return;
    }

    try {
      final reservationData = {
        'userId': userId,
        'guestName': _nameController.text.trim(),
        'phoneNumber': _phoneController.text.trim(),
        'checkInDate': Timestamp.fromDate(_checkInDate!),
        'guestCount': _guestCount,
        'roomType': _selectedRoom.displayName,
        'breakfastIncluded': _breakfastIncluded,
        'status': 'pending_room_selection',
        'createdAt': FieldValue.serverTimestamp(),
      };

      if (widget.reservationWriter != null) {
        await widget.reservationWriter!(reservationData);
      } else {
        await FirebaseFirestore.instance
            .collection('reservations')
            .add(reservationData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation details submitted successfully!'),
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RoomListPage(
            guestName: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            checkInDate: _checkInDate!,
            guestCount: _guestCount,
            roomType: _selectedRoom,
            breakfastIncluded: _breakfastIncluded,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save reservation: $e')));
    }
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.charcoal,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildHotelHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: AppColors.brass,
                  size: 25,
                ),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'THE VERDANT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.1,
                    ),
                  ),
                  Text(
                    'HOTEL & RETREAT',
                    style: TextStyle(
                      color: AppColors.brass,
                      fontSize: 10,
                      letterSpacing: 2.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(Icons.spa_outlined, color: AppColors.brass, size: 27),
            ],
          ),
          const SizedBox(height: 27),
          const Text(
            'A stay worth\nremembering.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your comfort begins with a thoughtful reservation.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 19),
          Container(
            width: 42,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.brass,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestInformationCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAE7DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            'Guest Information',
            'Tell us a little about yourself.',
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Guest Name',
              hintText: 'Enter your full name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: BookingValidators.validateName,
          ),
          const SizedBox(height: 17),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: 'Enter 10 or 11 digits',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: BookingValidators.validatePhone,
          ),
          const SizedBox(height: 17),
          TextFormField(
            controller: _dateController,
            readOnly: true,
            onTap: _selectCheckInDate,
            decoration: const InputDecoration(
              labelText: 'Check-in Date',
              hintText: 'Select your check-in date',
              prefixIcon: Icon(Icons.calendar_month_outlined),
              suffixIcon: Icon(Icons.arrow_drop_down),
            ),
            validator: (_) =>
                BookingValidators.validateCheckInDate(_checkInDate),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingPreferencesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAE7DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading('Your Stay', 'Customise your reservation.'),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(
                Icons.people_outline,
                color: AppColors.forest,
                size: 21,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Number of Guests',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Text(
                  '$_guestCount Guests',
                  key: ValueKey<int>(_guestCount),
                  style: const TextStyle(
                    color: AppColors.forest,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: _guestCount.toDouble(),
            min: 1,
            max: 6,
            divisions: 5,
            label: '$_guestCount',
            activeColor: AppColors.forest,
            onChanged: (value) {
              setState(() {
                _guestCount = value.round();
              });
            },
          ),
          const Divider(height: 28),
          const Text(
            'Preferred Room Type',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          RadioGroup<RoomType>(
            groupValue: _selectedRoom,
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedRoom = value;
                });
              }
            },
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  RadioListTile<RoomType>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Single Room'),
                    secondary: const Icon(Icons.bed_outlined),
                    value: RoomType.single,
                  ),
                  RadioListTile<RoomType>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Double Room'),
                    secondary: const Icon(Icons.king_bed_outlined),
                    value: RoomType.double,
                  ),
                  RadioListTile<RoomType>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Family Room'),
                    secondary: const Icon(Icons.meeting_room_outlined),
                    value: RoomType.family,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 28),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _breakfastIncluded
                  ? const Color(0xFFEAF2EC)
                  : AppColors.ivory,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _breakfastIncluded
                    ? AppColors.forestLight
                    : Colors.transparent,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(
                  Icons.free_breakfast_outlined,
                  color: AppColors.forest,
                ),
                title: const Text(
                  'Include Breakfast',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Add breakfast to your reservation',
                  style: TextStyle(fontSize: 12),
                ),
                value: _breakfastIncluded,
                activeTrackColor: AppColors.forest,
                onChanged: (value) {
                  setState(() {
                    _breakfastIncluded = value;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicySection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAE7DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'I agree to the hotel policies',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              value: _acceptedPolicy,
              onChanged: (value) {
                setState(() {
                  _acceptedPolicy = value ?? false;
                  if (_acceptedPolicy) {
                    _showPolicyError = false;
                  }
                });
              },
            ),
          ),
          if (_showPolicyError)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 8),
              child: Text(
                'Please accept the hotel policy',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Book a Room',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'AI Hotel Assistant',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AiAssistantPage(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHotelHeader(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NearbyHotelsPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.location_on_outlined),
                  label: const Text('Explore Nearby Hotels'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.forest,
                    side: const BorderSide(color: AppColors.forest),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _buildGuestInformationCard(),
              const SizedBox(height: 18),
              _buildBookingPreferencesCard(),
              const SizedBox(height: 18),
              _buildPolicySection(),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _reserveRoom,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Reserve'),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'THE VERDANT HOTEL  �  YOUR STAY, OUR CARE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
