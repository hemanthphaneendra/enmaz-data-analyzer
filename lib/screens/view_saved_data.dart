import 'dart:io';

import 'package:data_analyzer/screens/widgets/view_fft.dart';
import 'package:data_analyzer/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/realtime_values_model.dart';
import '../theme/app_color.dart';

class ViewSavedData extends StatefulWidget {
  const ViewSavedData({super.key, required this.offlineTableData});

  final List<RealtimeValuesModel> offlineTableData;

  @override
  State<ViewSavedData> createState() => _ViewSavedDataState();
}

class _ViewSavedDataState extends State<ViewSavedData> {
  late List<RealtimeValuesModel> offlineTableData;
  late List<RealtimeValuesModel> filteredTableData;

  // Timestamps of selected data rows
  List<int> selectedItems = [];

  // Date filter variable
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    offlineTableData = widget.offlineTableData;
    filteredTableData = List.from(offlineTableData);
  }

  void _applyDateFilter() {
    setState(() {
      if (selectedDate != null) {
        filteredTableData = offlineTableData.where((data) {
          DateTime dataDate =
          DateTime.fromMillisecondsSinceEpoch(data.timeStamp * 1000);
          // Check if the data date is on the same day as the selected date
          return dataDate.year == selectedDate!.year &&
              dataDate.month == selectedDate!.month &&
              dataDate.day == selectedDate!.day;
        }).toList();
      } else {
        filteredTableData = List.from(offlineTableData);
      }
      selectedItems.clear();
    });
  }

  void _clearDateFilter() {
    setState(() {
      selectedDate = null;
      filteredTableData = List.from(offlineTableData);
      selectedItems.clear();
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
      _applyDateFilter();
    }
  }

  Future<void> _showShareFormatDialog(int timestamp) async {
    String? _selectedFormat = 'json';
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Share Format'),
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
              child: const Text('Share'),
            ),
          ],
        );
      },
    ).then((selectedFormat) async {
      if (selectedFormat != null) {
        if (selectedFormat == 'json') {
          final path = await _localPath;
          final filePath = '$path/$timestamp.json';
          final file = File(filePath);
          if (await file.exists()) {
            await Share.shareXFiles([XFile(filePath)], text: 'Sharing JSON data file');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('JSON file not found.')),
            );
          }
        } else if (selectedFormat == 'uff') {
          final path = await _localPath;
          final uffFilePath = '$path/$timestamp.uff';
          final uffFile = File(uffFilePath);
          if (await uffFile.exists()) {
            await Share.shareXFiles([XFile(uffFilePath)], text: 'Sharing UFF data file');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('UFF file not found for the current file.')),
            );
          }
        }
      }
    });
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
              Navigator.pop(context);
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
                  const BorderSide(
                    color: AppColor.buttonColor,
                  ),
                ),
              ),
              child: const Text('Logout'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 20,
            ),
            // Date Filter Section
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectDate,
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        selectedDate != null
                            ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                            : 'Filter by Date',
                      ),
                      style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith(
                              (states) => selectedDate != null
                              ? AppColor.buttonColor
                              : Colors.white,
                        ),
                        foregroundColor: WidgetStateColor.resolveWith(
                              (states) => selectedDate != null
                              ? Colors.white
                              : AppColor.buttonColor,
                        ),
                        padding: WidgetStateProperty.all<EdgeInsets>(
                          const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 12),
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
                    ),
                  ),
                  if (selectedDate != null) ...[
                    const SizedBox(width: 10),
                    IconButton(
                      onPressed: _clearDateFilter,
                      icon: const Icon(Icons.clear),
                      style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith(
                              (states) => Colors.red.shade100,
                        ),
                        foregroundColor: WidgetStateColor.resolveWith(
                              (states) => Colors.red,
                        ),
                      ),
                      tooltip: 'Clear filter',
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Padding(
            //   padding: const EdgeInsets.only(left: 20, right: 20),
            //   child: Expanded(
            //     child: OutlinedButton(
            //       onPressed: () {
            //         context.showModal(
            //               (context) => AppModal(
            //             title: Padding(
            //               padding: const EdgeInsets.only(bottom: 20),
            //               child: Row(
            //                 mainAxisAlignment:
            //                 MainAxisAlignment.spaceBetween,
            //                 children: [
            //                   const Text(
            //                     'Confirm Deletion',
            //                     style: TextStyle(
            //                       fontSize: 18,
            //                       fontWeight: FontWeight.bold,
            //                     ),
            //                   ),
            //                   SizedBox(
            //                     height: 22,
            //                     width: 40,
            //                     child: IconButton(
            //                       padding: EdgeInsets.zero,
            //                       alignment: Alignment.topCenter,
            //                       icon: const Icon(
            //                         Icons.close,
            //                         color: Color(0xFF707070),
            //                         size: 22,
            //                       ),
            //                       onPressed: () {
            //                         Navigator.of(context).pop();
            //                       },
            //                     ),
            //                   )
            //                 ],
            //               ),
            //             ),
            //             content: Column(
            //               mainAxisSize: MainAxisSize.min,
            //               children: [
            //                 const Text(
            //                   'Are you sure you want to delete?',
            //                   style: TextStyle(
            //                     fontSize: 16,
            //                   ),
            //                 ),
            //                 const SizedBox(
            //                   height: 20,
            //                 ),
            //                 const Text(
            //                   'This action cannot be undone.',
            //                   style: TextStyle(
            //                     fontSize: 16,
            //                   ),
            //                 ),
            //                 const SizedBox(
            //                   height: 30,
            //                 ),
            //                 Row(
            //                   mainAxisAlignment: MainAxisAlignment.end,
            //                   children: [
            //                     TextButton(
            //                       onPressed: () {
            //                         Navigator.of(context).pop();
            //                       },
            //                       style: ButtonStyle(
            //                         backgroundColor:
            //                         WidgetStateColor.resolveWith(
            //                               (states) =>
            //                           AppColor.secondaryTextColor,
            //                         ),
            //                         foregroundColor:
            //                         WidgetStateColor.resolveWith(
            //                               (states) => const Color(0xFF707070),
            //                         ),
            //                         padding:
            //                         WidgetStateProperty.all<EdgeInsets>(
            //                           const EdgeInsets.symmetric(
            //                               horizontal: 20),
            //                         ),
            //                         shape: WidgetStateProperty.all<
            //                             RoundedRectangleBorder>(
            //                           RoundedRectangleBorder(
            //                             borderRadius:
            //                             BorderRadius.circular(3),
            //                           ),
            //                         ),
            //                       ),
            //                       child: const Text(
            //                         'Cancel',
            //                         style: TextStyle(
            //                           color: Colors.white,
            //                         ),
            //                       ),
            //                     ),
            //                     const SizedBox(
            //                       width: 20,
            //                     ),
            //                     TextButton(
            //                       onPressed: () async {
            //                         for (int i = 0;
            //                         i < selectedItems.length;
            //                         i++) {
            //                           int index = offlineTableData
            //                               .indexWhere((element) =>
            //                           element.timeStamp ==
            //                               selectedItems[i]);
            //
            //                           // Delete the selected data
            //                           final file = await _localFile(
            //                               timestamp: selectedItems[i]);
            //
            //                           await file.delete();
            //
            //                           offlineTableData.removeAt(index);
            //
            //                           setState(() {
            //                             offlineTableData = offlineTableData;
            //                           });
            //                         }
            //                         setState(() {
            //                           selectedItems = [];
            //                           // Update filtered data after bulk deletion
            //                           _applyDateFilter();
            //                         });
            //                         Navigator.of(context).pop();
            //                       },
            //                       style: ButtonStyle(
            //                         backgroundColor:
            //                         WidgetStateColor.resolveWith(
            //                               (states) => const Color(0xFFfa0d1c),
            //                         ),
            //                         foregroundColor:
            //                         WidgetStateColor.resolveWith(
            //                               (states) => Colors.white,
            //                         ),
            //                         padding:
            //                         WidgetStateProperty.all<EdgeInsets>(
            //                           const EdgeInsets.symmetric(
            //                               horizontal: 20),
            //                         ),
            //                         shape: WidgetStateProperty.all<
            //                             RoundedRectangleBorder>(
            //                           RoundedRectangleBorder(
            //                             borderRadius:
            //                             BorderRadius.circular(3),
            //                           ),
            //                         ),
            //                       ),
            //                       child: const Text(
            //                         'Delete',
            //                         style: TextStyle(
            //                           color: Colors.white,
            //                         ),
            //                       ),
            //                     ),
            //                   ],
            //                 ),
            //               ],
            //             ),
            //           ),
            //         );
            //       },
            //       style: ButtonStyle(
            //         backgroundColor: WidgetStateColor.resolveWith(
            //               (states) => AppColor.buttonColor,
            //         ),
            //         foregroundColor: WidgetStateColor.resolveWith(
            //               (states) => Colors.white,
            //         ),
            //         padding: WidgetStateProperty.all<EdgeInsets>(
            //           const EdgeInsets.symmetric(horizontal: 15),
            //         ),
            //         shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            //           RoundedRectangleBorder(
            //             borderRadius: BorderRadius.circular(5),
            //           ),
            //         ),
            //         side: WidgetStateProperty.all<BorderSide>(
            //           const BorderSide(
            //             color: AppColor.buttonColor,
            //           ),
            //         ),
            //       ),
            //       child: const Text('Bulk Delete'),
            //     ),
            //   ),
            // ),
            Container(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 20, top: 20),
                    child: Text(
                      'OFFLINE DATA',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowHeight: 70,
                      dividerThickness: 0,
                      dataRowMinHeight: 56,
                      dataRowMaxHeight: 70,
                      headingRowColor: WidgetStateProperty.resolveWith(
                            (states) => const Color(0xFFefeef7),
                      ),
                      checkboxHorizontalMargin: 20,
                      showCheckboxColumn: false,
                      border: const TableBorder(
                        horizontalInside:
                        BorderSide(color: AppColor.colorGray1),
                      ),
                      columns: [
                        const DataColumn(
                          label: SizedBox(
                            width: 120,
                            child: Text(
                              'Reading Name',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const DataColumn(
                          label: Text(
                            'Date',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const DataColumn(
                          label: SizedBox(
                            width: 40,
                            child: Text(
                              'Axis',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const DataColumn(
                            label: Text(
                              'Actions',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            )),
                      ],
                      rows: List<DataRow>.generate(
                        filteredTableData.length,
                            (index) {
                          DateTime dateTime =
                          DateTime.fromMillisecondsSinceEpoch(
                              (filteredTableData[index].timeStamp) * 1000);

                          DateTime localDateTime = dateTime.toLocal();

                          // Format the DateTime to 12-hour format
                          String formattedDateTime =
                          DateFormat('yyyy-MM-dd hh:mm:ss a')
                              .format(localDateTime);

                          return DataRow(
                            selected: selectedItems
                                .contains(filteredTableData[index].timeStamp),
                            onSelectChanged: (isSelected) {
                              if (isSelected != null && isSelected) {
                                setState(() {
                                  selectedItems
                                      .add(filteredTableData[index].timeStamp);
                                });
                              } else {
                                setState(() {
                                  selectedItems.remove(
                                      filteredTableData[index].timeStamp);
                                });
                              }
                            },
                            cells: [
                              DataCell(
                                SizedBox(
                                  width: 120,
                                  child: Text(
                                    filteredTableData[index].readingName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 100,
                                  child: Text(
                                    formattedDateTime,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    filteredTableData[index].axisData.axis,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        _showFftModal(
                                          context: context,
                                          timestamp: filteredTableData[index]
                                              .timeStamp,
                                        );
                                      },
                                      child: const Icon(
                                        Icons.remove_red_eye_outlined,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 12,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _showDeleteModal(
                                          context: context,
                                          timestamp: filteredTableData[index]
                                              .timeStamp,
                                        );
                                      },
                                      child: const Icon(
                                        Icons.delete,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    GestureDetector(
                                      onTap: () {
                                        _showShareFormatDialog(filteredTableData[index].timeStamp);
                                      },
                                      child: const Icon(
                                        Icons.share,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFftModal({
    required BuildContext context,
    required int timestamp,
  }) async {
    context.showModal(
          (context) => ViewFft(
        timeStamp: timestamp,
        isLocal: true,
      ),
    );
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _localFile({required timestamp}) async {
    final path = await _localPath;
    return File('$path/$timestamp.json');
  }

  void _deleteAllFilesForTimestamp(int timestamp) async {
    final path = await _localPath;
    final dir = Directory(path);
    final files = dir.listSync();
    for (var file in files) {
      if (file is File && file.path.contains('$timestamp')) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }
  }

  void _showDeleteModal({
    required BuildContext context,
    required int timestamp,
  }) async {
    int index = offlineTableData
        .indexWhere((element) => element.timeStamp == timestamp);
    if (!context.mounted) return;
    context.showModal(
          (context) => AppModal(
        title: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Confirm Deletion',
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
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Are you sure you want to delete?',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateColor.resolveWith(
                          (states) => AppColor.secondaryTextColor,
                    ),
                    foregroundColor: WidgetStateColor.resolveWith(
                          (states) => const Color(0xFF707070),
                    ),
                    padding: WidgetStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(
                  width: 20,
                ),
                TextButton(
                  onPressed: () async {
                    _deleteAllFilesForTimestamp(timestamp);
                    offlineTableData.removeAt(index);
                    setState(() {
                      offlineTableData = offlineTableData;
                      // Update filtered data after deletion
                      _applyDateFilter();
                    });
                    Navigator.of(context).pop();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateColor.resolveWith(
                          (states) => const Color(0xFFfa0d1c),
                    ),
                    foregroundColor: WidgetStateColor.resolveWith(
                          (states) => Colors.white,
                    ),
                    padding: WidgetStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  child: const Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
