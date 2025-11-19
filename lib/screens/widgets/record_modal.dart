import 'package:flutter/material.dart';

import '../../models/axis_data_model.dart';
import '../../models/fft_peaks.dart';
import '../../models/fft_values_model.dart';
import '../../models/realtime_values_model.dart';
import '../../models/time_series_and_fft_model.dart';
import '../../models/timeseries_values_model.dart';
import '../../services/getData.dart';
import '../../theme/app_color.dart';
import '../../widgets/dialog.dart';
import '../../widgets/labeled_text_input.dart';
import '../result/time_series_graph.dart';
import '../result/time_series_graph_tri_axial.dart';

class RecordModal extends StatefulWidget {
  const RecordModal({super.key});

  @override
  State<RecordModal> createState() => _RecordModalState();
}

class _RecordModalState extends State<RecordModal> {
  final TextEditingController _sensitivityController = TextEditingController();
  final TextEditingController _readingNameController = TextEditingController();

  String axis = 'Select Axis';

  List<String> axes = ['Single', 'TriAxial'];

  // To track which image is selected
  int _selectedIndex = -1;

  List<String> fMaxList = [
    '25',
    '50',
    '100',
    '200',
    '400',
    '800',
    '1600',
    '3200',
  ];
  String fMax = 'Select Fmax';

  List<String> noOfLinesList = [];
  String noOfLines = 'Select No of Lines';

  @override
  Widget build(BuildContext context) {
    return AppModal(
      showFooterDivider: false,
      title: const Text('Record Data'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LabeledTextInput(
              label: 'Sensitivity',
              controller: _sensitivityController,
              hintText: 'Enter Sensitivity (mv/g)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            InputDecorator(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  isExpanded: true,
                  hint: Text(
                    fMax,
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    textAlign: TextAlign.start,
                  ),
                  items: fMaxList
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (String? value) {
                    setState(() {
                      fMax = value!;
                    });
                    _generateNoOfLinesList();
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            // No of lines
            InputDecorator(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  isExpanded: true,
                  hint: Text(
                    noOfLines,
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    textAlign: TextAlign.start,
                  ),
                  items: noOfLinesList
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (String? value) {
                    setState(() {
                      noOfLines = value!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            // axes
            InputDecorator(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  isExpanded: true,
                  hint: Text(
                    axis,
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    textAlign: TextAlign.start,
                  ),
                  items: axes.map((e) {
                    return DropdownMenuItem(
                      value: e,
                      child: Text(
                        e,
                        style: const TextStyle(color: Colors.black),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() {
                        axis = value;
                      });
                    }

                    if(axis == 'Single') {
                      setState(() {
                        _selectedIndex = -1;
                      });
                    }
                  },
                ),
              ),
            ),
            if (axis == 'TriAxial') const SizedBox(height: 20),
            if (axis == 'TriAxial')
              const Text('Please select axis Orientation:'),
            if (axis == 'TriAxial') const SizedBox(height: 10),
            if (axis == 'TriAxial')
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSelectableImage(0, 'assets/images/image1.jpeg'),
                  _buildSelectableImage(1, 'assets/images/image2.jpeg'),
                  _buildSelectableImage(2, 'assets/images/image3.jpeg'),
                ],
              ),
            const SizedBox(height: 30),
            LabeledTextInput(
              label: 'Reading Name',
              controller: _readingNameController,
              hintText: 'Enter Reading Name',
            ),
            const SizedBox(height: 30),
            OutlinedButton(
              onPressed: axis == 'Single' && _selectedIndex == -1
                  ? () async {
                _record();
              }
                  : axis == 'TriAxial' && _selectedIndex != -1
                  ? () async {
                _recordTriaxial();
              }
                  : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: AppColor.colorGradientBox22,
                disabledForegroundColor: Colors.white,
                disabledBackgroundColor: AppColor.colorGradientBox22
                    .withOpacity(0.4),
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 70,
                ),
                side: BorderSide(
                  color:
                  fMax != 'Select Fmax' && noOfLines != 'Select No of Lines'
                      ? AppColor.colorGradientBox22
                      : AppColor.colorGradientBox22.withOpacity(0.4),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: const Text('Record'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectableImage(int index, String imagePath) {
    bool isSelected = _selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedIndex = index; // Update the selected index
          });
        },
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Image.asset(imagePath, fit: BoxFit.contain),
            ),
            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors
                        .white, // Background color for better visibility
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.blue,
                    size: 20, // Adjust size if needed
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _generateNoOfLinesList() {
    noOfLinesList.clear();
    if (fMax == '25') {
      noOfLinesList = ['100', '200', '400', '800'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else if (fMax == '50') {
      noOfLinesList = ['200', '400', '800', '1600'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else if (fMax == '100') {
      noOfLinesList = ['400', '800', '1600'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else if (fMax == '200') {
      noOfLinesList = ['400', '800', '1600'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else if (fMax == '400') {
      noOfLinesList = ['800', '1600', '3200'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else if (fMax == '800') {
      noOfLinesList = ['1600', '3200'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else if (fMax == '1600') {
      noOfLinesList = ['3200', '6400'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else if (fMax == '3200') {
      noOfLinesList = ['6400', '12800'];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    } else {
      noOfLinesList = [];
      setState(() {
        noOfLines = 'Select No of Lines';
      });
    }
  }

  String _oneAxis({required int i}) {
    if (_selectedIndex == 0) {
      if (i == 0) {
        return 'H';
      } else if (i == 1) {
        return 'A';
      } else {
        return 'V';
      }
    } else if (_selectedIndex == 1) {
      if (i == 0) {
        return 'A';
      } else if (i == 1) {
        return 'H';
      } else {
        return 'V';
      }
    } else {
      if (i == 0) {
        return 'V';
      } else if (i == 1) {
        return 'A';
      } else {
        return 'H';
      }
    }
  }

  void _record() async {
    final double resolution = double.parse(fMax) / double.parse(noOfLines);
    double sr = 0;
    double progressTime = 0;

    if (double.parse(fMax) <= 400) {
      sr = (resolution * 32000) / 1.6;
      progressTime = 32000 / sr;
    } else {
      sr = (resolution * 64000) / 1.6;
      progressTime = 64000 / sr;
    }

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
            readingName: _readingNameController.text.isEmpty
                ? 'Test Reading'
                : _readingNameController.text,
          ),
          requiredRealtimeValues: const {'bearingLocationId': ''},
          fMax: fMax,
          noOfLines: noOfLines,
          progressDuration: progressTime,
          sensitivity: int.parse(_sensitivityController.text),
          readingName: _readingNameController.text.isEmpty
              ? 'Test Reading'
              : _readingNameController.text,
          cf: '5',
          floorNoiseAttenuationFactor: '10',
          floorNoiseThresholdPercentage: '1',
        ),
      ),
    );

    var realtimeValuesModel = await GetDataService().recordData(
      context: context,
      axis: axis,
      channel: 1,
      fMax: fMax,
      noOfLines: noOfLines,
      sensitivity: int.parse(_sensitivityController.text),
      readingName: _readingNameController.text.isEmpty
          ? 'Test Reading'
          : _readingNameController.text,
    );

    if (realtimeValuesModel == null) {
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
    if (realtimeValuesModel == '') {
      Navigator.of(context).pop();
      context.showModal((context) {
        return AppModal(
          showFooterDivider: false,
          title: const Text('Something went wrong'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Please try again later'),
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
    if (realtimeValuesModel == 'Header Mismatch in Firmware Output') {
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
                style: TextStyle(fontSize: 13),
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

    var fft = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: (realtimeValuesModel as RealtimeValuesModel).timeStamp,
      type: 'Velocity',
      cf: '5',
      floorNoiseAttenuationFactor: '10',
      floorNoiseThresholdPercentage: '1',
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

    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TimeSeriesGraph(
          timeSeriesAndFFTModel: TimeSeriesAndFFTModel(
            fftMax: fft.fftMax,
            fftMin: fft.fftMin,
            fftValues: fftValues,
            twfMax: fft.twfMax,
            twfMin: fft.twfMin,
            timeSeriesValues: timeSeriesValues,
            peaks: fftPeaks,
          ),
          enabled: false,
          realtimeValuesModel: realtimeValuesModel,
          requiredRealtimeValues: {
            'axis': axis,
            'readingName': _readingNameController.text.isEmpty
                ? 'Test Reading'
                : _readingNameController.text,
          },
          fMax: fMax,
          noOfLines: noOfLines,
          progressDuration: progressTime,
          sensitivity: int.parse(_sensitivityController.text),
          readingName: _readingNameController.text.isEmpty
              ? 'Test Reading'
              : _readingNameController.text,
          cf: '5',
          floorNoiseAttenuationFactor: '10',
          floorNoiseThresholdPercentage: '1',
        ),
      ),
    );
  }

  void _recordTriaxial() async {
    final double resolution = double.parse(fMax) / double.parse(noOfLines);
    double sr = 0;
    double progressTime = 0;

    if (double.parse(fMax) <= 400) {
      sr = (resolution * 32000) / 1.6;
      progressTime = 32000 / sr;
    } else {
      sr = (resolution * 64000) / 1.6;
      progressTime = 64000 / sr;
    }

    progressTime = progressTime * 3;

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
            peaks: [FFTPeaksModel(x: 0.0, y: 0.0)],
          ),
          enabled: true,
          hVAData: const [
            ['a', 0, 0, 0],
            ['a', 0, 0, 0],
            ['a', 0, 0, 0],
          ],
          timestamps: const [0, 0, 0],
          requiredRealtimeValues: const {
            'machineName': 'test',
            'bearingLocationId': '',
            'bearingLocationName': '',
          },
          fMax: fMax,
          noOfLines: noOfLines,
          progressDuration: progressTime,
          sensitivity: int.parse(_sensitivityController.text),
          readingName: _readingNameController.text.isEmpty
              ? 'Test Reading'
              : _readingNameController.text,
          cf: '5',
          floorNoiseAttenuationFactor: '10',
          floorNoiseThresholdPercentage: '1',
        ),
      ),
    );

    List hVAData = [];
    List<int> timestampArray = [];
    for (int i = 0; i < 3; i++) {
      var realtimeValuesModel = await GetDataService().recordData(
        context: context,
        axis: axis,
        oneAxis: _oneAxis(i: i),
        channel: i + 1,
        fMax: fMax,
        noOfLines: noOfLines,
        sensitivity: int.parse(_sensitivityController.text),
        readingName: _readingNameController.text.isEmpty
            ? 'Test Reading'
            : _readingNameController.text,
      );
      if (realtimeValuesModel == null) {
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
      if (realtimeValuesModel == '') {
        Navigator.of(context).pop();
        context.showModal((context) {
          return AppModal(
            showFooterDivider: false,
            title: const Text('Something went wrong'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Please try again later'),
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
      if (realtimeValuesModel == 'Header Mismatch in Firmware Output') {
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
                  _recordTriaxial();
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
        (realtimeValuesModel as RealtimeValuesModel).axisData.axis,
        realtimeValuesModel.axisData.velocity,
        realtimeValuesModel.axisData.acceleration,
        realtimeValuesModel.axisData.accelerationEnvelope,
      ]);

      timestampArray.add(realtimeValuesModel.timeStamp);
    }
    var fft = await GetDataService().getFFTSeriesData(
      context: context,
      timeStamp: timestampArray.first,
      type: 'Velocity',
      cf: '5',
      floorNoiseAttenuationFactor: '10',
      floorNoiseThresholdPercentage: '1',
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

    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TimeSeriesGraphTriAxial(
          timeSeriesAndFFTModel: TimeSeriesAndFFTModel(
            fftMax: fft.fftMax,
            fftMin: fft.fftMin,
            fftValues: fftValues,
            twfMax: fft.twfMax,
            twfMin: fft.twfMin,
            timeSeriesValues: timeSeriesValues,
            peaks: fftPeaks,
          ),
          enabled: false,
          hVAData: hVAData,
          timestamps: timestampArray,
          requiredRealtimeValues: {
            'axis': axis,
            'oneAxis': 'H',
            'fMax': fMax,
            'noOfLines': noOfLines,
            'readingName': _readingNameController.text.isEmpty
                ? 'Test Reading'
                : _readingNameController.text,
          },
          fMax: fMax,
          noOfLines: noOfLines,
          progressDuration: progressTime,
          sensitivity: int.parse(_sensitivityController.text),
          readingName: _readingNameController.text.isEmpty
              ? 'Test Reading'
              : _readingNameController.text,
          cf: '5',
          floorNoiseAttenuationFactor: '10',
          floorNoiseThresholdPercentage: '1',
        ),
      ),
    );
  }
}
