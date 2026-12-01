enum VehicleType {
  motor,
  mobil;

  String get label => this == VehicleType.motor ? 'Motor' : 'Mobil';

  static VehicleType fromName(String name) =>
      VehicleType.values.firstWhere((e) => e.name == name);
}