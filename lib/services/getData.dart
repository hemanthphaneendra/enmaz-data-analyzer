import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/axis_data_model.dart';
import '../models/raw_data_details.dart';
import '../models/realtime_values_model.dart';
import '../models/time_series_and_fft_model.dart';
import 'api_service.dart';

class GetDataService {
  serviceDevice({required BuildContext context}) async {
    try {
      final response = await ApiService.serviceDevice(
        ipAddress: 'http://192.168.5.1:5000',
      );

      if (response != null) {
        return response.data;
      }
    } catch (e) {
      printError(info: e.toString());
      return '';
    }
  }

  recordData({
    context,
    axis,
    oneAxis,
    channel,
    fMax,
    noOfLines,
    sensitivity,
    required readingName,
  }) async {
    try {
      var time = (DateTime.now().millisecondsSinceEpoch / 1000).toString();
      var epochTime = int.parse(time.split('.')[0]);

      var data = {};

      if(axis == 'Single') {
        data = {
          "axis": axis,
          "epochTime": epochTime,
          "channel": channel,
          "fMax": fMax,
          "noOfLines": noOfLines,
          "sensitivity": sensitivity,
          "readingName": readingName,
          "bearingLocation_name": '',
          "machine_name": '',
        };
      } else {
        data = {
          "axis": axis,
          "one_axis": oneAxis,
          "epochTime": epochTime,
          "channel": channel,
          "fMax": fMax,
          "noOfLines": noOfLines,
          "sensitivity": sensitivity,
          "readingName": readingName,
          "bearingLocation_name": '',
          "machine_name": '',
        };
      }

      final response = await ApiService.recordData(
        data: data,
        ipAddress: 'http://192.168.5.1:5000',
      );

      if (response != null && response.statusCode == 200) {
        Map<String, dynamic> data = response.data['data'];

        Map<String, dynamic> axisData = data['axisData'];

        AxisDataModel axisDataModel = AxisDataModel.fromJson({
          'acceleration': axisData['Acceleration'],
          'velocity': axisData['Velocity'],
          'accelerationEnvelope': axisData['AccelerationEnvelope'],
          'axis': axisData['axis'],
        });
        return RealtimeValuesModel.fromJson({
          'axisData': axisDataModel,
          'timeStamp': data['timestamp'],
          'readingName': data['readingName'] ?? '',
        });
      }
      if (response != null && response.statusCode == 500) {
        Map<String, dynamic> data = response.data;
        String errorMessage = data['Error'];

        return errorMessage;
      }
    } catch (e) {
      printError(info: e.toString());
      return '';
    }
  }

  getFFTSeriesData({
    context,
    timeStamp,
    type,
    required floorNoiseAttenuationFactor,
    floorNoiseThresholdPercentage,
    cf,
  }) async {
    try {
      var data = {
        "Type": type,
        "timestamp": timeStamp,
        "floorNoiseAttenuationFactor": floorNoiseAttenuationFactor,
        "floorNoiseThresholdPercentage": floorNoiseThresholdPercentage,
        "cf": cf,
      };

      final response = await ApiService.getFftSeriesData(
        data: data,
        ipAddress: 'http://192.168.5.1:5000',
      );

      if (response != null) {
        if (response == 'Data not Found') {
          return TimeSeriesAndFFTModel(
            fftMax: 0.0,
            fftMin: 0.0,
            fftValues: [],
            twfMax: 0.0,
            twfMin: 0.0,
            timeSeriesValues: [],
            peaks: [],
          );
        } else {
          final Map<String, dynamic> data = response.data;
          List fftList = data['FFT'];
          List timeSeriesList = data['Timeseries'];
          List peaks = data['Peaks'] ?? [];

          // List<FFTValuesModel> fftValues = [];
          // List<TimeSeriesValuesModel> timeSeriesValues = [];
          //
          // fftValues = fftList.map((e) {
          //   return FFTValuesModel.fromJson({
          //     'x': e[0],
          //     'y': e[1],
          //   });
          // }).toList();
          //
          // timeSeriesValues = timeSeriesList.map((e) {
          //   return TimeSeriesValuesModel.fromJson({
          //     'x': e[0],
          //     'y': e[1],
          //   });
          // }).toList();

          return TimeSeriesAndFFTModel.fromJson({
            'fftMax': data['fft_max'],
            'fftMin': data['fft_min'],
            'fftValues': fftList,
            'twfMax': data['twf_max'],
            'twfMin': data['twf_min'],
            'timeSeriesValues': timeSeriesList,
            'peaks': peaks,
          });
        }
      }
      return null;
    } catch (e) {
      printError(info: e.toString());
      return null;
    }
  }

  downloadRawData({required BuildContext context, required timestamp}) async {
    try {
      var data = {
        "file": "$timestamp.json",
        "bearingLocation_name": '',
        "machine_name": '',
      };

      final response = await ApiService.downloadRawData(
        ipAddress: 'http://192.168.5.1:5000',
        data: data,
      );

      if (response != null) {
        Map<String, dynamic> data = response.data;
        final AxisDataModel axisData = AxisDataModel.fromJson({
          'acceleration': data['data']['Acceleration'],
          'velocity': data['data']['Velocity'],
          'accelerationEnvelope': data['data']['AccelerationEnvelope'],
          'axis': data['axis'] == 'Single' ? '' : data['one_axis'],
        });

        List<dynamic> rawData = data['rawData'];
        List<double> rawDataValues = rawData
            .map<double>((e) => e.toDouble())
            .toList();

        return RawDataDetails.fromJson({
          'axis': data['axis'] == 'Single' ? '': data['one_axis'], // 'H' from response
          'Type': data['Type'], // 'Vibx24' from response
          'timestamp': data['timestamp'], // 1756370693 from response
          'channel': data['channel'], // 1 from response
          'fMax': data['fMax'].toString(), // '25' from response
          'noOfLines': data['noOfLines'].toString(), // '100' from response
          'axisData': axisData,
          'rawData': rawDataValues,
        });
      }
      return null;
    } catch (e) {
      printError(info: e.toString());
      return null;
    }
  }

  downloadUffData({required BuildContext context, required timestamp}) async {
    try {
      var data = {
        "file": "$timestamp.json",
        "bearingLocation_name": '',
        "machine_name": '',
      };

      final response = await ApiService.downloadUffData(
        ipAddress: 'http://192.168.5.1:5000',
        data: data,
      );
      if (response != null) {
        return response.data;
      }
      return null;
    } catch (e) {
      printError(info: e.toString());
      return null;
    }
  }
}
