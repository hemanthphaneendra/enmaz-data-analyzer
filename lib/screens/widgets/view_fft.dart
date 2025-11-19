import 'dart:convert';
import 'dart:io';

import 'package:data_analyzer/models/fft_values_model.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../models/fft_peaks.dart';
import '../../models/raw_data_details.dart';
import '../../models/time_series_and_fft_model.dart';
import '../../models/timeseries_values_model.dart';
import '../../services/getData.dart';
import '../../theme/app_color.dart';
import '../../widgets/dialog.dart';
import '../result/widgets/maximized_graph_screen.dart';
import '../../theme/app_theme.dart';

class ViewFft extends StatefulWidget {
  const ViewFft({
    super.key,
    required this.timeStamp,
    required this.isLocal,
    this.showTimeSeries = false,
  });

  final int timeStamp;
  final bool isLocal;
  final bool showTimeSeries;

  @override
  State<ViewFft> createState() => _ViewFftState();
}

class _ViewFftState extends State<ViewFft> {
  TimeSeriesAndFFTModel _fftData = TimeSeriesAndFFTModel(
    fftMax: 0.0,
    fftMin: 0.0,
    fftValues: [
      FFTValuesModel(
        x: 1.0,
        y: 1.0,
      ),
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
      FFTPeaksModel(
        x: 0.0,
        y: 0.0,
      ),
    ],
  );

  late ZoomPanBehavior _fftZoomBehavior;
  late TooltipBehavior _fftTooltipBehavior;

  late ZoomPanBehavior _timeSeriesZoomBehavior;
  late TooltipBehavior _timeSeriesTooltipBehavior;

  // Selected type
  String type = 'Select Parameter';

  List<String> types = ['Velocity', 'Acceleration', 'Accelerationenvelope'];

  bool _isLoading = false;

  double _fftMin = 0;

  double _fftMax = 0;

  String cf = '';
  String floorNoiseAttenuationFactor = '';
  String floorNoiseThresholdPercentage = '';
  String fMax = '';
  String noOfLines = '';

  @override
  void initState() {
    super.initState();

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

    if (widget.isLocal) {
      _getFFTData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppModal(
      insetPadding: const EdgeInsets.all(10),
      title: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'FFT Plot',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 22,
              width: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                alignment: Alignment.topCenter,
                icon: const Icon(
                  Icons.close,
                  color: Color(0xFF707070),
                  size: 22,
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            )
          ],
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: !widget.isLocal ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
              children: [
                if (widget.isLocal)
                  RichText(
                    text: const TextSpan(
                      text: 'Type: ',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      children: [
                        TextSpan(
                          text: 'Velocity',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!widget.isLocal)
                  const SizedBox(
                    width: 120,
                    child: Text(
                      'Select Parameters:',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (!widget.isLocal)
                  Expanded(
                    child: InputDecorator(
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.all(8),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide:
                          const BorderSide(color: AppColor.primaryColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide:
                          const BorderSide(color: AppColor.primaryColor),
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
                            setState(() {
                              _isLoading = true;
                            });

                            // if (!widget.isLocal) {
                            //   final rawDataDetails =
                            //   await GetDataService().downloadRawData(
                            //     context: context,
                            //     timestamp: widget.timeStamp,
                            //   );
                            //
                            //   setState(() {
                            //     cf = (rawDataDetails as RawDataDetails).cf;
                            //     floorNoiseAttenuationFactor =
                            //         rawDataDetails.floorNoiseAttenuationFactor;
                            //     floorNoiseThresholdPercentage = rawDataDetails
                            //         .floorNoiseThresholdPercentage;
                            //     fMax = rawDataDetails.fMax;
                            //     noOfLines = rawDataDetails.noOfLines;
                            //   });
                            // }

                            var _localData = widget.isLocal
                                ? await _getFFTData()
                                : widget.showTimeSeries
                                ? null
                                : await GetDataService().getFFTSeriesData(
                              context: context,
                              timeStamp: widget.timeStamp,
                              type: type,
                              cf: cf,
                              floorNoiseAttenuationFactor:
                              floorNoiseAttenuationFactor,
                              floorNoiseThresholdPercentage:
                              floorNoiseThresholdPercentage,
                            );

                            List<FFTValuesModel> fftValues = [];
                            List timeSeriesValues = [];
                            List<FFTPeaksModel> fftPeaks = [];

                            for (int i = 0;
                            i < _localData.fftValues.length;
                            i++) {
                              fftValues.add(
                                FFTValuesModel.fromJson(
                                  {
                                    'x': _localData.fftValues[i][0],
                                    'y': _localData.fftValues[i][1],
                                  },
                                ),
                              );
                            }
                            // fftValues = _localData.fftValues.map((e) {
                            //   return FFTValuesModel.fromJson({
                            //     'x': e[0],
                            //     'y': e[1],
                            //   });
                            // }).toList();

                            timeSeriesValues =
                                _localData.timeSeriesValues.map((e) {
                                  return TimeSeriesValuesModel.fromJson({
                                    'x': e[0],
                                    'y': e[1],
                                  });
                                }).toList();

                            for (int i = 0; i < _localData.peaks.length; i++) {
                              fftPeaks.add(
                                FFTPeaksModel.fromJson({
                                  'x': _localData.peaks[i][0],
                                  'y': _localData.peaks[i][1],
                                }),
                              );
                            }

                            _fftData = TimeSeriesAndFFTModel(
                              fftMax: _localData.fftMax,
                              fftMin: _localData.fftMin,
                              fftValues: fftValues,
                              twfMax: _localData.twfMax,
                              twfMin: _localData.twfMin,
                              timeSeriesValues: timeSeriesValues,
                              peaks: fftPeaks,
                            );
                            setState(() {
                              _fftData = _fftData;
                              _fftMin = _localData.fftMin;
                              _fftMax = _localData.fftMax;
                              _isLoading = false;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                if (type != 'Select Parameter')
                  OutlinedButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) {
                          return MaximizedGraphScreen(
                            fftValues:
                            _fftData.fftValues as List<FFTValuesModel>,
                            fftMin: _fftData.fftMin,
                            fftMax: _fftData.fftMax,
                            fftPeaks: _fftData.peaks as List<FFTPeaksModel>,
                            cf: cf,
                            floorNoiseThresholdPercentage:
                            floorNoiseThresholdPercentage,
                            floorNoiseAttenuationFactor:
                            floorNoiseAttenuationFactor,
                            type: type,
                            timestamp: widget.timeStamp,
                            fMax: fMax,
                            noOfLines: noOfLines,
                            isFromViewFFTModal: true,
                          );
                        }),
                      );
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
                            horizontal: 20, vertical: 15),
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
            const SizedBox(height: 30),
            if (_isLoading)
              const SizedBox(
                height: 300,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Column(
                children: [
                  SfCartesianChart(
                    zoomPanBehavior: _fftZoomBehavior,
                    tooltipBehavior: _fftTooltipBehavior,
                    onTooltipRender: (TooltipArgs args) {
                      String xValue = args.text != null
                          ? double.parse(args.text!.split(' : ')[0])
                          .toStringAsFixed(3)
                          : '';
                      String yValue =
                      args.text != null ? args.text!.split(' : ')[1] : '';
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
                    series: <FastLineSeries<FFTValuesModel, double>>[
                      FastLineSeries<FFTValuesModel, double>(
                        dataSource: _fftData.fftValues.length > 1
                            ? (_fftData.fftValues) as List<FFTValuesModel>
                            : [],
                        enableTooltip: true,
                        xValueMapper: (FFTValuesModel fftValues, _) =>
                        fftValues.x,
                        yValueMapper: (FFTValuesModel fftValues, _) =>
                        fftValues.y,
                      ),
                    ],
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
                            labelStyle:
                            const TextStyle(color: AppColor.primaryColor),
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            hintStyle: kTextStyle2.copyWith(
                                color: AppColor.colorGray12),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 15,
                            ),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                    color: AppColor.primaryColor)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                    color: AppColor.primaryColor)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          onChanged: (val) {
                            if (val.isEmpty) {
                              setState(() {
                                _fftMax = _fftData.fftMax;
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
                            labelStyle:
                            const TextStyle(color: AppColor.primaryColor),
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            hintStyle: kTextStyle2.copyWith(
                                color: AppColor.colorGray12),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 15,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(3),
                              gapPadding: 10,
                              borderSide: const BorderSide(
                                  color: AppColor.primaryColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(3),
                              gapPadding: 10,
                              borderSide: const BorderSide(
                                  color: AppColor.primaryColor),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _localMainFile({required timestamp}) async {
    final path = await _localPath;
    return File('$path/$timestamp.json');
  }

  Future<File> _localVelocityFile({required timestamp}) async {
    final path = await _localPath;
    return File('$path/${timestamp}_velocity');
  }

  Future<TimeSeriesAndFFTModel> _getFFTData() async {
    final mainFile = await _localMainFile(
      timestamp: widget.timeStamp,
    );

    // Read the JSON file content
    String mainJsonContent = await mainFile.readAsString();

    // Decode the JSON content
    Map<String, dynamic> mainData = json.decode(mainJsonContent);

    setState(() {
      cf = mainData['cutoffFrequency'];
      floorNoiseAttenuationFactor = mainData['floorNoiseAttenuationFactor'];
      floorNoiseThresholdPercentage = mainData['floorNoiseThresholdPercentage'];
      fMax = mainData['fMax'];
      noOfLines = mainData['noOfLines'];
    });

    final file = await _localVelocityFile(timestamp: widget.timeStamp);

    // Read the JSON file content
    String jsonContent = await file.readAsString();

    // Decode the JSON content
    Map<String, dynamic> data = json.decode(jsonContent);

    var _localData = TimeSeriesAndFFTModel(
      fftMax: data['fft_max'],
      fftMin: data['fft_min'],
      fftValues: data['FFT'],
      twfMax: data['twf_max'],
      twfMin: data['twf_min'],
      timeSeriesValues: data['Timeseries'],
      peaks: data['peaks'] ?? [],
    );

    List<FFTValuesModel> fftValues = [];
    List timeSeriesValues = [];
    List<FFTPeaksModel> fftPeaks = [];

    for (int i = 0; i < _localData.fftValues.length; i++) {
      fftValues.add(
        FFTValuesModel.fromJson(
          {
            'x': _localData.fftValues[i][0],
            'y': _localData.fftValues[i][1],
          },
        ),
      );
    }
    // fftValues = _localData.fftValues.map((e) {
    //   return FFTValuesModel.fromJson({
    //     'x': e[0],
    //     'y': e[1],
    //   });
    // }).toList();

    timeSeriesValues = _localData.timeSeriesValues.map((e) {
      return TimeSeriesValuesModel.fromJson({
        'x': e[0],
        'y': e[1],
      });
    }).toList();

    for (int i = 0; i < _localData.peaks.length; i++) {
      fftPeaks.add(
        FFTPeaksModel.fromJson({
          'x': _localData.peaks[i][0],
          'y': _localData.peaks[i][1],
        }),
      );
    }

    _fftData = TimeSeriesAndFFTModel(
      fftMax: _localData.fftMax,
      fftMin: _localData.fftMin,
      fftValues: fftValues,
      twfMax: _localData.twfMax,
      twfMin: _localData.twfMin,
      timeSeriesValues: timeSeriesValues,
      peaks: fftPeaks,
    );
    setState(() {
      _fftData = _fftData;
      _fftMin = _localData.fftMin;
      _fftMax = _localData.fftMax;
      _isLoading = false;
      type = 'Velocity';
    });

    return _fftData;
  }
}
