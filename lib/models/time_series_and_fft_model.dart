class TimeSeriesAndFFTModel {
  final double fftMax;
  final double fftMin;
  final List fftValues;
  final double twfMax;
  final double twfMin;
  final List timeSeriesValues;
  final List peaks;

  TimeSeriesAndFFTModel({
    required this.fftMax,
    required this.fftMin,
    required this.fftValues,
    required this.twfMax,
    required this.twfMin,
    required this.timeSeriesValues,
    required this.peaks,
  });

  factory TimeSeriesAndFFTModel.fromJson(Map<String, dynamic> json) {
    return TimeSeriesAndFFTModel(
      fftMax: json['fftMax'],
      fftMin: json['fftMin'],
      fftValues: json['fftValues'],
      twfMax: json['twfMax'],
      twfMin: json['twfMin'],
      timeSeriesValues: json['timeSeriesValues'],
      peaks: json['peaks'],
    );
  }
}
