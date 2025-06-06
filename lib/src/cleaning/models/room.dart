import 'room_product_assignment.dart'; 

class Room {
  final int id;
  final String roomNumber;
  final String description;
  final double dailyPrice;
  final double hourlyPrice;
  final String status;
  final String statusCleaning;
  final int roomTypeId;
  final int roomFloorNumber;
  final List<RoomProductAssignment> productsAssignments;

  Room({
    required this.id,
    required this.roomNumber,
    required this.description,
    required this.dailyPrice,
    required this.hourlyPrice,
    required this.status,
    required this.statusCleaning,
    required this.roomTypeId,
    required this.roomFloorNumber,
    required this.productsAssignments,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    final products = (json['roomProductAssignments'] as List<dynamic>? ?? [])
        .map((p) => RoomProductAssignment.fromJson(p))
        .toList();

    return Room(
      id: json['id'] ?? 0,
      roomNumber: json['number'] ?? 'No disponible',
      description: json['description'] ?? 'No disponible',
      dailyPrice: json['dailyPrice']?.toDouble() ?? 0.0,
      hourlyPrice: json['hourPrice']?.toDouble() ?? 0.0,
      status: json['status'] ?? 'Desconocido',
      statusCleaning: json['statusCleaning'] ?? 'Desconocido',
      roomTypeId: json['roomTypeId'] ?? 0,
      roomFloorNumber: json['floor'] ?? 0,
      productsAssignments: products,
    );
  }

  @override
  String toString() {
    return 'Room{id: $id, roomNumber: $roomNumber, description: $description, dailyPrice: $dailyPrice, hourlyPrice: $hourlyPrice, status: $status, statusCleaning: $statusCleaning, roomTypeId: $roomTypeId, roomFloorNumber: $roomFloorNumber, productsAssignments: $productsAssignments}';
  }
}
