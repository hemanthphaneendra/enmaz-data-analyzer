import 'axis_data_model.dart';

class RawDataDetails {
  final String axis;
  final String type;
  final int timestamp;
  final int channel;
  final String fMax;
  final String noOfLines;
  final AxisDataModel axisData;
  final List<double> rawData;

  RawDataDetails({
    required this.axis,
    required this.type,
    required this.timestamp,
    required this.channel,
    required this.fMax,
    required this.noOfLines,
    required this.axisData,
    required this.rawData,
  });

  factory RawDataDetails.fromJson(Map<String, dynamic> json) {
    return RawDataDetails(
      axis: json['axis'],
      type: json['Type'],
      timestamp: json['timestamp'],
      channel: json['channel'],
      fMax: json['fMax'],
      noOfLines: json['noOfLines'],
      axisData: json['axisData'],
      rawData: json['rawData'],
    );
  }
}