import 'package:data_analyzer/models/fft_peaks.dart';
import 'package:data_analyzer/services/getData.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../models/fft_peaks.dart';
import '../../../models/fft_values_model.dart';
import '../../../models/time_series_and_fft_model.dart';
import '../../../models/timeseries_values_model.dart';
import '../../../theme/app_color.dart';

class MaximizedGraphScreen extends StatefulWidget {
  final List<FFTValuesModel> fftValues;
  final double fftMin;
  final double fftMax;
  final List<FFTPeaksModel> fftPeaks;
  final String cf;
  final String floorNoiseThresholdPercentage;
  final String floorNoiseAttenuationFactor;
  final String type;
  final int timestamp;
  final String fMax;
  final String noOfLines;
  final bool isFromViewFFTModal;

  const MaximizedGraphScreen({
    super.key,
    required this.fftValues,
    required this.fftMin,
    required this.fftMax,
    required this.fftPeaks,
    required this.floorNoiseAttenuationFactor,
    required this.floorNoiseThresholdPercentage,
    required this.cf,
    required this.timestamp,
    required this.type,
    required this.fMax,
    required this.noOfLines,
    required this.isFromViewFFTModal,
  });

  @override
  State<MaximizedGraphScreen> createState() => _MaximizedGraphScreenState();
}

class _MaximizedGraphScreenState extends State<MaximizedGraphScreen>
    with TickerProviderStateMixin {
  late ZoomPanBehavior _fftZoomBehavior;
  late TooltipBehavior _fftTooltipBehavior;

  int _selectedTab = 0;

  final TextEditingController _cFController = TextEditingController();
  final TextEditingController _lNFTController = TextEditingController();
  final TextEditingController _lNRFController = TextEditingController();

  bool _showLNFTErrorText = false;
  bool _showLNRFErrorText = false;

  bool _showHarmonics = false;
  bool _showSidebands = false;

  final TextEditingController _frequencyController = TextEditingController();
  final TextEditingController _harmonicsController = TextEditingController();

  final TextEditingController _sidebandFreqController = TextEditingController();
  final TextEditingController _numSidebandsController = TextEditingController();

  List<PlotBand> _harmonicPlotBands = [];
  List<PlotBand> _sideBandsPlotBands = [];

  double _fftPeakClicked = 0.0;

  List<FFTValuesModel> fftValues = [];
  double fftMin = 0;
  double fftMax = 0;
  List<FFTPeaksModel> fftPeaks = [];

  String finalCf = '';
  String finallNFT = '';
  String finallNRF = '';

  @override
  void initState() {
    super.initState();
    // Lock orientation to landscape mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);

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

    _cFController.text = widget.cf;
    _lNFTController.text = widget.floorNoiseAttenuationFactor;
    _lNRFController.text = widget.floorNoiseThresholdPercentage;

    fftValues = widget.fftValues;
    fftMin = widget.fftMin;
    fftMax = widget.fftMax;
    fftPeaks = widget.fftPeaks;

    finalCf = _cFController.text;
    finallNFT = _lNFTController.text;
    finallNRF = _lNRFController.text;

    if (widget.isFromViewFFTModal) {
      setState(() {
        _selectedTab = 1;
      });
    }
  }

  @override
  void dispose() {
    // Reset orientation to default when leaving the screen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _updatePlotBands() {
    double frequency = double.tryParse(_frequencyController.text) ?? 0;
    int harmonics = int.tryParse(_harmonicsController.text) ?? 0;
    double sidebandFreq = double.tryParse(_sidebandFreqController.text) ?? 0;
    int numSidebands = int.tryParse(_numSidebandsController.text) ?? 0;

    setState(() {
      _harmonicPlotBands = [];
      _sideBandsPlotBands = [];

      for (int n = 1; n <= harmonics + 1; n++) {
        double harmonicFreq = frequency * n;

        // Add harmonic lines
        _harmonicPlotBands.add(
          PlotBand(
            start: harmonicFreq,
            end: harmonicFreq,
            borderColor: Colors.red,
            borderWidth: 1,
          ),
        );

        // Add sidebands for each harmonic
        for (int i = 1; i <= numSidebands; i++) {
          double offset = sidebandFreq * i;
          _sideBandsPlotBands.addAll([
            PlotBand(
              start: harmonicFreq + offset,
              end: harmonicFreq + offset,
              borderColor: Colors.blue,
              borderWidth: 1,
            ),
            PlotBand(
              start: harmonicFreq - offset,
              end: harmonicFreq - offset,
              borderColor: Colors.blue,
              borderWidth: 1,
            ),
          ]);
        }
      }
    });
  }

  void _increment(bool isLNRF) {
    if (isLNRF) {
      double value = double.tryParse(_lNRFController.text) ?? 0.0;
      if (value < 1) {
        setState(() {
          value += 0.1; // Increment by 0.1
          _lNRFController.text = value.toStringAsFixed(1);
        });
      }
    } else {
      double value = double.tryParse(_lNFTController.text) ?? 0.0;
      if (value < 10) {
        setState(() {
          value += 0.1; // Increment by 0.1
          _lNFTController.text = value.toStringAsFixed(1);
        });
      }
    }
  }

  void _cFIncrement() {
    double value = double.tryParse(_cFController.text) ?? 0.0;
    setState(() {
      value += 1.0; // Increment by 0.1
      _cFController.text = value.toStringAsFixed(1);
    });
  }

  void _decrement(bool isLNRF) {
    if (isLNRF) {
      double value = double.tryParse(_lNRFController.text) ?? 0.0;
      if (value > 0) {
        setState(() {
          value -= 0.1; // Decrement by 0.1
          _lNRFController.text = value.toStringAsFixed(1);
        });
      }
    } else {
      double value = double.tryParse(_lNFTController.text) ?? 0.0;
      if (value > 1) {
        setState(() {
          value -= 0.1; // Decrement by 0.1
          _lNFTController.text = value.toStringAsFixed(1);
        });
      }
    }
  }

  void _cFDecrement() {
    double value = double.tryParse(_cFController.text) ?? 0.0;
    if (value > 0) {
      setState(() {
        value -= 1.0; // Decrement by 1.0
        _cFController.text = value.toStringAsFixed(1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double graphWidth = screenWidth * 0.7; // 70% of the screen width
    final double tabsWidth = screenWidth * 0.29;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 100,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20, top: 20),
          child: OutlinedButton(
            onPressed: () {
              Navigator.pop(context, {
                'cf': finalCf,
                'floorNoiseThresholdPercentage': finallNRF,
                'floorNoiseAttenuationFactor': finallNFT,
                'fftValues': fftValues,
                'fftMin': fftMin,
                'fftMax': fftMax,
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
                const EdgeInsets.symmetric(horizontal: 15),
              ),
              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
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
        backgroundColor: AppColor.backgroundColor,
      ),
      body: SingleChildScrollView(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: tabsWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!widget.isFromViewFFTModal)
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedTab = 0;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(left: 10, top: 20),
                            color: _selectedTab == 0 ? Colors.white : null,
                            child: SizedBox(
                              width: (tabsWidth / 2) - 5,
                              height: 40,
                              child: const Align(
                                alignment: Alignment.center,
                                child: Text('Basic'),
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedTab = 1;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(top: 20),
                            color: _selectedTab == 1 ? Colors.white : null,
                            child: SizedBox(
                              width: (tabsWidth / 2) - 5,
                              height: 40,
                              child: const Align(
                                alignment: Alignment.center,
                                child: Text('FFT Peaks'),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (_selectedTab == 0)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              SizedBox(
                                width: (tabsWidth / 2) - 8,
                                child: const Text(
                                  'Floor Noise Attenuation Factor',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 5),
                              SizedBox(
                                width: (tabsWidth / 2) - 13,
                                child: const Text(
                                  'Floor Noise Threshold Percentage',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _lNFTController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d*$')),
                                      ],
                                      textAlign: TextAlign.center,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      decoration: InputDecoration(
                                        border: const OutlineInputBorder(),
                                        suffixIcon: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            GestureDetector(
                                              onTap: () => _increment(false),
                                              child: const Icon(
                                                  Icons.arrow_drop_up,
                                                  size: 30),
                                            ),
                                            GestureDetector(
                                              onTap: () => _decrement(false),
                                              child: const Icon(
                                                  Icons.arrow_drop_down,
                                                  size: 30),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (_showLNFTErrorText)
                                      const Text(
                                        'Value between 1-10',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColor.statusRed,
                                        ),
                                      )
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _lNRFController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d*$')),
                                      ],
                                      textAlign: TextAlign.center,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      decoration: InputDecoration(
                                        border: const OutlineInputBorder(),
                                        suffixIcon: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            GestureDetector(
                                              onTap: () => _increment(true),
                                              child: const Icon(
                                                  Icons.arrow_drop_up,
                                                  size: 30),
                                            ),
                                            GestureDetector(
                                              onTap: () => _decrement(true),
                                              child: const Icon(
                                                  Icons.arrow_drop_down,
                                                  size: 30),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (_showLNRFErrorText)
                                      const Text(
                                        'Max value: 1',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColor.statusRed,
                                        ),
                                      )
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    const Text('CF'),
                                    TextFormField(
                                      controller: _cFController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d*$')),
                                      ],
                                      textAlign: TextAlign.center,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      decoration: InputDecoration(
                                        border: const OutlineInputBorder(),
                                        suffixIcon: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            GestureDetector(
                                              onTap: _cFIncrement,
                                              child: const Icon(
                                                  Icons.arrow_drop_up,
                                                  size: 30),
                                            ),
                                            GestureDetector(
                                              onTap: _cFDecrement,
                                              child: const Icon(
                                                  Icons.arrow_drop_down,
                                                  size: 30),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 17),
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      final lnft =
                                          double.parse(_lNFTController.text);
                                      final lnrf =
                                          double.parse(_lNRFController.text);

                                      if (lnft > 10 || lnft < 1) {
                                        setState(() {
                                          _showLNFTErrorText = true;
                                        });
                                      } else {
                                        setState(() {
                                          _showLNFTErrorText = false;
                                        });
                                      }

                                      if (lnrf > 1) {
                                        setState(() {
                                          _showLNRFErrorText = true;
                                        });
                                      } else {
                                        setState(() {
                                          _showLNRFErrorText = false;
                                        });
                                      }

                                      if (lnft >= 1 &&
                                          lnft <= 10 &&
                                          lnrf <= 1) {
                                        var fft = await GetDataService()
                                            .getFFTSeriesData(
                                          context: context,
                                          timeStamp: widget.timestamp,
                                          type: widget.type,
                                          cf: _cFController.text,
                                          floorNoiseThresholdPercentage:
                                              _lNRFController.text,
                                          floorNoiseAttenuationFactor:
                                              _lNFTController.text,
                                        );

                                        List<FFTValuesModel> newFFTValues = [];
                                        List<TimeSeriesValuesModel>
                                            newTimeSeriesValues = [];
                                        List<FFTPeaksModel> newFFTPeaks = [];

                                        newFFTValues =
                                            (fft as TimeSeriesAndFFTModel)
                                                .fftValues
                                                .map((e) {
                                          return FFTValuesModel.fromJson({
                                            'x': e[0],
                                            'y': e[1],
                                          });
                                        }).toList();

                                        newTimeSeriesValues =
                                            fft.timeSeriesValues.map((e) {
                                          return TimeSeriesValuesModel
                                              .fromJson({
                                            'x': e[0],
                                            'y': e[1],
                                          });
                                        }).toList();

                                        newFFTPeaks = fft.peaks.map((e) {
                                          return FFTPeaksModel.fromJson({
                                            'x': e[0],
                                            'y': e[1],
                                          });
                                        }).toList();

                                        setState(() {
                                          fftPeaks = newFFTPeaks;
                                          fftValues = newFFTValues;
                                          fftMin = fft.fftMin;
                                          fftMax = fft.fftMax;
                                          finalCf = _cFController.text;
                                          finallNFT = _lNFTController.text;
                                          finallNRF = _lNRFController.text;
                                        });
                                      }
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
                                            horizontal: 15, vertical: 17),
                                      ),
                                      shape: WidgetStateProperty.all<
                                          RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                      ),
                                      side: WidgetStateProperty.all<BorderSide>(
                                        const BorderSide(
                                          color: AppColor.buttonColor,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Save',
                                      style: TextStyle(fontSize: 18),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  if (_selectedTab == 1)
                    if (_fftPeakClicked == 0.0)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 8),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.resolveWith(
                            (states) => const Color(0xFFefeef7),
                          ),
                          columnSpacing: 0,
                          dividerThickness: 0,
                          border: const TableBorder(
                            horizontalInside:
                                BorderSide(color: AppColor.colorGray1),
                          ),
                          columns: [
                            DataColumn(
                              label: SizedBox(
                                width: tabsWidth / 2,
                                child: const Text(
                                  'Amplitude',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Align(
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  width: tabsWidth / 2,
                                  child: const Text(
                                    'Frequency',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          rows:
                              List<DataRow>.generate(fftPeaks.length, (index) {
                            return DataRow(cells: [
                              DataCell(
                                SizedBox(
                                  width: tabsWidth / 2,
                                  child: Text(
                                    fftPeaks[index].y.toStringAsFixed(3),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _fftPeakClicked = fftPeaks[index].x;

                                      _frequencyController.text =
                                          '$_fftPeakClicked';
                                    });
                                  },
                                  child: SizedBox(
                                    width: tabsWidth / 2,
                                    child: Text(
                                      fftPeaks[index].x.toStringAsFixed(3),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ]);
                          }),
                        ),
                      ),
                  if (_selectedTab == 1)
                    if (_fftPeakClicked != 0.0)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _fftPeakClicked = 0.0;
                                  _harmonicsController.text = '';
                                  _frequencyController.text = '';
                                  _sidebandFreqController.text = '';
                                  _numSidebandsController.text = '';
                                  _harmonicPlotBands = [];
                                  _sideBandsPlotBands = [];
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                margin: const EdgeInsets.only(left: 10),
                                decoration: BoxDecoration(
                                  color: AppColor.buttonColor,
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: const Icon(
                                  Icons.arrow_back,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Switch(
                                  value: _showHarmonics,
                                  activeColor: AppColor.buttonColor,
                                  onChanged: (value) {
                                    setState(() {
                                      _showHarmonics = value;
                                      if (!_showHarmonics) {
                                        _frequencyController.text = '';
                                        _harmonicsController.text = '';
                                      }
                                      _updatePlotBands();
                                    });
                                  },
                                ),
                                const Text("Show Harmonics"),
                              ],
                            ),
                            if (_showHarmonics)
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text("Frequency"),
                                        const SizedBox(height: 2),
                                        TextFormField(
                                          controller: _frequencyController,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(decimal: true),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                                RegExp(r'^\d*\.?\d*$')),
                                          ],
                                          decoration: InputDecoration(
                                            hintText: 'Enter Frequency',
                                            hintStyle: TextStyle(
                                              color:
                                                  Colors.black.withOpacity(0.5),
                                            ),
                                            border: const OutlineInputBorder(),
                                          ),
                                          onChanged: (_) => _updatePlotBands(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text("Harmonics"),
                                        const SizedBox(height: 2),
                                        TextFormField(
                                          controller: _harmonicsController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                          decoration: InputDecoration(
                                            hintText: 'Enter No. of harmonics',
                                            hintStyle: TextStyle(
                                              color:
                                                  Colors.black.withOpacity(0.5),
                                            ),
                                            border: const OutlineInputBorder(),
                                          ),
                                          onChanged: (_) => _updatePlotBands(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            Row(
                              children: [
                                Switch(
                                  value: _showSidebands,
                                  activeColor: AppColor.buttonColor,
                                  onChanged: (value) {
                                    setState(() {
                                      _showSidebands = value;
                                      if (!_showSidebands) {
                                        _sidebandFreqController.text = '';
                                        _numSidebandsController.text = '';
                                      }
                                      _updatePlotBands();
                                    });
                                  },
                                ),
                                const Text('Show Sidebands'),
                              ],
                            ),
                            // Sidebands Input
                            if (_showSidebands) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _sidebandFreqController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Sideband Frequency',
                                        border: OutlineInputBorder(),
                                      ),
                                      onChanged: (_) => _updatePlotBands(),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _numSidebandsController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'No. of Sidebands',
                                        border: OutlineInputBorder(),
                                      ),
                                      onChanged: (_) => _updatePlotBands(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 20),
                          ],
                        ),
                      )
                ],
              ),
            ),
            SizedBox(
                height: MediaQuery.of(context).size.height,
                child: const VerticalDivider(color: Colors.black)),
            SizedBox(
              width: (graphWidth) - 8,
              child: Column(
                children: [
                  SfCartesianChart(
                    palette: const [Color(0xFF000033)],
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
                      edgeLabelPlacement: EdgeLabelPlacement.shift,
                      minimum: fftMin,
                      maximum: fftMax,
                      plotBands: _frequencyController.text.isNotEmpty
                          ? [
                              ..._harmonicPlotBands,
                              ..._sideBandsPlotBands,
                            ]
                          : [],
                    ),
                    primaryYAxis: const NumericAxis(decimalPlaces: 5),
                    series: <FastLineSeries<FFTValuesModel, double>>[
                      FastLineSeries<FFTValuesModel, double>(
                        dataSource: fftValues,
                        enableTooltip: true,
                        xValueMapper: (FFTValuesModel fftValues, _) =>
                            fftValues.x,
                        yValueMapper: (FFTValuesModel fftValues, _) =>
                            fftValues.y,
                        width: 0.6,
                      ),
                    ],
                    // Adding Arrow Annotation at the top
                    annotations: _frequencyController.text.isNotEmpty
                        ? <CartesianChartAnnotation>[
                            CartesianChartAnnotation(
                              widget: const Icon(
                                Icons.arrow_drop_up, // Upward arrow
                                color: Colors.black,
                                size: 24,
                              ),
                              coordinateUnit: CoordinateUnit.point,
                              x: double.parse(_frequencyController.text),
                              y: fftMax, // Position at the top
                            ),
                          ]
                        : [],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'FMax: ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                            ),
                            TextSpan(
                              text: widget.fMax,
                              style: const TextStyle(
                                fontSize: 16,
                              ),
                            )
                          ],
                          style: const TextStyle(
                            color: Colors.black,
                          ),
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'No of Lines: ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                            ),
                            TextSpan(
                              text: widget.noOfLines,
                              style: const TextStyle(
                                fontSize: 16,
                              ),
                            )
                          ],
                          style: const TextStyle(
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
