import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:data_analyzer/models/fft_peaks.dart';
import 'package:data_analyzer/screens/result/widgets/maximized_graph_screen.dart';
import 'package:data_analyzer/services/getData.dart';
import 'package:data_analyzer/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../models/fft_values_model.dart';
import '../../models/raw_data_details.dart';
import '../../models/realtime_values_model.dart';
import '../../models/time_series_and_fft_model.dart';
import '../../models/timeseries_values_model.dart';
import '../../theme/app_color.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widget.dart';
import '../../widgets/loading.dart';

class TimeSeriesGraphTriAxial extends StatefulWidget {
  const TimeSeriesGraphTriAxial({
    super.key,
    required this.enabled,
    required this.timeSeriesAndFFTModel,
    required this.requiredRealtimeValues,
    required this.hVAData,
    required this.timestamps,
    required this.fMax,
    required this.noOfLines,
    required this.progressDuration,
    required this.sensitivity,
    required this.readingName,
    required this.floorNoiseAttenuationFactor,
    required this.floorNoiseThresholdPercentage,
    required this.cf,
  });

  final bool enabled;
  final TimeSeriesAndFFTModel timeSeriesAndFFTModel;
  final Map requiredRealtimeValues;
  final List hVAData;
  final List<int> timestamps;
  final String fMax;
  final String noOfLines;
  final double progressDuration;
  final int sensitivity;
  final String readingName;
  final String cf;
  final String floorNoiseThresholdPercentage;
  final String floorNoiseAttenuationFactor;

  @override
  State<TimeSeriesGraphTriAxial> createState() =>
      _TimeSeriesGraphTriAxialState();
}

class _TimeSeriesGraphTriAxialState extends State<TimeSeriesGraphTriAxial> {
  late ZoomPanBehavior _fftZoomBehavior;
  late TooltipBehavior _fftTooltipBehavior;

  late ZoomPanBehavior _timeSeriesZoomBehavior;
  late TooltipBehavior _timeSeriesTooltipBehavior;

  late TimeSeriesAndFFTModel _timeSeriesAndFFTModel;

  late Map _requiredRealTimeValues;

  // Selected type
  String type = 'Velocity';

  List<String> types = ['Velocity', 'Acceleration', 'Accelerationenvelope'];

  String axis = 'H';

  List<String> axes = ['H', 'V', 'A'];

  double _fftMin = 0;

  double _fftMax = 0;

  List _hVAData = [];

  List<int> _timestamps = [];

  late bool _isDataSaved;

  bool _showTimeSeries = false;

  // Show how much percentage is loaded.
  double _progress = 0.0;
  int _elapsedTime = 0;
  Timer? _timer;

  String _fMax = '';
  String _noOfLines = '';

  double _progressDuration = 0.0;

  String cf = '';
  String floorNoiseThresholdPercentage = '';
  String floorNoiseAttenuationFactor = '';

  @override
  void initState() {
    super.initState();
    _startLoading();

    _fftZoomBehavior = ZoomPanBehavior(
      // Enables pinch zooming
      enablePinching: true,
      enablePanning: true,
      zoomMode: ZoomMode.x,
    );
    _fftTooltipBehavior = TooltipBehavior(
      enable: true,
      decimalPlaces: 10,
      duration: 10000,
    );

    _timeSeriesZoomBehavior = ZoomPanBehavior(
      // Enables pinch zooming
      enablePinching: true,
      enablePanning: true,
      zoomMode: ZoomMode.x,
    );
    _timeSeriesTooltipBehavior = TooltipBehavior(
      enable: true,
      decimalPlaces: 10,
      duration: 10000,
    );

    _isDataSaved = false;

    setState(() {
      _progressDuration = widget.progressDuration;
      _timeSeriesAndFFTModel = widget.timeSeriesAndFFTModel;
      _fftMin = widget.timeSeriesAndFFTModel.fftMin;
      _fftMax = widget.timeSeriesAndFFTModel.fftMax;

      _requiredRealTimeValues = widget.requiredRealtimeValues;
      _fMax = widget.fMax;
      _noOfLines = widget.noOfLines;
      _hVAData = widget.hVAData;
      _timestamps = widget.timestamps;

      cf = widget.cf;
      floorNoiseThresholdPercentage = widget.floorNoiseThresholdPercentage;
      floorNoiseAttenuationFactor = widget.floorNoiseAttenuationFactor;
    });
  }

  void _startLoading() {
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _elapsedTime += 1;
        double newProgress = _elapsedTime / (_progressDuration * 10);

        if (newProgress >= 0.99 && widget.enabled) {
          _progress = 0.99; // Stop at 99%
          _timer?.cancel();
        } else {
          _progress = newProgress;
        }
      });
    });

    // Simulate data fetch (replace with actual logic)
    Future.delayed(const Duration(seconds: 3), () {
      onEnabledChanged();
    });
  }

  void onEnabledChanged() {
    if (!widget.enabled) {
      setState(() {
        _progress = 1.0; // Move to 100% when enabled is false
      });
    }
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _localFile({required int timeStamp}) async {
    final path = await _localPath;
    return File('$path/$timeStamp.json');
  }

  Future<File> _velocityDataLocalFile({required int timeStamp}) async {
    final path = await _localPath;
    return File('$path/${timeStamp}_velocity');
  }

  Future<File> _getLocalFile(String fileName) async {
    final path = await _localPath;
    return File('$path/$fileName.json');
  }

  // Read data from file
  Future<String> readFromFile(String fileName) async {
    try {
      final file = await _getLocalFile(fileName);
      return await file.readAsString();
    } catch (e) {
      return 'Error reading file: $e';
    }
  }

  Future<bool> writeData({
    required hData,
    required vData,
    required aData,
    required hVelocityGraphsData,
    required vVelocityGraphsData,
    required aVelocityGraphsData,
  }) async {
    bool hFinalResult = false;
    bool vFinalResult = false;
    bool aFinalResult = false;

    if (hData == null ||
        vData == null ||
        aData == null ||
        hVelocityGraphsData == null ||
        vVelocityGraphsData == null ||
        aVelocityGraphsData == null) {
      return false;
    } else {
      final hFile = await _localFile(timeStamp: _timestamps[0]);
      final vFile = await _localFile(timeStamp: _timestamps[1]);
      final aFile = await _localFile(timeStamp: _timestamps[2]);

      String hJsonData = json.encode(hData);
      String vJsonData = json.encode(vData);
      String aJsonData = json.encode(aData);

      final hVelocityFile = await _velocityDataLocalFile(
        timeStamp: _timestamps[0],
      );

      String hVelocityJsonData = json.encode(hVelocityGraphsData);

      final vVelocityFile = await _velocityDataLocalFile(
        timeStamp: _timestamps[1],
      );

      String vVelocityJsonData = json.encode(vVelocityGraphsData);

      final aVelocityFile = await _velocityDataLocalFile(
        timeStamp: _timestamps[2],
      );

      String aVelocityJsonData = json.encode(aVelocityGraphsData);

      await hFile.writeAsString(hJsonData);

      await readFromFile('${_timestamps[0]}').then((value) async {
        final readFile = json.decode(value);
        if (readFile['timestamp'] == _timestamps[0]) {
          await hVelocityFile.writeAsString(hVelocityJsonData);

          setState(() {
            hFinalResult = true;
          });
        } else {
          await hFile.delete();
          setState(() {
            hFinalResult = false;
          });
        }
      });

      await vFile.writeAsString(vJsonData);

      await readFromFile('${_timestamps[1]}').then((value) async {
        final readFile = json.decode(value);
        if (readFile['timestamp'] == _timestamps[1]) {
          await vVelocityFile.writeAsString(vVelocityJsonData);

          setState(() {
            vFinalResult = true;
          });
        } else {
          await vFile.delete();
          setState(() {
            vFinalResult = false;
          });
        }
      });

      await aFile.writeAsString(aJsonData);

      await readFromFile('${_timestamps[2]}').then((value) async {
        final readFile = json.decode(value);
        if (readFile['timestamp'] == _timestamps[2]) {
          await aVelocityFile.writeAsString(aVelocityJsonData);

          setState(() {
            aFinalResult = true;
          });
        } else {
          await aFile.delete();
          setState(() {
            aFinalResult = false;
          });
        }
      });

      if (hFinalResult && vFinalResult && aFinalResult) {
        return true;
      } else {
        return false;
      }
    }
  }

  Future<void> _saveUffDataTriAxial() async {
    onLoading(context, 'Saving Data...');
    // Download UFF data for each axis
    final hRawData = await GetDataService().downloadUffData(
      context: context,
      timestamp: _timestamps[0],
    );
    final vRawData = await GetDataService().downloadUffData(
      context: context,
      timestamp: _timestamps[1],
    );
    final aRawData = await GetDataService().downloadUffData(
      context: context,
      timestamp: _timestamps[2],
    );
    final directory = await getApplicationDocumentsDirectory();
    // Save each axis as its own .uff file
    await File(
      '${directory.path}/${_timestamps[0]}.uff',
    ).writeAsString(hRawData.toString());
    await File(
      '${directory.path}/${_timestamps[1]}.uff',
    ).writeAsString(vRawData.toString());
    await File(
      '${directory.path}/${_timestamps[2]}.uff',
    ).writeAsString(aRawData.toString());
    Navigator.of(context).pop();
    setState(() {
      _isDataSaved = true;
    });
    Snackbars.showTextSnackBar(
      text: 'UFF data saved successfully',
      context: context,
      type: "success",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 100,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20, top: 20),
          child: OutlinedButton(
            onPressed: () {
              if (!_isDataSaved) {
                context.showModal((context) {
                  return AppModal(
                    showFooterDivider: false,
                    title: const Text('Data not saved'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Do you want to save the Data before proceeding?',
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await saveRecordedData();
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                },
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateColor.resolveWith(
                                    (states) => AppColor.buttonColor,
                                  ),
                                  foregroundColor: WidgetStateColor.resolveWith(
                                    (states) => Colors.white,
                                  ),
                                  padding: WidgetStateProperty.all<EdgeInsets>(
                                    const EdgeInsets.all(20),
                                  ),
                                  shape:
                                      WidgetStateProperty.all<
                                        RoundedRectangleBorder
                                      >(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                      ),
                                  side: WidgetStateProperty.all<BorderSide>(
                                    const BorderSide(
                                      color: AppColor.buttonColor,
                                    ),
                                  ),
                                ),
                                child: const Text('Save Data'),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                },
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateColor.resolveWith(
                                    (states) => AppColor.buttonTextColor,
                                  ),
                                  foregroundColor: WidgetStateColor.resolveWith(
                                    (states) => Colors.black,
                                  ),
                                  padding: WidgetStateProperty.all<EdgeInsets>(
                                    const EdgeInsets.all(20),
                                  ),
                                  shape:
                                      WidgetStateProperty.all<
                                        RoundedRectangleBorder
                                      >(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                      ),
                                  side: WidgetStateProperty.all<BorderSide>(
                                    const BorderSide(
                                      color: AppColor.buttonColor,
                                    ),
                                  ),
                                ),
                                child: const Text('Back'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                });
              } else {
                Navigator.of(context).pop();
              }
            },
            style: ButtonStyle(
              backgroundColor: WidgetStateColor.resolveWith(
                (states) => AppColor.buttonColor,
              ),
              foregroundColor: WidgetStateColor.resolveWith(
                (states) => Colors.white,
              ),
              padding: WidgetStateProperty.all<EdgeInsets>(
                const EdgeInsets.symmetric(horizontal: 15),
              ),
              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              ),
              side: WidgetStateProperty.all<BorderSide>(
                const BorderSide(color: AppColor.buttonColor),
              ),
            ),
            child: const Text('Back'),
          ),
        ),
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20, top: 20),
            child: OutlinedButton(
              onPressed: () {},
              style: ButtonStyle(
                backgroundColor: WidgetStateColor.resolveWith(
                  (states) => AppColor.buttonColor,
                ),
                foregroundColor: WidgetStateColor.resolveWith(
                  (states) => Colors.white,
                ),
                padding: WidgetStateProperty.all<EdgeInsets>(
                  const EdgeInsets.symmetric(horizontal: 15),
                ),
                shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                side: WidgetStateProperty.all<BorderSide>(
                  const BorderSide(color: AppColor.buttonColor),
                ),
              ),
              child: const Text('Logout'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Skeletonizer(
          enabled: widget.enabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Real Time Values
              Container(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                  top: 20,
                  bottom: 20,
                ),
                color: Colors.white,
                width: double.infinity,
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Real Time Values',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DataTable(
                      columns: const [
                        DataColumn(label: Text('Axis')),
                        DataColumn(
                          label: Column(
                            children: [Text('Vel'), Text('(mm/s)')],
                          ),
                        ),
                        DataColumn(
                          label: Column(children: [Text('Acc'), Text('(g)')]),
                        ),
                        DataColumn(
                          label: Column(children: [Text('Env'), Text('(gE)')]),
                        ),
                      ],
                      rows: [
                        DataRow(
                          cells: [
                            DataCell(Text(_hVAData[0][0])),
                            DataCell(Text(_hVAData[0][1].toString())),
                            DataCell(Text(_hVAData[0][2].toString())),
                            DataCell(Text(_hVAData[0][3].toString())),
                          ],
                        ),
                        DataRow(
                          cells: [
                            DataCell(Text(_hVAData[1][0])),
                            DataCell(Text(_hVAData[1][1].toString())),
                            DataCell(Text(_hVAData[1][2].toString())),
                            DataCell(Text(_hVAData[1][3].toString())),
                          ],
                        ),
                        DataRow(
                          cells: [
                            DataCell(Text(_hVAData[2][0])),
                            DataCell(Text(_hVAData[2][1].toString())),
                            DataCell(Text(_hVAData[2][2].toString())),
                            DataCell(Text(_hVAData[2][3].toString())),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (widget.enabled)
                Column(
                  children: [
                    const SizedBox(height: 10),
                    Skeleton.keep(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 100,
                            height: 100,
                            child: CircularProgressIndicator(
                              value: _progress,
                              strokeWidth: 8,
                              backgroundColor: Colors.grey[300],
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            "${(_progress * 100).toInt()}%",
                            // Show percentage inside the loader
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              // Type Dropdown and Axis Dropdown
              Container(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                  top: 20,
                  bottom: 20,
                ),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.all(8),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: AppColor.primaryColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton(
                            isExpanded: true,
                            hint: Text(
                              type,
                              maxLines: 2,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            items: types
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (String? value) async {
                              setState(() {
                                type = value!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.all(8),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: AppColor.primaryColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton(
                            isExpanded: true,
                            hint: Text(
                              axis,
                              maxLines: 2,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            items: axes
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (String? value) async {
                              setState(() {
                                axis = value!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final double resolution =
                              double.parse(_fMax) / double.parse(_noOfLines);
                          double sr = 0;
                          double progressTime = 0;

                          if (double.parse(_fMax) <= 400) {
                            sr = (resolution * 32000) / 1.6;
                            progressTime = 32000 / sr;
                          } else {
                            sr = (resolution * 64000) / 1.6;
                            progressTime = 64000 / sr;
                          }

                          setState(() {
                            _progressDuration = progressTime;
                          });

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TimeSeriesGraphTriAxial(
                                timeSeriesAndFFTModel: TimeSeriesAndFFTModel(
                                  fftMax: 0.0,
                                  fftMin: 0.0,
                                  fftValues: [FFTValuesModel(x: 0.0, y: 0.0)],
                                  twfMax: 0.0,
                                  twfMin: 0.0,
                                  timeSeriesValues: [
                                    TimeSeriesValuesModel(x: 1.0, y: 1.0),
                                  ],
                                  peaks: [FFTPeaksModel(x: 0.0, y: 0.0)],
                                ),
                                enabled: true,
                                hVAData: const [
                                  ['a', 0, 0, 0],
                                  ['a', 0, 0, 0],
                                  ['a', 0, 0, 0],
                                ],
                                timestamps: const [0, 0, 0],
                                requiredRealtimeValues:
                                    widget.requiredRealtimeValues,
                                fMax: _fMax,
                                noOfLines: _noOfLines,
                                progressDuration: _progressDuration,
                                sensitivity: widget.sensitivity,
                                readingName: widget.readingName,
                                cf: cf,
                                floorNoiseAttenuationFactor:
                                    floorNoiseAttenuationFactor,
                                floorNoiseThresholdPercentage:
                                    floorNoiseThresholdPercentage,
                              ),
                            ),
                          );
                          var timeSeriesAndFFTModel = await GetDataService()
                              .getFFTSeriesData(
                                context: context,
                                timeStamp: axis == 'H'
                                    ? _timestamps[0]
                                    : axis == 'V'
                                    ? _timestamps[1]
                                    : _timestamps[2],
                                type: type,
                                floorNoiseAttenuationFactor:
                                    floorNoiseAttenuationFactor,
                                floorNoiseThresholdPercentage:
                                    floorNoiseThresholdPercentage,
                                cf: cf,
                              );

                          List<FFTValuesModel> fftValues = [];
                          List<TimeSeriesValuesModel> timeSeriesValues = [];
                          List<FFTPeaksModel> fftPeaks = [];

                          for (
                            int i = 0;
                            i < timeSeriesAndFFTModel.fftValues.length;
                            i++
                          ) {
                            fftValues.add(
                              FFTValuesModel.fromJson({
                                'x': timeSeriesAndFFTModel.fftValues[i][0],
                                'y': timeSeriesAndFFTModel.fftValues[i][1],
                              }),
                            );
                          }

                          for (
                            int i = 0;
                            i < timeSeriesAndFFTModel.timeSeriesValues.length;
                            i++
                          ) {
                            timeSeriesValues.add(
                              TimeSeriesValuesModel.fromJson({
                                'x': timeSeriesAndFFTModel
                                    .timeSeriesValues[i][0],
                                'y': timeSeriesAndFFTModel
                                    .timeSeriesValues[i][1],
                              }),
                            );
                          }

                          for (
                            int i = 0;
                            i < timeSeriesAndFFTModel.peaks.length;
                            i++
                          ) {
                            fftPeaks.add(
                              FFTPeaksModel.fromJson({
                                'x': timeSeriesAndFFTModel.peaks[i][0],
                                'y': timeSeriesAndFFTModel.peaks[i][1],
                              }),
                            );
                          }

                          _timeSeriesAndFFTModel = TimeSeriesAndFFTModel(
                            fftMax: timeSeriesAndFFTModel.fftMax,
                            fftMin: timeSeriesAndFFTModel.fftMin,
                            fftValues: fftValues,
                            twfMax: timeSeriesAndFFTModel.twfMax,
                            twfMin: timeSeriesAndFFTModel.twfMin,
                            timeSeriesValues: timeSeriesValues,
                            peaks: fftPeaks,
                          );

                          setState(() {
                            _timeSeriesAndFFTModel = _timeSeriesAndFFTModel;
                          });
                          Navigator.of(context).pop();
                        },
                        style: ButtonStyle(
                          backgroundColor: WidgetStateColor.resolveWith(
                            (states) => AppColor.buttonColor,
                          ),
                          foregroundColor: WidgetStateColor.resolveWith(
                            (states) => Colors.white,
                          ),
                          padding: WidgetStateProperty.all<EdgeInsets>(
                            const EdgeInsets.all(20),
                          ),
                          shape:
                              WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                          side: WidgetStateProperty.all<BorderSide>(
                            const BorderSide(color: AppColor.buttonColor),
                          ),
                        ),
                        child: const Text(
                          'Submit',
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // fft
              Container(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: widget.enabled
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 10,
                        left: 10,
                        right: 20,
                        bottom: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'FFT Plot',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) {
                                        return MaximizedGraphScreen(
                                          fftValues:
                                              (_timeSeriesAndFFTModel.fftValues)
                                                  as List<FFTValuesModel>,
                                          fftMin: _fftMin,
                                          fftMax: _fftMax,
                                          fftPeaks:
                                              _timeSeriesAndFFTModel.peaks
                                                  as List<FFTPeaksModel>,
                                          cf: cf,
                                          floorNoiseThresholdPercentage:
                                              floorNoiseThresholdPercentage,
                                          floorNoiseAttenuationFactor:
                                              floorNoiseAttenuationFactor,
                                          type: type,
                                          timestamp: axis == 'H'
                                              ? _timestamps[0]
                                              : axis == 'V'
                                              ? _timestamps[1]
                                              : _timestamps[2],
                                          fMax: _fMax,
                                          noOfLines: _noOfLines,
                                          isFromViewFFTModal: false,
                                        );
                                      },
                                    ),
                                  );
                                  setState(() {
                                    cf = result['cf'];
                                    floorNoiseThresholdPercentage =
                                        result['floorNoiseThresholdPercentage'];
                                    floorNoiseAttenuationFactor =
                                        result['floorNoiseAttenuationFactor'];
                                    _fftMax = result['fftMax'];
                                    _fftMin = result['fftMin'];
                                    _timeSeriesAndFFTModel =
                                        TimeSeriesAndFFTModel(
                                          fftMax: _fftMax,
                                          fftMin: _fftMin,
                                          fftValues: result['fftValues'],
                                          twfMax: _timeSeriesAndFFTModel.twfMax,
                                          twfMin: _timeSeriesAndFFTModel.twfMin,
                                          timeSeriesValues:
                                              _timeSeriesAndFFTModel
                                                  .timeSeriesValues,
                                          peaks: _timeSeriesAndFFTModel.peaks,
                                        );
                                  });
                                },
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateColor.resolveWith(
                                    (states) => AppColor.buttonColor,
                                  ),
                                  foregroundColor: WidgetStateColor.resolveWith(
                                    (states) => Colors.white,
                                  ),
                                  padding: WidgetStateProperty.all<EdgeInsets>(
                                    const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 15,
                                    ),
                                  ),
                                  shape: WidgetStateProperty.all<CircleBorder>(
                                    const CircleBorder(),
                                  ),
                                  side: WidgetStateProperty.all<BorderSide>(
                                    const BorderSide(
                                      color: AppColor.buttonColor,
                                    ),
                                  ),
                                ),
                                child: const Icon(Icons.expand),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'FFT Series - $type > $axis > ${formattedDate(timestamp: axis == 'H'
                                ? _timestamps[0]
                                : axis == 'V'
                                ? _timestamps[1]
                                : _timestamps[2])}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    widget.enabled
                        ? const SfCartesianChart()
                        : SfCartesianChart(
                            palette: const [Color(0xFF000033)],
                            zoomPanBehavior: _fftZoomBehavior,
                            tooltipBehavior: _fftTooltipBehavior,
                            onTooltipRender: (TooltipArgs args) {
                              String xValue = args.text != null
                                  ? double.parse(
                                      args.text!.split(' : ')[0],
                                    ).toStringAsFixed(3)
                                  : '';
                              String yValue = args.text != null
                                  ? args.text!.split(' : ')[1]
                                  : '';
                              args.header = 'x : y';
                              args.text = '$xValue : $yValue';
                            },
                            primaryXAxis: NumericAxis(
                              // anchorRangeToVisiblePoints: false,
                              edgeLabelPlacement: EdgeLabelPlacement.shift,
                              minimum: _fftMin,
                              maximum: _fftMax,
                            ),
                            primaryYAxis: const NumericAxis(decimalPlaces: 5),
                            series: widget.enabled
                                ? <FastLineSeries<FFTValuesModel, double>>[]
                                : <FastLineSeries<FFTValuesModel, double>>[
                                    FastLineSeries<FFTValuesModel, double>(
                                      dataSource:
                                          (_timeSeriesAndFFTModel.fftValues)
                                              as List<FFTValuesModel>,
                                      enableTooltip: true,
                                      xValueMapper:
                                          (FFTValuesModel fftValues, _) =>
                                              fftValues.x,
                                      yValueMapper:
                                          (FFTValuesModel fftValues, _) =>
                                              fftValues.y,
                                      width: 0.6,
                                    ),
                                  ],
                          ),
                    widget.enabled
                        ? const Text('')
                        : Transform.translate(
                            offset: const Offset(-5, -16),
                            child: SizedBox(
                              width: 50,
                              child: Text(
                                '${_timeSeriesAndFFTModel.fftValues.last.x}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                    Row(
                      children: [
                        const SizedBox(width: 20),
                        Expanded(
                          child: TextField(
                            onChanged: (val) {
                              if (val == '') {
                                setState(() {
                                  _fftMin = 0.0;
                                });
                              } else {
                                setState(() {
                                  _fftMin = double.parse(val);
                                });
                              }
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Enter Min val.',
                              labelStyle: const TextStyle(
                                color: AppColor.primaryColor,
                              ),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hintStyle: kTextStyle2.copyWith(
                                color: AppColor.colorGray12,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 15,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                  color: AppColor.primaryColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                  color: AppColor.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (val) {
                              if (val.isEmpty) {
                                setState(() {
                                  _fftMax = _timeSeriesAndFFTModel.fftMax;
                                });
                              } else {
                                setState(() {
                                  _fftMax = double.parse(val);
                                });
                              }
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Enter Max val.',
                              labelStyle: const TextStyle(
                                color: AppColor.primaryColor,
                              ),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hintStyle: kTextStyle2.copyWith(
                                color: AppColor.colorGray12,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 15,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                  color: AppColor.primaryColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                  color: AppColor.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // time series
              OutlinedButton(
                onPressed: () async {
                  setState(() {
                    _showTimeSeries = !_showTimeSeries;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateColor.resolveWith(
                    (states) => AppColor.buttonColor,
                  ),
                  foregroundColor: WidgetStateColor.resolveWith(
                    (states) => Colors.white,
                  ),
                  padding: WidgetStateProperty.all<EdgeInsets>(
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  ),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  side: WidgetStateProperty.all<BorderSide>(
                    const BorderSide(color: AppColor.buttonColor),
                  ),
                ),
                child: Text(
                  _showTimeSeries
                      ? 'Close Time Series Plot'
                      : 'View Time Series PLot',
                  style: const TextStyle(fontSize: 15, color: Colors.white),
                ),
              ),
              if (_showTimeSeries)
                Container(
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: widget.enabled
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 10,
                          left: 10,
                          right: 20,
                          bottom: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Time Series Plot',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Time Series - $type > $axis > ${formattedDate(timestamp: axis == 'H'
                                  ? _timestamps[0]
                                  : axis == 'V'
                                  ? _timestamps[1]
                                  : _timestamps[2])}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      widget.enabled
                          ? const SfCartesianChart()
                          : SfCartesianChart(
                              palette: const [Color(0xFF000033)],
                              zoomPanBehavior: _timeSeriesZoomBehavior,
                              tooltipBehavior: _timeSeriesTooltipBehavior,
                              onTooltipRender: (TooltipArgs args) {
                                String xValue = args.text != null
                                    ? double.parse(
                                        args.text!.split(' : ')[0],
                                      ).toStringAsFixed(3)
                                    : '';
                                String yValue = args.text != null
                                    ? args.text!.split(' : ')[1]
                                    : '';
                                args.header = 'x : y';
                                args.text = '$xValue : $yValue';
                              },
                              primaryXAxis: NumericAxis(
                                // anchorRangeToVisiblePoints: false,
                                edgeLabelPlacement: EdgeLabelPlacement.shift,
                                minimum: _timeSeriesAndFFTModel.twfMin,
                                maximum: 1,
                              ),
                              primaryYAxis: const NumericAxis(decimalPlaces: 5),
                              series: widget.enabled
                                  ? <
                                      FastLineSeries<
                                        TimeSeriesValuesModel,
                                        double
                                      >
                                    >[]
                                  : <
                                      FastLineSeries<
                                        TimeSeriesValuesModel,
                                        double
                                      >
                                    >[
                                      FastLineSeries<
                                        TimeSeriesValuesModel,
                                        double
                                      >(
                                        dataSource:
                                            (_timeSeriesAndFFTModel
                                                    .timeSeriesValues)
                                                as List<TimeSeriesValuesModel>,
                                        enableTooltip: true,
                                        xValueMapper:
                                            (
                                              TimeSeriesValuesModel
                                              timeSeriesValues,
                                              _,
                                            ) => timeSeriesValues.x,
                                        yValueMapper:
                                            (
                                              TimeSeriesValuesModel
                                              timeSeriesValues,
                                              _,
                                            ) => timeSeriesValues.y,
                                        width: 0.6,
                                      ),
                                    ],
                            ),
                      widget.enabled
                          ? const Text('')
                          : Transform.translate(
                              offset: const Offset(-5, -16),
                              child: SizedBox(
                                width: 50,
                                child: Text(
                                  '${_timeSeriesAndFFTModel.timeSeriesValues.last.x}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              // Save Data
              Container(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                  top: 20,
                  bottom: 20,
                ),
                width: double.infinity,
                color: Colors.white,
                child: OutlinedButton(
                  onPressed: () async {
                    await _showSaveFormatDialog();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateColor.resolveWith(
                      (states) => AppColor.buttonColor,
                    ),
                    foregroundColor: WidgetStateColor.resolveWith(
                      (states) => Colors.white,
                    ),
                    padding: WidgetStateProperty.all<EdgeInsets>(
                      const EdgeInsets.all(20),
                    ),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    side: WidgetStateProperty.all<BorderSide>(
                      const BorderSide(color: AppColor.buttonColor),
                    ),
                  ),
                  child: const Text(
                    'Save Recorded Data',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Re-record button and Data Saved or not text
              Container(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                  top: 20,
                  bottom: 20,
                ),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await _record();
                        },
                        style: ButtonStyle(
                          backgroundColor: WidgetStateColor.resolveWith(
                            (states) => AppColor.buttonColor,
                          ),
                          foregroundColor: WidgetStateColor.resolveWith(
                            (states) => Colors.white,
                          ),
                          padding: WidgetStateProperty.all<EdgeInsets>(
                            const EdgeInsets.all(20),
                          ),
                          shape:
                              WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                          side: WidgetStateProperty.all<BorderSide>(
                            const BorderSide(color: AppColor.buttonColor),
                          ),
                        ),
                        child: const Text(
                          'Re-Record',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: ButtonStyle(
                          backgroundColor: WidgetStateColor.resolveWith(
                            (states) => _isDataSaved
                                ? AppColor.statusGreen
                                : AppColor.colorGray15,
                          ),
                          foregroundColor: WidgetStateColor.resolveWith(
                            (states) => _isDataSaved
                                ? AppColor.colorGray13
                                : Colors.white,
                          ),
                          padding: WidgetStateProperty.all<EdgeInsets>(
                            const EdgeInsets.all(20),
                          ),
                          shape:
                              WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                          side: WidgetStateProperty.all<BorderSide>(
                            BorderSide(
                              color: _isDataSaved
                                  ? AppColor.statusGreen
                                  : AppColor.colorGray15,
                            ),
                          ),
                        ),
                        child: Text(
                          _isDataSaved ? 'Data is Saved' : 'Data is not Saved',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String formattedDate({required int timestamp}) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);

    DateTime localDateTime = dateTime.toLocal();

    // Format the DateTime to 12-hour format
    String formattedDateTime = DateFormat(
      'yyyy-MM-dd hh:mm:ss a',
    ).format(localDateTime);

    return formattedDateTime;
  }

  Future<void> saveRecordedData() async {
    onLoading(context, 'Saving Data...');

    final hRawDataDetails = await GetDataService().downloadRawData(
      context: context,
      timestamp: _timestamps[0],
    );

    final vRawDataDetails = await GetDataService().downloadRawData(
      context: context,
      timestamp: _timestamps[1],
    );

    final aRawDataDetails = await GetDataService().downloadRawData(
      context: context,
      timestamp: _timestamps[2],
    );

    final Map<String, dynamic> hData = {
      "axis": (hRawDataDetails as RawDataDetails).axis,
      "one_axis": hRawDataDetails.axisData.axis,
      "Type": hRawDataDetails.type,
      "timestamp": hRawDataDetails.timestamp,
      "epochTime": hRawDataDetails.timestamp,
      "channel": hRawDataDetails.channel,
      "fMax": hRawDataDetails.fMax,
      "noOfLines": hRawDataDetails.noOfLines,
      "sensitivity": widget.sensitivity,
      "readingName": widget.readingName,
      "cutoffFrequency": cf,
      "floorNoiseThresholdPercentage": floorNoiseThresholdPercentage,
      "floorNoiseAttenuationFactor": floorNoiseAttenuationFactor,
      "data": {
        "Velocity": hRawDataDetails.axisData.velocity,
        "Acceleration": hRawDataDetails.axisData.acceleration,
        "AccelerationEnvelope": hRawDataDetails.axisData.accelerationEnvelope,
      },
      "rawData": hRawDataDetails.rawData,
    };

    final Map<String, dynamic> vData = {
      "axis": (vRawDataDetails as RawDataDetails).axis,
      "one_axis": vRawDataDetails.axisData.axis,
      "Type": vRawDataDetails.type,
      "timestamp": vRawDataDetails.timestamp,
      "epochTime": vRawDataDetails.timestamp,
      "channel": vRawDataDetails.channel,
      "fMax": vRawDataDetails.fMax,
      "noOfLines": vRawDataDetails.noOfLines,
      "sensitivity": widget.sensitivity,
      "readingName": widget.readingName,
      "cutoffFrequency": cf,
      "floorNoiseThresholdPercentage": floorNoiseThresholdPercentage,
      "floorNoiseAttenuationFactor": floorNoiseAttenuationFactor,
      "data": {
        "Velocity": vRawDataDetails.axisData.velocity,
        "Acceleration": vRawDataDetails.axisData.acceleration,
        "AccelerationEnvelope": vRawDataDetails.axisData.accelerationEnvelope,
      },
      "rawData": vRawDataDetails.rawData,
    };

    final Map<String, dynamic> aData = {
      "axis": (aRawDataDetails as RawDataDetails).axis,
      "one_axis": aRawDataDetails.axisData.axis,
      "Type": aRawDataDetails.type,
      "timestamp": aRawDataDetails.timestamp,
      "epochTime": aRawDataDetails.timestamp,
      "channel": aRawDataDetails.channel,
      "fMax": aRawDataDetails.fMax,
      "noOfLines": aRawDataDetails.noOfLines,
      "sensitivity": widget.sensitivity,
      "readingName": widget.readingName,
      "cutoffFrequency": cf,
      "floorNoiseThresholdPercentage": floorNoiseThresholdPercentage,
      "floorNoiseAttenuationFactor": floorNoiseAttenuationFactor,
      "data": {
        "Velocity": aRawDataDetails.axisData.velocity,
        "Acceleration": aRawDataDetails.axisData.acceleration,
        "AccelerationEnvelope": aRawDataDetails.axisData.accelerationEnvelope,
      },
      "rawData": aRawDataDetails.rawData,
    };

    var hVelocityFFT = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: _timestamps[0],
      type: 'Velocity',
      cf: cf,
      floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
      floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
    );
    for (int i = 0; i < 3; i++) {
      if (hVelocityFFT == null || hVelocityFFT == '') {
        hVelocityFFT = await GetDataService().getFFTSeriesData(
          context: context,
          timeStamp: _timestamps[0],
          type: 'Velocity',
          cf: cf,
          floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
          floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
        );
      }
    }

    final Map<String, dynamic> hVelocityGraphsData = {
      "FFT": (hVelocityFFT as TimeSeriesAndFFTModel).fftValues,
      "Timeseries": hVelocityFFT.timeSeriesValues,
      "fft_min": hVelocityFFT.fftMin,
      "fft_max": hVelocityFFT.fftMax,
      "twf_min": hVelocityFFT.twfMin,
      "twf_max": hVelocityFFT.twfMax,
      "peaks": hVelocityFFT.peaks,
    };

    var vVelocityFFT = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: _timestamps[1],
      type: 'Velocity',
      cf: cf,
      floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
      floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
    );
    for (int i = 0; i < 3; i++) {
      if (vVelocityFFT == null || vVelocityFFT == '') {
        vVelocityFFT = await GetDataService().getFFTSeriesData(
          context: context,
          timeStamp: _timestamps[1],
          type: 'Velocity',
          cf: cf,
          floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
          floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
        );
      }
    }

    final Map<String, dynamic> vVelocityGraphsData = {
      "FFT": (vVelocityFFT as TimeSeriesAndFFTModel).fftValues,
      "Timeseries": vVelocityFFT.timeSeriesValues,
      "fft_min": vVelocityFFT.fftMin,
      "fft_max": vVelocityFFT.fftMax,
      "twf_min": vVelocityFFT.twfMin,
      "twf_max": vVelocityFFT.twfMax,
      "peaks": vVelocityFFT.peaks,
    };

    var aVelocityFFT = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: _timestamps[2],
      type: 'Velocity',
      cf: cf,
      floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
      floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
    );
    for (int i = 0; i < 3; i++) {
      if (aVelocityFFT == null || aVelocityFFT == '') {
        aVelocityFFT = await GetDataService().getFFTSeriesData(
          context: context,
          timeStamp: _timestamps[2],
          type: 'Velocity',
          cf: cf,
          floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
          floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
        );
      }
    }

    final Map<String, dynamic> aVelocityGraphsData = {
      "FFT": (aVelocityFFT as TimeSeriesAndFFTModel).fftValues,
      "Timeseries": aVelocityFFT.timeSeriesValues,
      "fft_min": aVelocityFFT.fftMin,
      "fft_max": aVelocityFFT.fftMax,
      "twf_min": aVelocityFFT.twfMin,
      "twf_max": aVelocityFFT.twfMax,
      "peaks": aVelocityFFT.peaks,
    };

    writeData(
      hData: hData,
      vData: vData,
      aData: aData,
      hVelocityGraphsData: hVelocityGraphsData,
      vVelocityGraphsData: vVelocityGraphsData,
      aVelocityGraphsData: aVelocityGraphsData,
    ).then((file) {
      if (file) {
        setState(() {
          _isDataSaved = true;
        });
        Snackbars.showTextSnackBar(
          text: 'Data saved successfully',
          context: context,
          type: "success",
        );
      } else {
        Snackbars.showTextSnackBar(
          text: 'Data not saved',
          context: context,
          type: "error",
        );
      }
    });
    Navigator.of(context).pop();
  }

  Future<void> _record() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TimeSeriesGraphTriAxial(
          timeSeriesAndFFTModel: TimeSeriesAndFFTModel(
            fftMax: 0.0,
            fftMin: 0.0,
            fftValues: [FFTValuesModel(x: 0.0, y: 0.0)],
            twfMax: 0.0,
            twfMin: 0.0,
            timeSeriesValues: [TimeSeriesValuesModel(x: 1.0, y: 1.0)],
            peaks: [FFTPeaksModel(x: 0.0, y: 0.0)]
          ),
          enabled: true,
          hVAData: const [
            ['a', 0, 0, 0],
            ['a', 0, 0, 0],
            ['a', 0, 0, 0],
          ],
          timestamps: const [0, 0, 0],
          requiredRealtimeValues: const {
            'machineName': 'Machine Name',
            'bearingLocationName': '',
            'bearingLocationId': '',
          },
          fMax: _fMax,
          noOfLines: _noOfLines,
          progressDuration: _progressDuration,
          sensitivity: widget.sensitivity,
          readingName: widget.readingName,
          cf: cf,
          floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
          floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
        ),
      ),
    );

    List hVAData = [];
    List<int> timestampArray = [];

    for (int i = 0; i < 3; i++) {
      var realTimeValues = await GetDataService().recordData(
        context: context,
        axis: widget.requiredRealtimeValues['axis'],
        oneAxis: i == 0
            ? 'H'
            : i == 1
            ? 'V'
            : 'A',
        channel: i + 1,
        fMax: _fMax,
        noOfLines: _noOfLines,
        sensitivity: widget.sensitivity,
        readingName: widget.readingName,
      );

      if (realTimeValues == null) {
        Navigator.of(context).pop();
        context.showModal((context) {
          return AppModal(
            showFooterDivider: false,
            title: const Text('Connection not found'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Please connect to Device first to record data'),
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppColor.colorGradientBox22,
                    disabledForegroundColor: Colors.white,
                    disabledBackgroundColor: AppColor.colorGradientBox22
                        .withOpacity(0.4),
                    side: const BorderSide(color: AppColor.colorGradientBox22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        });
        return;
      }
      if (realTimeValues == '') {
        Navigator.of(context).pop();
        context.showModal((context) {
          return AppModal(
            showFooterDivider: false,
            title: const Text('Error'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Something went wrong, please try again.'),
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppColor.colorGradientBox22,
                    disabledForegroundColor: Colors.white,
                    disabledBackgroundColor: AppColor.colorGradientBox22
                        .withOpacity(0.4),
                    side: const BorderSide(color: AppColor.colorGradientBox22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        });
        return;
      }
      if (realTimeValues == 'Header Mismatch in Firmware Output') {
        int secondsLeft = 5;

        Navigator.of(context).pop();
        context.showModal((context) {
          return StatefulBuilder(
            builder: (context, setState1) {
              Future.delayed(const Duration(seconds: 1), () async {
                if (secondsLeft > 0) {
                  setState1(() {
                    secondsLeft--;
                  });
                } else {
                  Navigator.of(context).pop();
                  _record();
                }
              });
              return AppModal(
                showFooterDivider: false,
                title: const Text(
                  'Header Mismatch in Firmware Output',
                  style: TextStyle(fontSize: 14),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    Text(
                      'Recording again in $secondsLeft secs.',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              );
            },
          );
        });
      }

      hVAData.add([
        (realTimeValues as RealtimeValuesModel).axisData.axis,
        realTimeValues.axisData.velocity,
        realTimeValues.axisData.acceleration,
        realTimeValues.axisData.accelerationEnvelope,
      ]);

      timestampArray.add(realTimeValues.timeStamp);
    }

    setState(() {
      _hVAData = hVAData;
      _timestamps = timestampArray;
    });

    var fft = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: _timestamps.first,
      type: 'Velocity',
      cf: cf,
      floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
      floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
    );

    List<FFTValuesModel> fftValues = [];
    List<TimeSeriesValuesModel> timeSeriesValues = [];

    fftValues = (fft as TimeSeriesAndFFTModel).fftValues.map((e) {
      return FFTValuesModel.fromJson({'x': e[0], 'y': e[1]});
    }).toList();

    timeSeriesValues = fft.timeSeriesValues.map((e) {
      return TimeSeriesValuesModel.fromJson({'x': e[0], 'y': e[1]});
    }).toList();

    var _fftData = TimeSeriesAndFFTModel(
      fftMax: fft.fftMax,
      fftMin: fft.fftMin,
      fftValues: fftValues,
      twfMax: fft.twfMax,
      twfMin: fft.twfMin,
      timeSeriesValues: timeSeriesValues,
      peaks: fft.peaks,
    );
    setState(() {
      _timeSeriesAndFFTModel = _fftData;
      type = 'Velocity';

      _isDataSaved = false;
    });
    Navigator.of(context).pop();
  }

  Future<void> _showSaveFormatDialog() async {
    String? _selectedFormat = 'json';
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Save Format'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: const Text('JSON'),
                    value: 'json',
                    groupValue: _selectedFormat,
                    onChanged: (value) {
                      setState(() {
                        _selectedFormat = value;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('UFF'),
                    value: 'uff',
                    groupValue: _selectedFormat,
                    onChanged: (value) {
                      setState(() {
                        _selectedFormat = value;
                      });
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(_selectedFormat);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).then((selectedFormat) async {
      if (selectedFormat != null && selectedFormat == 'json') {
        await saveRecordedData();
      } else if (selectedFormat != null && selectedFormat == 'uff') {
        await _saveUffDataTriAxial();
        await saveRecordedData();
      }
    });
  }
}
