class OdometerRecord {
  final int? id;
  final int vehicleId;
  final DateTime date;
  final int km;

  const OdometerRecord({
    this.id,
    required this.vehicleId,
    required this.date,
    required this.km,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'vehicle_id': vehicleId,
        'date': date.toIso8601String(),
        'km': km,
      };

  factory OdometerRecord.fromMap(Map<String, dynamic> map) => OdometerRecord(
        id: map['id'] as int?,
        vehicleId: map['vehicle_id'] as int,
        date: DateTime.parse(map['date'] as String),
        km: map['km'] as int,
      );
}