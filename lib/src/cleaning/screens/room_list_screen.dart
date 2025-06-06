import 'package:flutter/material.dart';
import 'package:hospedaje_f1/src/cleaning/services/room_service.dart';
import 'package:hospedaje_f1/src/cleaning/widgets/room_card.dart';
import 'package:hospedaje_f1/core/colors.dart';
import 'package:hospedaje_f1/src/navigation/routes.dart';
import 'package:hospedaje_f1/src/cleaning/models/room.dart';
import 'package:hospedaje_f1/src/cleaning/models/cleaning.dart';
import 'package:hospedaje_f1/src/layout/layout.dart';
import 'package:hospedaje_f1/src/cleaning/services/cleaning_service.dart';
import 'package:intl/intl.dart';

class RoomListScreen extends StatefulWidget {
  const RoomListScreen({super.key});

  @override
  _RoomListScreenState createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  List<Room> rooms = [];
  List<Cleaning> cleaningsInProcess = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => loading = true);
    try {
      final roomList = await RoomService.getRooms();
      final cleaningsList = await CleaningService.getCleaningsByFilter(
        employeeId: 1,
        status: 'EN_PROCESO',
      );
      setState(() {
        rooms = roomList;
        cleaningsInProcess = cleaningsList;
      });
    } catch (_) {} finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Layout(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTitleBar(),
            if (!loading && cleaningsInProcess.isNotEmpty)
              _buildCleaningsInProcess(),
            const SizedBox(height: 4),
            Expanded(child: _buildRoomList()),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleBar() {
    return Container(
      width: double.infinity,
      decoration: _cardDecoration(),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      margin: const EdgeInsets.only(bottom: 16),
      height: 60,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.home),
            color: Colors.black,
          ),
          const Expanded(
            child: Text(
              'Habitaciones para limpiar',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCleaningsInProcess() {
  final dateFormatter = DateFormat('yyyy-MM-dd HH:mm');

  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.grey.shade300,
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.all(8),
    margin: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: Text(
            '- Limpiezas en proceso',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        ...cleaningsInProcess.map((cleaning) {
          return GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.cleaningProgress,
                arguments: {
                  'cleaningId': cleaning.id,
                  'roomId': cleaning.roomId,
                },
              );
            },
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.bed, color: AppColors.primary500),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Habitación ${cleaning.roomNumber}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary500,
                      ),
                    ),
                  ),
                  Text(
                    dateFormatter.format(cleaning.startDate.toLocal()),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    ),
  );
}

  
  
  Widget _buildRoomList() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double spacing = 8;
        final int crossAxisCount = 3;
        final double cardWidth =
            (constraints.maxWidth - (spacing * (crossAxisCount - 1))) /
                crossAxisCount;

        return Align(
          alignment: Alignment.topCenter,
          child: Wrap(
            alignment: WrapAlignment.start,
            spacing: spacing,
            runSpacing: spacing,
            children: rooms.map((room) {
              return SizedBox(
                width: cardWidth,
                child: RoomCard(
                  roomNumber: room.roomNumber,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.cleaningStart,
                      arguments: room.id,
                    );
                  },
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.secondary100,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black26,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
