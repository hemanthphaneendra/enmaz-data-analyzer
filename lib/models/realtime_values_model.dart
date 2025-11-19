import 'axis_data_model.dart';

class RealtimeValuesModel {
  final int timeStamp;
  final AxisDataModel axisData;
  final String readingName;

  RealtimeValuesModel({
    required this.timeStamp,
    required this.axisData,
    required this.readingName,
  });

  factory RealtimeValuesModel.fromJson(Map<String, dynamic> json) {
    return RealtimeValuesModel(
      timeStamp: json['timeStamp'],
      axisData: json['axisData'],
      readingName: json['readingName'] ?? '',
    );
  }
}
