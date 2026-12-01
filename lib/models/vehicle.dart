import 'vehicle_type.dart';

class Vehicle {
  final int? id;
  final String name;
  final VehicleType type;
  final String plateNumber;

  const Vehicle({
    this.id,
    required this.name,
    required this.type,
    required this.plateNumber,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type.name,
        'plate_number': plateNumber,
      };

  factory Vehicle.fromMap(Map<String, dynamic> map) => Vehicle(
        id: map['id'] as int?,
        name: map['name'] as String,
        type: VehicleType.fromName(map['type'] as String),
        plateNumber: map['plate_number'] as String,
      );
}