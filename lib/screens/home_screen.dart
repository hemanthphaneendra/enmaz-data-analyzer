import 'dart:convert';
import 'dart:io';

import 'package:data_analyzer/screens/view_saved_data.dart';
import 'package:data_analyzer/screens/widgets/map_to_device.dart';
import 'package:data_analyzer/screens/widgets/record_modal.dart';
import 'package:data_analyzer/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:plugin_wifi_connect/plugin_wifi_connect.dart';

import '../models/axis_data_model.dart';
import '../models/realtime_values_model.dart';
import '../theme/app_color.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        toolbarHeight: kToolbarHeight + 20,
        title: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Text(
            'Welcome Back, User',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: AppColor.colorGradientBox22,
                  ),
                  child: IconButton(
                    onPressed: () {
                      _mapToDevice(context);
                    },
                    icon: const Icon(Icons.router, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: AppColor.colorGradientBox22,
                  ),
                  child: IconButton(
                    onPressed: () {
                      _logoutAlertDialog(context);
                    },
                    icon: const Icon(Icons.logout, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 100),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () {
                    recordModal();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppColor.colorGradientBox22,
                    disabledForegroundColor: Colors.white,
                    disabledBackgroundColor: AppColor.colorGradientBox22
                        .withOpacity(0.4),
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 40,
                    ),
                    side: BorderSide(color: AppColor.colorGradientBox22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('Spectrum Analyzer'),
                ),
                const SizedBox(height: 40),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppColor.colorGradientBox22,
                    disabledForegroundColor: Colors.white,
                    disabledBackgroundColor: AppColor.colorGradientBox22
                        .withOpacity(0.4),
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 54,
                    ),
                    side: BorderSide(color: AppColor.colorGradientBox22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('Real Time Data'),
                ),
                const SizedBox(height: 40),
                OutlinedButton(
                  onPressed: () async {
                    await PluginWifiConnect.disconnect().then((value) {
                      if (value ?? false) {
                        Snackbars.showTextSnackBar(
                          text: 'Disconnected from the device',
                          context: context,
                          type: "success",
                        );
                      }
                    });
                    try {
                      final result = await InternetAddress.lookup(
                        'example.com',
                      );
                      if (result.isNotEmpty &&
                          result[0].rawAddress.isNotEmpty) {
                        final path = await _localPath;
                        final directory = Directory(path);

                        List<RealtimeValuesModel> data = [];
                        final List<FileSystemEntity> files = directory
                            .listSync();
                        for (FileSystemEntity file in files) {
                          if (file is File &&
                              !file.path.contains('machines.json') &&
                              !file.path.contains('balancer.json') &&
                              file.path.endsWith('.json')) {
                            String content = await file.readAsString();
                            Map<String, dynamic> jsonData = json.decode(
                              content,
                            );
                            data.add(
                              RealtimeValuesModel(
                                timeStamp: jsonData['timestamp'],
                                axisData: AxisDataModel(
                                  velocity: jsonData['data']['Velocity'],
                                  acceleration:
                                      jsonData['data']['Acceleration'],
                                  accelerationEnvelope:
                                      jsonData['data']['AccelerationEnvelope'],
                                  axis: jsonData['one_axis'] ?? '',
                                ),
                                readingName: jsonData['readingName'] ?? '',
                              ),
                            );
                          }
                        }

                        setState(() {
                          data = data;
                        });

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ViewSavedData(offlineTableData: data),
                          ),
                        );
                      }
                    } on SocketException catch (_) {
                      Snackbars.showTextSnackBar(
                        text:
                            'Device is not connected to the internet. Please connect to the internet and try again!!',
                        context: context,
                        type: "error",
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppColor.colorGradientBox22,
                    disabledForegroundColor: Colors.white,
                    disabledBackgroundColor: AppColor.colorGradientBox22
                        .withOpacity(0.4),
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 45,
                    ),
                    side: BorderSide(color: AppColor.colorGradientBox22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('View Saved Data'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void recordModal() {


    if (!context.mounted) return;
    context.showModal((context) {
      return RecordModal();
    });
  }

  void _mapToDevice(BuildContext context) {
    if (!context.mounted) return;
    context.showModal((context) => const MapToDevice());
  }
}

_logoutAlertDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure do you want to logout ?'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('No', style: kTextStyleButton),
          ),
          Container(
            padding: const EdgeInsets.only(right: 20),
            child: TextButton(
              onPressed: () async {
                await PluginWifiConnect.disconnect().then((value) {
                  if (value ?? false) {
                    Snackbars.showTextSnackBar(
                      text: 'Disconnected from the device',
                      context: context,
                      type: "success",
                    );
                  }
                });
                Navigator.pop(context);

                // Get.offAll(const LoginScreen());
              },
              child: const Text('Yes', style: kTextStyleButton),
            ),
          ),
        ],
      );
    },
  );
}
