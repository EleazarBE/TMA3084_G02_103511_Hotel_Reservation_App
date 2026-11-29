import 'package:flutter/material.dart';

import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.guestName,
    required this.phone,
    required this.checkInDate,
    required this.guestCount,
    required this.roomType,
    required this.breakfastIncluded,
  });

  final String guestName;
  final String phone;
  final DateTime checkInDate;
  final int guestCount;
  final RoomType roomType;
  final bool breakfastIncluded;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  final List<bool> _isExpanded = [false, false, true];

  final List<Map<String, dynamic>> _rooms = [
    {
      'name': 'Single Room',
      'description': 'A comfortable room suitable for one guest.',
      'capacity': '1 guest',
      'price': 'RM 120 / night',
      'icon': Icons.single_bed,
    },
    {
      'name': 'Double Room',
      'description': 'A spacious room with a double bed for couples or friends.',
      'capacity': '2 guests',
      'price': 'RM 200 / night',
      'icon': Icons.bed,
    },
    {
      'name': 'Family Room',
      'description': 'A large room with extra space for families and groups.',
      'capacity': 'Up to 6 guests',
      'price': 'RM 320 / night',
      'icon': Icons.king_bed,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _summaryRow('Guest Name', widget.guestName),
                    _summaryRow('Phone Number', widget.phone),
                    _summaryRow(
                      'Check-in Date',
                      '${widget.checkInDate.day}/'
                          '${widget.checkInDate.month}/'
                          '${widget.checkInDate.year}',
                    ),
                    _summaryRow('Number of Guests', '${widget.guestCount}'),
                    _summaryRow('Selected Room', widget.roomType.displayName),
                    _summaryRow(
                      'Breakfast',
                      widget.breakfastIncluded ? 'Included' : 'Not included',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Available Rooms',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ExpansionPanelList(
              expansionCallback: (panelIndex, isExpanded) {
                setState(() {
                  _isExpanded[panelIndex] = isExpanded;
                });
              },
              children: List.generate(_rooms.length, (index) {
                final room = _rooms[index];

                return ExpansionPanel(
                  canTapOnHeader: true,
                  isExpanded: _isExpanded[index],
                  headerBuilder: (context, isExpanded) {
                    return ListTile(
                      leading: Icon(
                        room['icon'] as IconData,
                        size: 32,
                      ),
                      title: Text(
                        room['name'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(room['price'] as String),
                    );
                  },
                  body: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(room['description'] as String),
                        const SizedBox(height: 8),
                        Text('Capacity: ${room['capacity']}'),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${room['name']} selected',
                                  ),
                                ),
                              );
                            },
                            child: const Text('Select Room'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
