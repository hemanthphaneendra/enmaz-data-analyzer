import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:data_analyzer/screens/result/widgets/maximized_graph_screen.dart';
import 'package:data_analyzer/services/getData.dart';
import 'package:data_analyzer/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../models/axis_data_model.dart';
import '../../models/fft_peaks.dart';
import '../../models/fft_values_model.dart';
import '../../models/raw_data_details.dart';
import '../../models/realtime_values_model.dart';
import '../../models/time_series_and_fft_model.dart';
import '../../models/timeseries_values_model.dart';
import '../../theme/app_color.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widget.dart';
import '../../widgets/loading.dart';

class TimeSeriesGraph extends StatefulWidget {
  const TimeSeriesGraph({
    super.key,
    required this.enabled,
    required this.timeSeriesAndFFTModel,
    required this.realtimeValuesModel,
    required this.requiredRealtimeValues,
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
  final RealtimeValuesModel realtimeValuesModel;
  final Map requiredRealtimeValues;
  final String fMax;
  final String noOfLines;
  final double progressDuration;
  final int sensitivity;
  final String readingName;
  final String cf;
  final String floorNoiseThresholdPercentage;
  final String floorNoiseAttenuationFactor;

  @override
  State<TimeSeriesGraph> createState() => _TimeSeriesGraphState();
}

class _TimeSeriesGraphState extends State<TimeSeriesGraph> {
  late ZoomPanBehavior _fftZoomBehavior;
  late TooltipBehavior _fftTooltipBehavior;

  late ZoomPanBehavior _timeSeriesZoomBehavior;
  late TooltipBehavior _timeSeriesTooltipBehavior;

  late TimeSeriesAndFFTModel _timeSeriesAndFFTModel;

  late RealtimeValuesModel _realtimeValuesModel;

  late Map _requiredRealTimeValues;

  // Selected type
  String type = 'Velocity';

  List<String> types = ['Velocity', 'Acceleration', 'Accelerationenvelope'];

  double _fftMin = 0;

  double _fftMax = 0;

  late bool _isDataSaved;

  bool _showTimeSeries = false;

  // Show how much percentage is loaded.
  double _progress = 0.0;
  int _elapsedTime = 0;
  Timer? _timer;

  String _fMax = '';
  String _noOfLines = '';

  double _progressDuration = 0.0;

  late GlobalKey<SfCartesianChartState> _cartesianChartKey;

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

      _realtimeValuesModel = widget.realtimeValuesModel;
      _requiredRealTimeValues = widget.requiredRealtimeValues;

      _fMax = widget.fMax;
      _noOfLines = widget.noOfLines;

      cf = widget.cf;
      floorNoiseThresholdPercentage = widget.floorNoiseThresholdPercentage;
      floorNoiseAttenuationFactor = widget.floorNoiseAttenuationFactor;
    });

    _cartesianChartKey = GlobalKey();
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

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/${_realtimeValuesModel.timeStamp}.json');
  }

  Future<File> get _velocityDataLocalFile async {
    final path = await _localPath;
    return File('$path/${_realtimeValuesModel.timeStamp}_velocity');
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

  Future<bool> writeData({required data, required velocityGraphsData}) async {
    bool finalResult = false;

    if (data == null || velocityGraphsData == null) {
      setState(() {
        finalResult = false;
      });
      return false;
    } else {
      final file = await _localFile;
      String jsonData = json.encode(data);

      final velocityFile = await _velocityDataLocalFile;
      String velocityJsonData = json.encode(velocityGraphsData);

      await file.writeAsString(jsonData);

      await readFromFile('${_realtimeValuesModel.timeStamp}').then((
        value,
      ) async {
        final readFile = json.decode(value);
        if (readFile['timestamp'] == _realtimeValuesModel.timeStamp) {
          await velocityFile.writeAsString(velocityJsonData);

          setState(() {
            finalResult = true;
          });
        } else {
          await file.delete();
          setState(() {
            finalResult = false;
          });
        }
      });

      // // Create a zip encoder
      // final archive = Archive();
      // archive.addFile(ArchiveFile(
      //     '${_realtimeValues.timeStamp}.json', jsonContent.length, utf8.encode(jsonContent)));
      // archive.addFile(ArchiveFile(
      //     '${_realtimeValues.timeStamp}_velocity', velocityJsonContent.length, utf8.encode(velocityJsonContent)));
      // archive.addFile(ArchiveFile(
      //     '${_realtimeValues.timeStamp}_acceleration', accelerationJsonContent.length, utf8.encode(accelerationJsonContent)));
      // archive.addFile(ArchiveFile(
      //     '${_realtimeValues.timeStamp}_accelerationenvelope', accelerationEnvelopeJsonContent.length, utf8.encode(accelerationEnvelopeJsonContent)));
      //
      // // Encode the archive to a Zip file
      // final zipEncoder = ZipEncoder();
      // final zipData = zipEncoder.encode(archive);
      //
      // // Write the Zip file to local storage
      // final zipFile = File('${file.parent.path}/${_realtimeValues.timeStamp}.zip');
      // await zipFile.writeAsBytes(zipData!);

      return finalResult;
    }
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
                                  await _saveData();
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
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: const Text(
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
                            DataCell(Text(_realtimeValuesModel.axisData.axis)),
                            DataCell(
                              Text(
                                _realtimeValuesModel.axisData.velocity
                                    .toString(),
                              ),
                            ),
                            DataCell(
                              Text(
                                _realtimeValuesModel.axisData.acceleration
                                    .toString(),
                              ),
                            ),
                            DataCell(
                              Text(
                                _realtimeValuesModel
                                    .axisData
                                    .accelerationEnvelope
                                    .toString(),
                              ),
                            ),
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
              // Type Dropdown and Rewrite Button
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
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TimeSeriesGraph(
                                    timeSeriesAndFFTModel:
                                        TimeSeriesAndFFTModel(
                                          fftMax: 0.0,
                                          fftMin: 0.0,
                                          fftValues: [
                                            FFTValuesModel(x: 0.0, y: 0.0),
                                          ],
                                          twfMax: 0.0,
                                          twfMin: 0.0,
                                          timeSeriesValues: [
                                            TimeSeriesValuesModel(
                                              x: 1.0,
                                              y: 1.0,
                                            ),
                                          ],
                                          peaks: [
                                            FFTPeaksModel(x: 0.0, y: 0.0),
                                          ]
                                        ),
                                    enabled: true,
                                    realtimeValuesModel: RealtimeValuesModel(
                                      timeStamp: 0,
                                      axisData: _realtimeValuesModel.axisData,
                                      readingName:
                                          _realtimeValuesModel.readingName,
                                    ),
                                    requiredRealtimeValues:
                                        _requiredRealTimeValues,
                                    fMax: _fMax,
                                    noOfLines: _noOfLines,
                                    progressDuration: _progressDuration,
                                    sensitivity: widget.sensitivity,
                                    readingName: widget.readingName,
                                    cf: cf,
                                    floorNoiseThresholdPercentage:
                                        floorNoiseThresholdPercentage,
                                    floorNoiseAttenuationFactor:
                                        floorNoiseAttenuationFactor,
                                  ),
                                ),
                              );
                              var timeSeriesAndFFTModel = await GetDataService()
                                  .getFFTSeriesData(
                                    context: context,
                                    timeStamp: _realtimeValuesModel.timeStamp,
                                    type: type,
                                    cf: cf,
                                    floorNoiseThresholdPercentage:
                                        floorNoiseThresholdPercentage,
                                    floorNoiseAttenuationFactor:
                                        floorNoiseAttenuationFactor,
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
                                i <
                                    timeSeriesAndFFTModel
                                        .timeSeriesValues
                                        .length;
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
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          _recordAgain();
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
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Column(
                children: [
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                                  (_timeSeriesAndFFTModel
                                                          .fftValues)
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
                                              timestamp: _realtimeValuesModel
                                                  .timeStamp,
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
                                              twfMax:
                                                  _timeSeriesAndFFTModel.twfMax,
                                              twfMin:
                                                  _timeSeriesAndFFTModel.twfMin,
                                              timeSeriesValues:
                                                  _timeSeriesAndFFTModel
                                                      .timeSeriesValues,
                                              peaks:
                                                  _timeSeriesAndFFTModel.peaks,
                                            );
                                      });
                                    },
                                    style: ButtonStyle(
                                      backgroundColor:
                                          WidgetStateColor.resolveWith(
                                            (states) => AppColor.buttonColor,
                                          ),
                                      foregroundColor:
                                          WidgetStateColor.resolveWith(
                                            (states) => Colors.white,
                                          ),
                                      padding:
                                          WidgetStateProperty.all<EdgeInsets>(
                                            const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 15,
                                            ),
                                          ),
                                      shape:
                                          WidgetStateProperty.all<CircleBorder>(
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
                              const SizedBox(height: 10),
                              Text(
                                'FFT Series -  $type > ${_realtimeValuesModel.axisData.axis} > ${formattedDate(timestamp: _realtimeValuesModel.timeStamp)}',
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
                                key: _cartesianChartKey,
                                backgroundColor: Colors.white,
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
                                primaryYAxis: const NumericAxis(
                                  decimalPlaces: 5,
                                ),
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
                                    '${_timeSeriesAndFFTModel.fftValues.last.x.toStringAsFixed(2)}',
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
                                keyboardType: TextInputType.number,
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
                                keyboardType: TextInputType.number,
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
                ],
              ),
              const SizedBox(height: 20),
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
                  margin: const EdgeInsets.only(top: 20),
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
                              'Time Series - $type > ${_realtimeValuesModel.axisData.axis} > ${formattedDate(timestamp: _realtimeValuesModel.timeStamp)}',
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
                                edgeLabelPlacement: EdgeLabelPlacement.shift,
                                minimum: _timeSeriesAndFFTModel.twfMin,
                                maximum: 1, // Limit to x = 1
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
                                                .where(
                                                  (e) => e.x <= 1,
                                                ) // Filter data till x = 1
                                                .toList()
                                                .cast<TimeSeriesValuesModel>(),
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
              const SizedBox(height: 20),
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
                          'Save Recorded Data',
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

  void _recordAgain() async {
    final double resolution = double.parse(_fMax) / double.parse(_noOfLines);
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
        builder: (context) => TimeSeriesGraph(
          timeSeriesAndFFTModel: TimeSeriesAndFFTModel(
            fftMax: 0.0,
            fftMin: 0.0,
            fftValues: [FFTValuesModel(x: 0.0, y: 0.0)],
            twfMax: 0.0,
            twfMin: 0.0,
            timeSeriesValues: [TimeSeriesValuesModel(x: 1.0, y: 1.0)],
            peaks: [FFTPeaksModel(x: 0.0, y: 0.0)],
          ),
          enabled: true,
          realtimeValuesModel: RealtimeValuesModel(
            timeStamp: 0,
            axisData: AxisDataModel(
              acceleration: 0.0,
              velocity: 0.0,
              accelerationEnvelope: 0.0,
              axis: 'H',
            ),
            readingName: widget.readingName,
          ),
          requiredRealtimeValues: const {'bearingLocationId': ''},
          fMax: _fMax,
          noOfLines: _noOfLines,
          progressDuration: _progressDuration,
          sensitivity: widget.sensitivity,
          readingName: widget.readingName,
          cf: cf,
          floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
          floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
        ),
      ),
    );

    var realTimeValues = await GetDataService().recordData(
      context: context,
      axis: _requiredRealTimeValues['axis'],
      channel: 1,
      fMax: _fMax,
      noOfLines: _noOfLines,
      sensitivity: widget.sensitivity,
      readingName: widget.requiredRealtimeValues['readingName'],
    );

    print('Real Time Values: $realTimeValues');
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
                _recordAgain();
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

    setState(() {
      _realtimeValuesModel = realTimeValues;
    });

    var fft = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: _realtimeValuesModel.timeStamp,
      type: type,
      cf: cf,
      floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
      floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
    );

    List<FFTValuesModel> fftValues = [];
    List<TimeSeriesValuesModel> timeSeriesValues = [];
    List<FFTPeaksModel> fftPeaks = [];

    fftValues = (fft as TimeSeriesAndFFTModel).fftValues.map((e) {
      return FFTValuesModel.fromJson({'x': e[0], 'y': e[1]});
    }).toList();

    timeSeriesValues = fft.timeSeriesValues.map((e) {
      return TimeSeriesValuesModel.fromJson({'x': e[0], 'y': e[1]});
    }).toList();

    fftPeaks = fft.peaks.map((e) {
      return FFTPeaksModel.fromJson({'x': e[0], 'y': e[1]});
    }).toList();

    var _fftData = TimeSeriesAndFFTModel(
      fftMax: fft.fftMax,
      fftMin: fft.fftMin,
      fftValues: fftValues,
      twfMax: fft.twfMax,
      twfMin: fft.twfMin,
      timeSeriesValues: timeSeriesValues,
      peaks: fftPeaks,
    );

    setState(() {
      _timeSeriesAndFFTModel = _fftData;
      _fftMin = _fftData.fftMin;
      _fftMax = _fftData.fftMax;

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
        await _saveData();
      } else if (selectedFormat != null && selectedFormat == 'uff') {
        await _saveUffData();
        await _saveData();
      }
    });
  }

  Future<void> _saveUffData() async {
    onLoading(context, 'Saving Data...');

    final rawData = await GetDataService().downloadUffData(
      context: context,
      timestamp: _realtimeValuesModel.timeStamp,
    );

    // Save rawData as a .uff file
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/${_realtimeValuesModel.timeStamp}.uff';
    final file = File(filePath);
    await file.writeAsString(rawData.toString());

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

  Future<void> _saveData() async {
    onLoading(context, 'Saving Data...');

    final rawDataDetails = await GetDataService().downloadRawData(
      context: context,
      timestamp: _realtimeValuesModel.timeStamp,
    );

    print('Raw Data Details: $rawDataDetails');
    final Map<String, dynamic> data = {
      "axis": (rawDataDetails as RawDataDetails).axis,
      "Type": rawDataDetails.type,
      "timestamp": rawDataDetails.timestamp,
      "epochTime": rawDataDetails.timestamp,
      "channel": rawDataDetails.channel,
      "fMax": rawDataDetails.fMax,
      "noOfLines": rawDataDetails.noOfLines,
      "sensitivity": widget.sensitivity,
      "readingName": widget.readingName,
      "cutoffFrequency": cf,
      "floorNoiseThresholdPercentage": floorNoiseThresholdPercentage,
      "floorNoiseAttenuationFactor": floorNoiseAttenuationFactor,
      "data": {
        "Velocity": rawDataDetails.axisData.velocity,
        "Acceleration": rawDataDetails.axisData.acceleration,
        "AccelerationEnvelope": rawDataDetails.axisData.accelerationEnvelope,
      },
      "rawData": rawDataDetails.rawData,
    };

    var velocityFFT = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: _realtimeValuesModel.timeStamp,
      type: 'Velocity',
      cf: cf,
      floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
      floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
    );

    for (int i = 0; i < 3; i++) {
      if (velocityFFT == null || velocityFFT == '') {
        velocityFFT = await GetDataService().getFFTSeriesData(
          context: context,
          timeStamp: _realtimeValuesModel.timeStamp,
          type: 'Velocity',
          cf: cf,
          floorNoiseThresholdPercentage: floorNoiseThresholdPercentage,
          floorNoiseAttenuationFactor: floorNoiseAttenuationFactor,
        );
        setState(() {
          velocityFFT = velocityFFT;
        });
      }
    }

    final Map<String, dynamic> velocityGraphsData = {
      "FFT": (velocityFFT as TimeSeriesAndFFTModel).fftValues,
      "Timeseries": velocityFFT.timeSeriesValues,
      "fft_min": velocityFFT.fftMin,
      "fft_max": velocityFFT.fftMax,
      "twf_min": velocityFFT.twfMin,
      "twf_max": velocityFFT.twfMax,
      "peaks": velocityFFT.peaks,
    };

    writeData(data: data, velocityGraphsData: velocityGraphsData).then((file) {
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
          text: 'Error occurred while saving the file. Please try again',
          context: context,
          type: "error",
        );
      }
    });
    Navigator.of(context).pop();
  }
}
