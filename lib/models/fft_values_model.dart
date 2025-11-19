class FFTValuesModel {
  final double x;
  final double y;

  FFTValuesModel({required this.x, required this.y});

  factory FFTValuesModel.fromJson(Map<String, dynamic> json) {
    return FFTValuesModel(
      x: json['x'],
      y: json['y'],
    );
  }
}
