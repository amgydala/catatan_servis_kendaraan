class ServiceRecord {
  final int? id;
  final int vehicleId;
  final DateTime date;
  final int km;
  final String serviceType;
  final int cost;
  final String workshop;

  const ServiceRecord({
    this.id,
    required this.vehicleId,
    required this.date,
    required this.km,
    required this.serviceType,
    required this.cost,
    required this.workshop,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'vehicle_id': vehicleId,
        'date': date.toIso8601String(),
        'km': km,
        'service_type': serviceType,
        'cost': cost,
        'workshop': workshop,
      };

  factory ServiceRecord.fromMap(Map<String, dynamic> map) => ServiceRecord(
        id: map['id'] as int?,
        vehicleId: map['vehicle_id'] as int,
        date: DateTime.parse(map['date'] as String),
        km: map['km'] as int,
        serviceType: map['service_type'] as String,
        cost: map['cost'] as int,
        workshop: map['workshop'] as String,
      );
}