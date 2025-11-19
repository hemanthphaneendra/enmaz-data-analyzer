import 'dart:convert';

import 'package:data_analyzer/widgets/common.dart';
import 'package:data_analyzer/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:responsive_builder/responsive_builder.dart';

// import 'package:wifi_iot/wifi_iot.dart';
import 'package:plugin_wifi_connect/plugin_wifi_connect.dart';

import '../../../services/getData.dart';
import '../../../theme/app_color.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widget.dart';

class MapToDevice extends StatefulWidget {
  const MapToDevice({super.key});

  @override
  State<MapToDevice> createState() => _MapToDeviceState();
}

class _MapToDeviceState extends State<MapToDevice> {
  String ipAddress = '';

  String servicePassword = '';

  // Text Controller for sl. number
  TextEditingController _controller = TextEditingController();

  String batteryPercentage = '';

  @override
  void initState() {
    _controller = TextEditingController(text: ipAddress);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateSLNumber(String name) {
    // Get the previous cursor position
    final oldText = _controller.text;
    final oldSelection = _controller.selection;

    // Calculate the new cursor position
    final newText = name;
    final newCursorOffset =
        oldSelection.baseOffset + (newText.length - oldText.length);

    // Update the text and cursor position
    setState(() {
      ipAddress = name;
      _controller.text = ipAddress;

      _controller.selection = TextSelection.fromPosition(
        TextPosition(
          offset: newCursorOffset.clamp(0, _controller.text.length),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      breakpoints:
          const ScreenBreakpoints(desktop: 900, tablet: 500, watch: 200),
      builder: (context, sizingInformation) {
        return AppModal(
          modalWidth:
              sizingInformation.deviceScreenType == DeviceScreenType.tablet
                  ? 350
                  : null,
          showFooterDivider: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Map to Device',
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Please enter the Sl. No. of the device you want to connect',
              ),
              const SizedBox(
                height: 20,
              ),
              TextField(
                controller: _controller,
                onChanged: (val) {
                  _updateSLNumber(val);
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Enter device Sl.No',
                  labelStyle: const TextStyle(color: AppColor.primaryColor),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  hintStyle: kTextStyle2.copyWith(color: AppColor.colorGray12),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 15,
                  ),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      gapPadding: 10,
                      borderSide:
                          const BorderSide(color: AppColor.primaryColor)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      gapPadding: 10,
                      borderSide:
                          const BorderSide(color: AppColor.primaryColor)),
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.qr_code_scanner,
                      size: 30,
                    ),
                    color: AppColor.primaryColor,
                    onPressed: () async {
                      String barcodeScanRes;
                      try {
                        barcodeScanRes =
                            await FlutterBarcodeScanner.scanBarcode(
                          '#ff6666',
                          'Cancel',
                          true,
                          ScanMode.QR,
                        );

                        if (barcodeScanRes == '-1') {
                          return;
                        }

                        // Show invalid Qr Code Modal if no "machineId" in the scanned result.
                        if (!barcodeScanRes.contains('slNumber')) {
                          Navigator.pop(context);
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                contentPadding: const EdgeInsets.only(
                                    left: 30, right: 50, top: 10, bottom: 10),
                                titlePadding: const EdgeInsets.only(
                                    left: 30, right: 50, top: 30),
                                title: const Text('Invalid QR Code'),
                                content:
                                    const Text('Please Scan a Valid QR Code'),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      'OK',
                                      style: kTextStyleButton,
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                          return;
                        }

                        final jsonBarCodeRes = json.decode(barcodeScanRes);
                        final slNumber = jsonBarCodeRes['slNumber'];

                        _updateSLNumber(slNumber);

                        // _updateSensorName(barcodeScanRes);
                      } on PlatformException {
                        barcodeScanRes = 'Failed to get platform version.';
                      }
                      // If the widget was removed from the tree while the asynchronous platform
                      // message was in flight, we want to discard the reply rather than calling
                      // setState to update our non-existent appearance.
                      if (!mounted) return;
                    },
                  ),
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: ipAddress.isNotEmpty
                          ? () {
                              connectToWifi(ipAddress, 'Enmaz@123');
                            }
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: AppColor.colorGradientBox22,
                        disabledForegroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColor.colorGradientBox22.withOpacity(0.4),
                        side: BorderSide(
                          color: ipAddress.isNotEmpty
                              ? AppColor.colorGradientBox22
                              : AppColor.colorGradientBox22.withOpacity(0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: const Text('Submit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              if (batteryPercentage != '')
                if (batteryPercentage == '0%' ||
                    batteryPercentage == '10%' ||
                    batteryPercentage == '20%')
                  Text(
                    '⚠️ Warning! Your device battery is at $batteryPercentage. Performance may be affected. Please charge your device!',
                    style: const TextStyle(
                      color: AppColor.statusOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              if (batteryPercentage != '')
                if (batteryPercentage != '0%' &&
                    batteryPercentage != '10%' &&
                    batteryPercentage != '20%')
                  Text(
                    'Battery Percentage: $batteryPercentage',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColor.statusGreen,
                    ),
                  ),
              const SizedBox(height: 15),
              OutlinedButton(
                onPressed: () {
                  context.showModal(
                    (context) => AppModal(
                      title: const Text(
                        'Service Device',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Are you sure you want to service the device?',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          const Text(
                            'Please enter the service password to service the device',
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextField(
                            onChanged: (val) {
                              setState(() {
                                servicePassword = val;
                              });
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Enter service Password',
                              labelStyle:
                                  const TextStyle(color: AppColor.primaryColor),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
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
                          const SizedBox(
                            height: 30,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.black,
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                  child: const Text('Cancel'),
                                ),
                              ),
                              const SizedBox(width: 30),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    if (servicePassword == 'Aams@123') {
                                      context.showModal((context) => AppModal(
                                            showTitle: false,
                                            content: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const SizedBox(
                                                  height: 20,
                                                ),
                                                const Text(
                                                    'Please configure your Hotspot with:'),
                                                const SizedBox(
                                                  height: 20,
                                                ),
                                                RichText(
                                                  text:
                                                      const TextSpan(children: [
                                                    TextSpan(
                                                      text: 'SSID: ',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: 'Enmaz_24bit',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ]),
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                RichText(
                                                  text:
                                                      const TextSpan(children: [
                                                    TextSpan(
                                                      text: 'Password: ',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: 'Enmaz@123',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ]),
                                                ),
                                                const SizedBox(
                                                  height: 20,
                                                ),
                                                Align(
                                                  alignment: Alignment.center,
                                                  child: OutlinedButton(
                                                    onPressed: () async {
                                                      await GetDataService()
                                                          .serviceDevice(
                                                              context: context);

                                                      await PluginWifiConnect
                                                              .disconnect()
                                                          .then(
                                                        (value) {
                                                          if (value ?? false) {
                                                            Snackbars
                                                                .showTextSnackBar(
                                                              text:
                                                                  'Disconnected from the device',
                                                              context: context,
                                                              type: "success",
                                                            );
                                                          }
                                                        },
                                                      );
                                                      SystemNavigator.pop();
                                                    },
                                                    style: OutlinedButton
                                                        .styleFrom(
                                                      foregroundColor:
                                                          Colors.white,
                                                      backgroundColor: AppColor
                                                          .colorGradientBox22,
                                                      disabledForegroundColor:
                                                          Colors.white,
                                                      disabledBackgroundColor:
                                                          AppColor
                                                              .colorGradientBox22
                                                              .withOpacity(0.4),
                                                      side: const BorderSide(
                                                        color: AppColor
                                                            .colorGradientBox22,
                                                      ),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                      ),
                                                    ),
                                                    child: const Text('Ok'),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ));
                                    }
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor:
                                        AppColor.colorGradientBox22,
                                    disabledForegroundColor: Colors.white,
                                    disabledBackgroundColor: AppColor
                                        .colorGradientBox22
                                        .withOpacity(0.4),
                                    side: BorderSide(
                                      color: servicePassword.isNotEmpty
                                          ? AppColor.colorGradientBox22
                                          : AppColor.colorGradientBox22
                                              .withOpacity(0.4),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                  child: const Text('Submit'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: AppColor.colorGradientBox22,
                  disabledForegroundColor: Colors.white,
                  disabledBackgroundColor:
                      AppColor.colorGradientBox22.withOpacity(0.4),
                  side: BorderSide(
                    color: servicePassword.isNotEmpty
                        ? AppColor.colorGradientBox22
                        : AppColor.colorGradientBox22.withOpacity(0.4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: const Text('Service Now'),
              ),
            ],
          ),
        );
      },
    );
  }

  void connectToWifi(String ssid, String password) async {
    hideKeyboard();
    bool? isConnected =
        await PluginWifiConnect.connectToSecureNetwork(ssid, password);

    if (isConnected!) {
      Navigator.of(context).pop();
      // batteryPercentage = await GetDataService().getBatteryPercentage(
      //   context: context,
      // );
      //
      // setState(() {
      //   batteryPercentage = batteryPercentage;
      // });

      Snackbars.showTextSnackBar(
        text: "Successfully connected to $ssid",
        context: context,
        type: "success",
      );
    } else {
      Snackbars.showTextSnackBar(
        text: "Could not connect to $ssid",
        context: context,
        type: "error",
      );
    }
  }
}
