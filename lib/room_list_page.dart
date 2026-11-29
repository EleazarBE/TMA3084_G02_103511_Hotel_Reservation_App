import 'package:flutter/material.dart';

import 'app_theme.dart';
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
      'description':
          'A spacious room with a double bed for couples or friends.',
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
        title: const Text(
          'Choose Your Room',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.forest,
          ),
        ),
        backgroundColor: AppColors.ivory,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR RESERVATION',
                  style: TextStyle(
                    color: AppColors.brass,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Booking Summary',
                  style: TextStyle(
                    color: AppColors.charcoal,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  color: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: Color(0xFFEAE7DE)),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(16),
                      ),
                    ),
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
                        _summaryRow(
                          'Selected Room',
                          widget.roomType.displayName,
                        ),
                        _summaryRow(
                          'Breakfast',
                          widget.breakfastIncluded
                              ? 'Included'
                              : 'Not included',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'EXPLORE YOUR OPTIONS',
              style: TextStyle(
                color: AppColors.brass,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Available Rooms',
              style: TextStyle(
                color: AppColors.charcoal,
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            ExpansionPanelList(
              elevation: 0,
              expandedHeaderPadding: const EdgeInsets.symmetric(vertical: 4),
              materialGapSize: 10,
              dividerColor: Colors.transparent,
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
                    return Material(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF2EC),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            room['icon'] as IconData,
                            size: 27,
                            color: AppColors.forest,
                          ),
                        ),
                        title: Text(
                          room['name'] as String,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(room['price'] as String),
                      ),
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
                          child: ElevatedButton.icon(
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 17,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.forest,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${room['name']} selected'),
                                ),
                              );
                            },
                            label: const Text('Select Room'),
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
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }
}
