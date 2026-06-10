class SensorData {
  final String binStatus;
  final int battery;

  SensorData({
    required this.binStatus,
    required this.battery,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      binStatus: json['bin_status']?.toString() ?? 'unknown',
      battery: int.tryParse(json['battery']?.toString() ?? '') ?? 100,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bin_status': binStatus,
      'battery': battery,
    };
  }
}
