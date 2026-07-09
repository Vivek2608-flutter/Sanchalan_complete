import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/InfractionModel/InfractionDetailsModel.dart';
import '../../../../services/api_service.dart';
import '../../../../services/globalImageEditorplus.dart';
import '../../../../services/globalImageEditorplusNew.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Infraction_Activity/InfractionActivityViewModel.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Infraction_Activity/InfractionDetailsViewModel.dart';
import '../../../../widgets/multicolor_loader.dart';

class InfractionActivityDetails extends StatefulWidget {
  final String vehicleNumber;

  InfractionActivityDetails({Key? key, required this.vehicleNumber})
      : super(key: key);

  @override
  _InfractionActivityDetailsState createState() =>
      _InfractionActivityDetailsState();
}

class _InfractionActivityDetailsState extends State<InfractionActivityDetails> {
  String? selectedDriver;
  List<DutyDetail> dutyList = [];
  Map<int, DateTime> dutyTimes = {};
  DutyDetail? selectedDuty;
//==========select time add============
  DateTime? selectedTime; // 🔽 ADDED
  int? selectedOption = 1;

  bool isToday(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      selectedDate = date;

      if (!isToday(date)) {
        // Back date → reset sab
        selectedOption = null;
        selectedTime = null;
      } else {
        // Today → radio hide aur current time show
        selectedOption = null;
        selectedTime = DateTime.now();
      }
    });
  }

  DateTime? selectedDate;
  int? project;
  bool showIncidentList = false;
  List<dynamic> selectedIncidents = [];
  Map<String, List<String>> incidentImages = {};
  Map<String, String> incidentRemarks = {};
  Map<String, String> incidentTimes = {};
  bool isSubmitting = false;

  TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  final FocusNode searchFocusNode = FocusNode();
  final TextEditingController _remarksController = TextEditingController();
  FocusNode _remarksFocusNode = FocusNode();
  String remarks = "";

  ///new running code

  Map<String, bool> isImageProcessing = {};
  Map<String, String> incidentPaths = {};

  @override
  void initState() {
    super.initState();
    selectedTime = DateTime.now();
  }

  @override
  void dispose() {
    _remarksController.dispose();
    _remarksFocusNode.dispose();
    super.dispose();
  }
  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();

    final allowedDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 3));

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: allowedDate, // Sirf last 3 days select honge
      lastDate: now,
    );

    if (pickedDate == null) return;

    _onDateChanged(pickedDate);

    setState(() {
      dutyList = [];
      selectedDuty = null;
      showIncidentList = false;
    });

    String formattedDate =
    DateFormat("yyyy-MM-dd").format(selectedDate!);

    final viewModel =
    Provider.of<InfractionDetailsViewModel>(
      context,
      listen: false,
    );

    await viewModel.fetchInfractionDetails(
      widget.vehicleNumber,
      formattedDate,
    );

    if (viewModel.infractionDetails?.depotDetail != null) {
      setState(() {
        project =
            viewModel.infractionDetails!.depotDetail!.project;
      });
    }

    setState(() {
      dutyList =
          viewModel.infractionDetails?.dutyDetail ?? [];
    });
  }

  /// ---------------- Manual Time Picker UI ----------------
  Widget _buildManualTimePicker(String incidentKey) {
    final bool isCurrentDate = isToday(selectedDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle("Manual Time"),
        StatefulBuilder(builder: (context, setState) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.access_time, color: Color(0xFF00559D)),
              title: Text(
                selectedTime == null
                    ? "Select Time"
                    : DateFormat("hh:mm a").format(selectedTime!),
              ),
              onTap: (!isCurrentDate && selectedDate != null)
                  ? () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: selectedTime != null
                      ? TimeOfDay.fromDateTime(selectedTime!)
                      : TimeOfDay.now(),
                );
                if (picked != null) {
                  print("JyotiTest");
                  final DateTime newTime = DateTime(
                    selectedDate!.year,
                    selectedDate!.month,
                    selectedDate!.day,
                    picked.hour,
                    picked.minute,
                  );
                  setState(() {
                    selectedTime = newTime;
                    incidentTimes[incidentKey] =
                        DateFormat("yyyy-MM-dd HH:mm:ss").format(newTime);
                  });
                }
              }
                  : null,
            ),
          );
        }),
      ],
    );
  }

//================= Radio date ager back hoga to show hoga today date hoga to hide ho jayega====================
  Widget _buildRadioRow() {
    // Hide for today, show only for past dates
    if (selectedDate == null || isToday(selectedDate)) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle("Time Selection For Backdate Infraction"),
        SizedBox(height: SizeConfig.adaptiveHeight(6.0)),
        Row(
          children: [
            Expanded(
              child: RadioListTile<int>(
                title: const Text('Same Time For All Points'),
                value: 1,
                groupValue: selectedOption,
                onChanged: (value) {
                  setState(() {
                    selectedOption = value;
                    selectedTime = null; // radio change → time clear
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            Expanded(
              child: RadioListTile<int>(
                title: const Text('Different Time'),
                value: 2,
                groupValue: selectedOption,
                onChanged: (value) {
                  setState(() {
                    dutyTimes.clear();
                    selectedOption = value;
                    selectedTime = null;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showBottomSheet(Map<String, dynamic> incident) {
    final incidentKey = incident["incident"];
    final remarksController =
    TextEditingController(text: incidentRemarks[incidentKey] ?? "");

    // Today: current time save karo
    if (isToday(selectedDate)) {
      final now = DateTime.now();
      incidentTimes[incidentKey] =
          DateFormat("yyyy-MM-dd HH:mm:ss").format(now);
      selectedTime = now;
    }

    // Same time mode: sirf tab apply karo jab user ne
    // manually time pick kiya ho (selectedTime != null)
    // aur ye incident ka time pehle se set NAHI hai
    if (!isToday(selectedDate) &&
        selectedOption == 1 &&
        selectedTime != null &&
        incidentTimes[incidentKey] == null) {
      // ← ye check add karo
      incidentTimes[incidentKey] =
          DateFormat("yyyy-MM-dd HH:mm:ss").format(selectedTime!);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: SizeConfig.adaptiveHeight(16.0),
                right: SizeConfig.adaptiveHeight(16.0),
                top: SizeConfig.adaptiveHeight(16.0),
                bottom: MediaQuery.of(context).viewInsets.bottom +
                    SizeConfig.adaptiveHeight(16.0),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Add Evidence Image",
                        style: TextStyle(
                            fontSize: SizeConfig.adaptiveFontSize(18.0),
                            fontWeight: FontWeight.bold,
                            color: Colors.teal)),
                    SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                    Text(incidentKey,
                        style: TextStyle(
                            fontSize: SizeConfig.adaptiveFontSize(16.0),
                            fontWeight: FontWeight.bold)),
                    SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                    if (incidentImages[incidentKey]?.isNotEmpty ?? false)
                      SizedBox(
                        height: SizeConfig.adaptiveHeight(120.0),
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: incidentImages[incidentKey]?.length ?? 0,
                          itemBuilder: (context, index) {
                            final imageId = incidentImages[incidentKey]![index];

                            return Stack(
                              alignment: Alignment.topRight,
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(
                                      SizeConfig.adaptiveHeight(5.0)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                        SizeConfig.adaptiveRadius(8.0)),
                                    child: Image.file(
                                      File(incidentPaths[imageId]!),
                                      key: ValueKey(imageId),
                                      width: SizeConfig.adaptiveWidth(100.0),
                                      height: SizeConfig.adaptiveHeight(100.0),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: SizeConfig.adaptiveWidth(0.0),
                                  top: SizeConfig.adaptiveHeight(0.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        incidentImages[incidentKey]
                                            ?.removeAt(index);
                                        incidentPaths.remove(imageId);
                                      });
                                    },
                                    child: CircleAvatar(
                                      radius: SizeConfig.adaptiveRadius(12.0),
                                      backgroundColor: Colors.red,
                                      child: Icon(Icons.close,
                                          size:
                                          SizeConfig.adaptiveFontSize(14.0),
                                          color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                    ElevatedButton.icon(
                      onPressed: () async {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) =>
                          const Center(child: CircularProgressIndicator()),
                        );

                        final result = await GlobalImageEditorPlusNew
                            .pickAndEditImageAsync(context);

                        if (mounted) Navigator.of(context).pop();

                        if (result != null && mounted) {
                          final String tempId =
                          DateTime.now().millisecondsSinceEpoch.toString();
                          final String imagePath =
                          result['path']; // ✅ This should never be null

                          setModalState(() {
                            incidentImages
                                .putIfAbsent(incidentKey, () => [])
                                .add(tempId);

                            incidentPaths[tempId] = imagePath;
                          });
                        }
                      },
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text("Add Image"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                    TextField(
                      controller: remarksController,
                      decoration: const InputDecoration(
                        labelText: "Add Remarks (Optional)",
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      onChanged: (value) {
                        setModalState(() {
                          incidentRemarks[incidentKey] = value;
                        });
                      },
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                    _buildManualTimePicker(incidentKey),
                    SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setModalState(() {
                            incidentRemarks[incidentKey] =
                                remarksController.text;
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00559D),
                          foregroundColor: Colors.white,
                        ),
                        child: Text("Submit",
                            style: TextStyle(
                                fontSize: SizeConfig.adaptiveFontSize(16.0))),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      if (mounted) {
        final hasImages = incidentImages[incidentKey]?.isNotEmpty ?? false;
        final hasRemarks =
            (incidentRemarks[incidentKey] ?? "").trim().isNotEmpty;

        setState(() {
          incident["selected"] = true;

          if (!selectedIncidents.contains(incidentKey)) {
            selectedIncidents.add(incidentKey);
          }
        });
        print("Selected Incidents after bottom sheet: $selectedIncidents");
      }
    });
  }

  void openBottomSheetWithData(
      BuildContext context,
      List<dynamic> infractionDetails,
      String incidentPoint,
      Map<String, dynamic> incident) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.red, size: SizeConfig.adaptiveIconSize(28)),
                  SizedBox(width: SizeConfig.adaptiveWidth(10)),
                  Text(
                    'Are You Sure?',
                    style: TextStyle(
                        fontSize: SizeConfig.adaptiveFontSize(22),
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(10)),
              Text(
                'An infraction for the same point is still open on the following dates:',
                style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0)),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(20)),
              Container(
                padding: EdgeInsets.symmetric(
                    vertical: SizeConfig.adaptiveHeight(8.0)),
                color: Colors.grey[300],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                        child: Center(
                            child: Text('Date',
                                style:
                                TextStyle(fontWeight: FontWeight.bold)))),
                    VerticalDivider(
                        width: SizeConfig.adaptiveWidth(1),
                        color: Colors.black),
                    Expanded(
                        child: Center(
                            child: Text('Remarks',
                                style:
                                TextStyle(fontWeight: FontWeight.bold)))),
                    VerticalDivider(
                        width: SizeConfig.adaptiveWidth(1),
                        color: Colors.black),
                    Expanded(
                        child: Center(
                            child: Text('Status',
                                style:
                                TextStyle(fontWeight: FontWeight.bold)))),
                  ],
                ),
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.4,
                child: SingleChildScrollView(
                  child: Column(
                    children: infractionDetails.map((detail) {
                      return Container(
                        padding: EdgeInsets.symmetric(
                            vertical: SizeConfig.adaptiveHeight(12.0)),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey[300]!),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                                child: Center(
                                    child: Text(detail['date'] ?? 'N/A'))),
                            VerticalDivider(
                                width: SizeConfig.adaptiveWidth(1),
                                color: Colors.black),
                            Expanded(
                                child: Center(
                                    child: Text(detail['remark'] ?? 'N/A'))),
                            VerticalDivider(
                                width: SizeConfig.adaptiveWidth(1),
                                color: Colors.black),
                            Expanded(
                                child: Center(
                                    child: Text(detail['status'] ?? 'N/A'))),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(20)),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(
                            context); // Close confirmation bottom sheet
                        setState(() {
                          incident["selected"] = true;
                          incident["confirmed"] = true; // Mark as confirmed
                          if (!selectedIncidents
                              .contains(incident["incident"])) {
                            selectedIncidents.add(incident["incident"]);
                          }
                        });
                        Future.delayed(Duration(milliseconds: 300), () {
                          _showBottomSheet(
                              incident); // Open the next bottom sheet
                        });
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: Text('Yes'),
                    ),
                  ),
                  SizedBox(width: SizeConfig.adaptiveWidth(10)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the bottom sheet
                        Future.delayed(Duration(milliseconds: 300), () {
                          if (mounted) {
                            setState(() {
                              incident["selected"] =
                              false; // Reset checkbox state
                              selectedIncidents.remove(
                                  incidentPoint); // Ensure incident is removed
                            });
                          }
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: Text('No'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      if (mounted && !incident["confirmed"]) {
        // Only uncheck if not confirmed
        setState(() {
          incident["selected"] = false;
          selectedIncidents.remove(incident["incident"]);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final viewModel = Provider.of<InfractionDetailsViewModel>(context);
    return Scaffold(
      appBar: CommonAppBar(
        title: "Infraction Details",
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(SizeConfig.adaptiveHeight(12.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitle("Vehicle Number"),
                  _buildFullWidthCard(widget.vehicleNumber),
                  SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                  Row(
                    children: [
                      Expanded(child: _buildTitle("Select Operation Date")),
                      SizedBox(width: SizeConfig.adaptiveWidth(10.0)),
                      Expanded(child: _buildTitle("Select Duty")),
                    ],
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                  Row(
                    children: [
                      Expanded(child: _buildDatePickerCard()),
                      SizedBox(width: SizeConfig.adaptiveWidth(10.0)),
                      Expanded(child: _buildDropdownCard(viewModel)),
                    ],
                  ),
                  //======================== Radio buttton in row=======================
                  _buildRadioRow(),
                  SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                  _buildSearchField(),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    searchQuery = "";
                    searchController.clear();
                    searchFocusNode.unfocus();

                    selectedIncidents.clear();
                    incidentImages.clear();
                    incidentPaths.clear();
                    incidentRemarks.clear();
                    incidentTimes.clear();
                    _remarksController.clear();
                  });

                  await viewModel.fetchInfractionDetails(
                    widget.vehicleNumber,
                    DateFormat("yyyy-MM-dd")
                        .format(selectedDate ?? DateTime.now()),
                  );
                },
                child: ListView(
                  physics: AlwaysScrollableScrollPhysics(),
                  padding: SizeConfig.adaptivePadding(12.0),
                  children: [
                    if (showIncidentList) _buildTitle("Incident Points"),
                    if (showIncidentList)
                      _buildIncidentList(viewModel.incidentPoints),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: SizeConfig.adaptivePadding(12.0),
        child: ElevatedButton(
          onPressed: isSubmitting
              ? null
              : () async {
            setState(() {
              isSubmitting = true;
            });

            try {
              final prefs = await SharedPreferences.getInstance();
              String? token = prefs.getString('authToken');

              if (token == null || token.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          "Authentication failed. Please log in again.")),
                );
                return;
              }

              if (selectedDuty == null ||
                  selectedDate == null ||
                  widget.vehicleNumber.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                      Text("Please select date, duty, and vehicle.")),
                );
                return;
              }

              // ✅ FIX: "Null check operator used on a null value" bug.
              // Back-dated entry me "Same Time For All Points" select
              final bool isBackDatedEntry = !isToday(selectedDate);

              if (isBackDatedEntry && selectedOption == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          "Please select 'Same Time For All Points' or 'Different Time' option.")),
                );
                return;
              }

              if (isBackDatedEntry &&
                  selectedOption == 1 &&
                  selectedTime == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          "Please select the time (tap on the time field inside any incident's Add Evidence screen).")),
                );
                return;
              }

              if (isBackDatedEntry && selectedOption == 2) {
                final bool hasMissingTime = selectedIncidents.any(
                        (incident) => incidentTimes[incident] == null);
                if (hasMissingTime) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            "Please select time for all selected incidents.")),
                  );
                  return;
                }
              }

              String remarks = _remarksController.text.trim();

              // ✅ Extra safety net: agar upar ke checks ke baad bhi
              // kisi wajah se selectedTime null ho (defensive), to
              // crash ki jagah DateTime.now() fallback use karo —
              // lekin normal flow me ab yahan tak null nahi pohochega.
              final DateTime safeSelectedTime =
                  selectedTime ?? DateTime.now();

              // Combine selected date & time
              final combinedDateTime = DateTime(
                selectedDate!.year,
                selectedDate!.month,
                selectedDate!.day,
                safeSelectedTime.hour,
                safeSelectedTime.minute,
                safeSelectedTime.second,
              );
              // Build requestBody
              Map<String, dynamic> requestBody = {
                "date": DateFormat("yyyy-MM-dd").format(selectedDate!),
                "vehicle": widget.vehicleNumber,
                "duty_id": selectedDuty?.dutyId ?? "",
                "driver": selectedDuty?.DriverCode ?? "",
                "remark": remarks.isEmpty ? null : remarks,
                "points_actual_added_time":
                DateFormat("yyyy-MM-dd HH:mm:ss")
                    .format(combinedDateTime), // date + time
              };

              List<String> infractionSnos = [];
              List<MapEntry<String, File>> files = [];
              Set<String> attachedImages = {};

              for (String incident in selectedIncidents) {
                final matchingIncident = viewModel.incidentPoints.values
                    .expand((list) => list)
                    .firstWhere((inc) => inc["incident"] == incident,
                    orElse: () => null);

                if (matchingIncident == null) continue;

                int sno = matchingIncident["sno"];
                infractionSnos.add(sno.toString());

                requestBody["penalty_$sno"] = matchingIncident["penalty"];
                requestBody["points_remark_$sno"] =
                    incidentRemarks[incident] ?? "";
                requestBody["penalty_amount_$sno"] =
                    matchingIncident["penalty_amount"].toString();
                requestBody["points_actual_added_time_$sno"] =
                    incidentTimes[incident] ??
                        DateFormat("yyyy-MM-dd HH:mm:ss")
                            .format(combinedDateTime);

                print("JyotiTest :  ${selectedTime} $incident check");
                print("JyotiTest :  ${incidentTimes[incident]} $incident check");

                String? imageId =
                (incidentImages[incident]?.isNotEmpty ?? false)
                    ? incidentImages[incident]!.first
                    : null;

                if (imageId != null) {
                  String? imagePath = incidentPaths[imageId];

                  if ((incidentImages[incident]?.isNotEmpty ?? false)) {
                    final imageId =
                        incidentImages[incident]!.first; // Get image ID
                    final imagePath =
                    incidentPaths[imageId]; // Get path from ID

                    if (imagePath != null &&
                        !attachedImages.contains(imagePath)) {
                      attachedImages.add(imagePath);
                      final imageFile = File(imagePath);
                      if (await imageFile.exists()) {
                        files.add(
                            MapEntry("point_picture_$sno", imageFile));
                      }
                    } else {
                      print(
                          "⚠️ Image path is null for imageId: $imageId");
                    }
                  }
                }
              }

              if (infractionSnos.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("No infractions selected!")),
                );
                return;
              }

              requestBody["infractionPoints[]"] = infractionSnos;

              print("Final Request Body: $requestBody");
              print("Images: ${files.map((f) => f.value.path).toList()}");

              final apiService = ApiService();
              await apiService.sendMultipartDataWithFiles(
                endpoint: "infraction.php",
                token: token,
                requestBody: requestBody,
                files: files,
                onSuccess: (data) async {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        data["message"] ??
                            "Infraction submitted successfully!",
                      ),
                    ),
                  );

                  // Clear previous selections
                  selectedIncidents.clear();
                  incidentImages.clear();
                  incidentPaths.clear();
                  incidentRemarks.clear();
                  incidentTimes.clear();
                  _remarksController.clear();

                  await viewModel.fetchInfractionDetails(
                    widget.vehicleNumber,
                    DateFormat("yyyy-MM-dd").format(selectedDate!),
                  );

                  setState(() {});

                  String currentDate =
                  DateTime.now().toIso8601String().split('T')[0];

                  await Provider.of<InfractionActivityViewModel>(
                    context,
                    listen: false,
                  ).fetchInfractionData(
                    date: currentDate,
                  );

                  Navigator.pop(context, {
                    'success': true,
                    'date': DateFormat("yyyy-MM-dd").format(selectedDate!),
                  });
                },
                onError: (error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error)),
                  );
                },
              );
            } catch (e, stacktrace) {
              print("❌ Error: $e");
              print(stacktrace);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Error: $e")),
              );
            } finally {
              setState(() {
                isSubmitting = false;
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF00559D),
            foregroundColor: Colors.white,
            padding:
            EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16.0)),
            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(SizeConfig.adaptiveRadius(14.0)),
            ),
          ),
          child: isSubmitting
              ? MulticolorCircularLoader(
              size: 24, strokeWidth: 4.0) // 🔥 Always spinning smoothly
              : Text("Submit", style: TextStyle(fontSize: 18.0)),
        ),
      ),
    );
  }

  Widget _buildIncidentList(Map<String, List<dynamic>> incidentPoints) {
    if (project == null) return Container();

    int slNo = 1;
    // Filter incidents based on search query
    final filteredIncidents = incidentPoints.values
        .expand((points) => points)
        .where((incident) =>
        incident["incident"].toString().toLowerCase().contains(searchQuery))
        .toList();
    if (filteredIncidents.isEmpty) {
      return Center(
        child: Padding(
          padding: SizeConfig.adaptivePadding(20.0),
          child: Text("No incidents found"),
        ),
      );
    }
    if (project == 1) {
      return Column(
        children: [
          ...filteredIncidents.map((incident) {
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFF00559D),
                child: Text(
                  "${slNo++}",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: SizeConfig.adaptiveFontSize(18.0),
                  ),
                ),
              ),
              title: Text(
                "${incident["incident"]}",
                style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18)),
              ),
              trailing: Checkbox(
                value: incident["selected"] ?? false,
                onChanged: (bool? value) async {
                  setState(() {
                    incident["selected"] = value ?? false;
                    if (value == true) {
                      selectedIncidents.add(incident["incident"]);
                    } else {
                      selectedIncidents.remove(incident["incident"]);
                    }
                  });
                  //==================== debug mood===========
                  print("Selected Incidents: $selectedIncidents");

                  if (value == true) {
                    try {
                      final int? incidentSno = incident["sno"] is int
                          ? incident["sno"]
                          : int.tryParse(incident["sno"].toString());

                      if (incidentSno != null) {
                        final infractionDetails =
                        await Provider.of<InfractionDetailsViewModel>(
                          context,
                          listen: false,
                        ).onCheckboxClicked(widget.vehicleNumber, incidentSno);

                        if (infractionDetails != null &&
                            infractionDetails.isNotEmpty) {
                          openBottomSheetWithData(context, infractionDetails,
                              incident["incident"], incident);
                        } else {
                          _showBottomSheet(incident);
                        }
                      } else {
                        print('🚨 Invalid incident sno: ${incident["sno"]}');
                      }
                    } catch (e) {
                      print('🚨 Error: $e');
                      _showBottomSheet(incident["incident"]);
                    }
                  }
                },
              ),
            );
          }).toList(),

          // Add remarks field below the incidents list (like Project 2)
          Padding(
            padding: SizeConfig.adaptivePadding(20.0),
            child: TextField(
              controller: _remarksController,
              focusNode: _remarksFocusNode,
              maxLines: 4,
              minLines: 1,
              decoration: InputDecoration(
                labelText: "Add Remarks",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  remarks = value;
                });
              },
            ),
          ),
        ],
      );
    }

    if ((project ?? 0) >= 2) {
      final filteredIncidents =
      incidentPoints.map((category, points) => MapEntry(
        category,
        points
            .where((incident) => incident["incident"]
            .toString()
            .toLowerCase()
            .contains(searchQuery))
            .map((incident) => {
          "sno": incident["sno"],
          "point": incident["point"],
          "incident": incident["incident"],
          "selected":
          selectedIncidents.contains(incident["incident"]),
        })
            .toList()
          ..sort((a, b) => a["point"].compareTo(b["point"])),
      ));

      if (filteredIncidents.values.every((list) => list.isEmpty)) {
        return Center(
          child: Padding(
            padding: SizeConfig.adaptivePadding(20.0),
            child: Text("No incidents found"),
          ),
        );
      }

      return SingleChildScrollView(
        child: Column(
          children: [
            ...filteredIncidents.entries.map((entry) {
              return Card(
                margin: SizeConfig.adaptivePadding(10.0),
                child: ExpansionTile(
                  initiallyExpanded: true,
                  title: Center(
                    child: Text(
                      "Category: ${entry.key}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: SizeConfig.adaptiveFontSize(20.0),
                      ),
                    ),
                  ),
                  children: entry.value
                      .map((incident) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(0xFF00559D),
                      child: Text(
                        "${incident["point"]}",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: SizeConfig.adaptiveFontSize(18.0),
                        ),
                      ),
                    ),
                    title: Text(
                      "${incident["incident"]}",
                      style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(18)),
                    ),
                    trailing: Checkbox(
                      value: incident["selected"],
                      onChanged: (bool? value) async {
                        setState(() {
                          if (value == true) {
                            selectedIncidents.add(incident["incident"]);
                          } else {
                            selectedIncidents
                                .remove(incident["incident"]);
                          }
                        });

                        if (value == true) {
                          try {
                            final int? incidentSno =
                            incident["sno"] is int
                                ? incident["sno"]
                                : int.tryParse(
                                incident["sno"].toString());

                            if (incidentSno != null) {
                              final infractionDetails = await Provider
                                  .of<InfractionDetailsViewModel>(
                                  context,
                                  listen: false)
                                  .onCheckboxClicked(
                                  widget.vehicleNumber,
                                  incidentSno);

                              if (infractionDetails != null &&
                                  infractionDetails.isNotEmpty) {
                                openBottomSheetWithData(
                                    context,
                                    infractionDetails,
                                    incident["incident"],
                                    incident);
                              } else {
                                _showBottomSheet(incident);
                              }
                            } else {
                              print(
                                  '🚨 Invalid incident sno: ${incident["sno"]}');
                            }
                          } catch (e) {
                            print('🚨 Error: $e');
                            _showBottomSheet(incident);
                          }
                        }
                      },
                    ),
                  ))
                      .toList(),
                ),
              );
            }).toList(),
            Padding(
              padding: SizeConfig.adaptivePadding(20.0),
              child: TextField(
                controller: _remarksController,
                focusNode: _remarksFocusNode,
                maxLines: 4,
                minLines: 1,
                decoration: InputDecoration(
                  labelText: "Add Remarks",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    remarks = value;
                  });
                },
              ),
            ),
          ],
        ),
      );
    }

    return Container();
  }

  Widget _buildSearchField() {
    return Padding(
      padding: SizeConfig.adaptivePadding(8.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(SizeConfig.adaptiveRadius(8.0))),
        child: TextField(
          controller: searchController,
          focusNode: searchFocusNode, //  Added focus node
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
                horizontal: SizeConfig.adaptiveWidth(12.0),
                vertical: SizeConfig.adaptiveHeight(14.0)),
            labelText: "Search Incident",
            prefixIcon: Icon(Icons.search, color: Color(0xFF00559D)),
            border: OutlineInputBorder(
              borderRadius:
              BorderRadius.circular(SizeConfig.adaptiveRadius(8.0)),
              borderSide: BorderSide.none, // Remove extra border inside Card
            ),
            filled: true,
            fillColor: Colors.white, // Matches the Card background
          ),
          onChanged: (value) {
            setState(() {
              searchQuery = value.toLowerCase();
            });
          },
        ),
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(6.0)),
      child: Text(
        title,
        style: TextStyle(
            fontSize: SizeConfig.adaptiveFontSize(16.0),
            fontWeight: FontWeight.bold,
            color: Colors.black54),
      ),
    );
  }

  Widget _buildFullWidthCard(String value) {
    return Row(
      children: [
        Expanded(
          child: Card(
            margin:
            EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
            child: Padding(
              padding: SizeConfig.adaptivePadding(16.0),
              child: Text(
                value,
                style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(18.0),
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerCard() {
    return Card(
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
      child: ListTile(
        leading: Icon(Icons.calendar_today, color: Color(0xFF00559D)),
        title: Text(
          selectedDate == null
              ? "Select Date"
              : DateFormat("yyyy-MM-dd").format(selectedDate!),
          style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0)),
        ),
        onTap: () => _selectDate(context),
      ),
    );
  }

  Widget _buildDropdownCard(InfractionDetailsViewModel viewModel) {
    final dutyList = viewModel.infractionDetails?.dutyDetail ?? [];

    return Card(
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.adaptiveWidth(8.0),
          vertical: SizeConfig.adaptiveHeight(6.0),
        ),
        child: DropdownButtonFormField<DutyDetail>(
          value: dutyList.contains(selectedDuty) ? selectedDuty : null,
          hint: Text("Select Duty"),
          onChanged: (DutyDetail? newValue) {
            setState(() {
              selectedDuty = newValue;
              showIncidentList = true;

              selectedIncidents.clear();
              incidentImages.clear();
              incidentPaths.clear();
              incidentRemarks.clear();
              incidentTimes.clear();

              // Restore previously selected time for this duty
              if (newValue != null && dutyTimes.containsKey(newValue.dutyId)) {
                selectedTime = dutyTimes[newValue.dutyId];
              } else {
                selectedTime = null;
              }
            });
          },
          items: dutyList.map((duty) {
            return DropdownMenuItem<DutyDetail>(
              value: duty,
              child: Text(duty.dutyName.isNotEmpty ? duty.dutyName : "N/A"),
            );
          }).toList(),
          decoration: InputDecoration(
            border: InputBorder.none,
            prefixIcon: Icon(Icons.work, color: Color(0xFF00559D)),
            hintText: "Select Duty",
          ),
          isExpanded: true,
        ),
      ),
    );
  }
}