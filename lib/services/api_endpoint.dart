class ApiEndpoint {
  static serviceDevice({
    required String ipAddress,
  }) =>
      '$ipAddress/24Bit/repair';

  static recordData({
    required String ipAddress,
  }) =>
      '$ipAddress/32Bit/iepe32bit';

  static getFFTSeries({
    required String ipAddress,
  }) =>
      '$ipAddress/32Bit/fft';

  static downloadRawData({
    required String ipAddress,
  }) =>
      '$ipAddress/24Bit/files';

  static downloadUffData({
    required String ipAddress,
  }) =>
      '$ipAddress/24Bit/files_Uff';
}