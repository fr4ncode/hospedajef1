import 'package:flutter/material.dart';
import 'package:hospedaje_f1/core/colors.dart';

class RoomCard extends StatelessWidget {
  final String roomNumber;
  final Function()? onTap;

  const RoomCard({
    super.key,
    required this.roomNumber,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: SizedBox(
            width: 120,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.bed,
                  color: AppColors.primary500,
                  size: 60,
                ),
                Text(
                  roomNumber,
                  style: const TextStyle(
                    color: AppColors.primary500,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
