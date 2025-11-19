class AxisDataModel {
  final double acceleration;
  final double accelerationEnvelope;
  final double velocity;
  final String axis;

  AxisDataModel({
    required this.acceleration,
    required this.accelerationEnvelope,
    required this.velocity,
    required this.axis,
  });

  factory AxisDataModel.fromJson(Map<String, dynamic> json) {
    return AxisDataModel(
      acceleration: json['acceleration'],
      accelerationEnvelope: json['accelerationEnvelope'],
      velocity: json['velocity'],
      axis: json['axis'],
    );
  }
}
