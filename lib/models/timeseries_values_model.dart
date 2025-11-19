class TimeSeriesValuesModel {
  final double x;
  final double y;

  TimeSeriesValuesModel({required this.x, required this.y});

  factory TimeSeriesValuesModel.fromJson(Map<String, dynamic> json) {
    return TimeSeriesValuesModel(
      x: json['x'],
      y: json['y'],
    );
  }
}