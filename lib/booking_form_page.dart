import 'package:flutter/material.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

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

  void _reserveRoom() {
    final formIsValid = _formKey.currentState!.validate();

    setState(() {
      _showPolicyError = !_acceptedPolicy;
    });

    if (!formIsValid || !_acceptedPolicy) {
      return;
    }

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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book a Room'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Guest Information',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Guest Name',
                  hintText: 'Enter your full name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: BookingValidators.validateName,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: 'Enter 10 or 11 digits',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: BookingValidators.validatePhone,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _selectCheckInDate,
                decoration: const InputDecoration(
                  labelText: 'Check-in Date',
                  hintText: 'Select your check-in date',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (_) =>
                    BookingValidators.validateCheckInDate(_checkInDate),
              ),
              const SizedBox(height: 24),

              Text(
                'Number of Guests: $_guestCount',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                value: _guestCount.toDouble(),
                min: 1,
                max: 6,
                divisions: 5,
                label: '$_guestCount',
                onChanged: (value) {
                  setState(() {
                    _guestCount = value.round();
                  });
                },
              ),
              const SizedBox(height: 12),

              Text('Room Type', style: Theme.of(context).textTheme.titleMedium),
              RadioGroup<RoomType>(
                groupValue: _selectedRoom,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedRoom = value;
                    });
                  }
                },
                child: Column(
                  children: [
                    RadioListTile<RoomType>(
                      title: const Text('Single Room'),
                      value: RoomType.single,
                    ),
                    RadioListTile<RoomType>(
                      title: const Text('Double Room'),
                      value: RoomType.double,
                    ),
                    RadioListTile<RoomType>(
                      title: const Text('Family Room'),
                      value: RoomType.family,
                    ),
                  ],
                ),
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Include Breakfast'),
                subtitle: const Text('Add breakfast to your reservation'),
                value: _breakfastIncluded,
                onChanged: (value) {
                  setState(() {
                    _breakfastIncluded = value;
                  });
                },
              ),

              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('I agree to the hotel policies'),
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

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _reserveRoom,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Reserve'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
