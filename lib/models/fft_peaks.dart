class FFTPeaksModel {
  final double x;
  final double y;

  FFTPeaksModel({required this.x, required this.y});

  factory FFTPeaksModel.fromJson(Map<String, dynamic> json) {
    return FFTPeaksModel(
      x: json['x'],
      y: json['y'],
    );
  }
}