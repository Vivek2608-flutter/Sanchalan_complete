import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Duties_Allotment_Model/DutiesAllotmentModel.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Duties_Allotment/DutiesAllotmentViewModel.dart';

class DutiesAllotmentDetailPage extends StatefulWidget {
  final Map<String, dynamic> dutyDetails;

  DutiesAllotmentDetailPage({Key? key, required this.dutyDetails}) : super(key: key);

  @override
  _DutiesAllotmentDetailPageState createState() => _DutiesAllotmentDetailPageState();
}

class _DutiesAllotmentDetailPageState extends State<DutiesAllotmentDetailPage> {
  String? selectedBus;
  String? selectedDriver;
  DriverModel? selectedDriverModel;
  String? selectedConductor;
  ConductorModel? selectedConductorModel;

  String? selectedEtm;
  EtmModel? selectedEtmModel;

  String? selectedMarshal;
  MarshalModel? selectedMarshalModel;



  TextEditingController remarkController = TextEditingController();



  late bool isEditable;
  // bool isBDCEditable = true;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();


    // Immediately assign initial values from the passed data:
    if (widget.dutyDetails['status'] == 'Alloted') {
      final bus = widget.dutyDetails['bus']?.toString() ?? "";
      final driverInfo = widget.dutyDetails['driver_info'];
      final conductorInfo = widget.dutyDetails['conductor_info'];

      selectedBus = bus;

      selectedDriver = driverInfo != null
          ? "${driverInfo['driver_name']} (${driverInfo['branch']}/${driverInfo['driver_depot_code']})"
          : null;

      selectedDriverModel = driverInfo != null
          ? DriverModel(
        driverId: driverInfo['driver_id'].toString(),
        driverCode: driverInfo['driver_code'] ?? "",
        driverDepotCode: driverInfo['driver_depot_code'] ?? "",
        driverName: driverInfo['driver_name'] ?? "",
        branch: driverInfo['branch'] ?? "",
      )
          : null;

      selectedConductor = conductorInfo != null
          ? "${conductorInfo['name']} (${conductorInfo['token_no']}/${conductorInfo['branch']})"
          : null;

      selectedConductorModel = conductorInfo != null
          ? ConductorModel(
        conductorId: conductorInfo['id'].toString(),
        conductorName: conductorInfo['name'] ?? "",
        conductorToken: conductorInfo['token_no'] ?? "",
        conductorType: conductorInfo['type'] ?? "",
        conductorbranch: conductorInfo['branch'] ?? "",
      )
          : null;

    }

    // Now do your async fetches after frame rendered:
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final viewModel = Provider.of<DutiesAllotmentViewModel>(context, listen: false);

      await viewModel.fetchData("duty");
      await Future.delayed(Duration(milliseconds: 500));
      await viewModel.fetchData("bdc");
      print(viewModel.busList);
      await Future.delayed(Duration(milliseconds: 500));
      await viewModel.fetchData("etm-marshal");
      print(viewModel.etmList);
      // await Future.delayed(Duration(milliseconds: 500));

      // Call setState to refresh UI after async fetch if needed
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final viewModel = Provider.of<DutiesAllotmentViewModel>(context);
    // viewModel.fetchData("bdc");

    bool isEditable = widget.dutyDetails['status'] != 'Alloted';
    bool isEtmMarshalEditable = widget.dutyDetails['status'] == 'Alloted';

    return Scaffold(
      appBar: AppBar(
        title: Text("Duties Allotment Details", style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(20))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: viewModel.isAnyLoading
            ? Center(child: CircularProgressIndicator()) // 🔄 Loading
            : viewModel.dutyList.isEmpty
            ? Center(child: Text("No duties assigned.")) // 🚫 No Data
            : RefreshIndicator(
          onRefresh: () async {
            await viewModel.fetchData("bdc");
          },
          child: ListView(
          padding: SizeConfig.adaptivePadding(12.0),

          children: [
            _buildDetailRow(
              "Duty Name", widget.dutyDetails['duty_name'] ?? "N/A",
              "Shift", widget.dutyDetails['shift'] ?? "N/A",
            ),
            _buildDetailRow(
              "Kilometers", widget.dutyDetails['km']?.toString() ?? "N/A",
              "Status", widget.dutyDetails['status'] ?? "N/A",
            ),
            _buildTitle("Select Bus",isMandatory: true),
              _buildSearchableField(
                context,
                "Select Bus",
                viewModel.busList.map((bus) => bus.registration ?? "N/A").toList(),
                selectedBus,
                    (value) => setState(() => selectedBus = value),
                isEnabled: isEditable,
              ),


            _buildTitle("Select Driver",isMandatory: true),
            _buildSearchableField(
              context,
              "Select Driver",
              viewModel.driverList
                  .map((driver) => "${driver.driverName} (${driver.branch}/${driver.driverDepotCode})")
                  .toList(),
              selectedDriver,
                  (value) {
                setState(() {
                  selectedDriver = value;
                  selectedDriverModel = viewModel.driverList.firstWhere(
                        (driver) => "${driver.driverName} (${driver.branch}/${driver.driverDepotCode})" == value,
                    orElse: () => DriverModel(driverId: "", driverCode: "", driverDepotCode: "", driverName: "", branch: ""),

                  );

                });

              },
              isEnabled: isEditable,
            ),

            _buildTitle("Select Conductor", isMandatory: true),
            _buildSearchableField(
              context,
              "Select Conductor",
              viewModel.conductorList
                  .map((conductor) => "${conductor.conductorName} (${conductor.conductorToken}/${conductor.conductorbranch})")
                  .toList(),
              selectedConductor,
                  (value) {
                setState(() {
                  selectedConductor = value;

                  selectedConductorModel = viewModel.conductorList.firstWhere(
                        (conductor) => "${conductor.conductorName} (${conductor.conductorToken}/${conductor.conductorbranch})" == value,
                    orElse: () => ConductorModel(conductorId: "", conductorName: "", conductorToken: "", conductorType: "", conductorbranch: ""),
                  );

                });
              },
              isEnabled: isEditable,
            ),

            if (widget.dutyDetails['status'] == 'Alloted') ...[
              _buildTitle("Select Marshal", isMandatory: true),
              _buildSearchableField(
                context,
                "Select Marshal",
                viewModel.marshalList
                    .map((marshal) => "${marshal.name} (${marshal.tokenNo})")
                    .toList(),
                selectedMarshal,
                    (value) {
                  setState(() {
                    selectedMarshal = value;
                    selectedMarshalModel = viewModel.marshalList.firstWhere(
                          (marshal) => "${marshal.name} (${marshal.tokenNo})" == value,
                      orElse: () => MarshalModel(id: "", tokenNo: "", name: ""),
                    );
                  });
                },
                isEnabled: isEtmMarshalEditable,
              ),

              _buildTitle("Select ETM", isMandatory: true),
              _buildSearchableField(
                context,
                "Select ETM",
                viewModel.etmList.map((etm) => etm.deviceSerialNo).toList(),
                selectedEtm,
                    (value) {
                  setState(() {
                    selectedEtm = value;
                    selectedEtmModel = viewModel.etmList.firstWhere(
                          (etm) => etm.deviceSerialNo == value,
                      orElse: () => EtmModel(id: "", deviceSerialNo: "", status: "",deviceModel:"",
                          depotName:"", depotCode:"", mid:"", version:"", typeName:"", vendorName:"", updatedAt:""),
                    );
                  });
                },
                isEnabled: isEtmMarshalEditable,
              ),
            ],


          ],
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(8.0)),
          child: (widget.dutyDetails['status'] == 'Alloted')
            ?Row(
              children: [
                if (selectedEtm != null && selectedEtm!.isNotEmpty) ...[

                  Expanded(
                    child: ElevatedButton(
                      onPressed: isUploading
                          ? null
                          : () async {
                        final dutyId = widget.dutyDetails['duty_id']?.toString() ?? '';
                        final etm = selectedEtm ?? '';

                        if (dutyId.isEmpty || etm.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Duty ID or ETM is missing!")),
                          );
                          return;
                        }

                        setState(() => isUploading = true);

                        // Show loading dialog
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const Center(child: CircularProgressIndicator()),
                        );

                        final success = await viewModel.submitWaybill(
                          context: context,
                          dutyId: dutyId,
                          etmSerial: etm,
                        );

                        Navigator.of(context, rootNavigator: true).pop(); // Dismiss loading
                        setState(() => isUploading = false);

                        if (success) {
                          await viewModel.fetchData("duty", operationDate: DateTime.now().toIso8601String().split('T')[0]);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: SizeConfig.adaptiveHeight(14.0),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                        ),
                      ),
                      child: Text(
                        "Upload Waybill",
                        style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(16),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: SizeConfig.adaptiveWidth(8)),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final dutyId = widget.dutyDetails['duty_id']?.toString() ?? '';

                      if (dutyId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Duty ID is missing!')),
                        );
                        return;
                      }

                      // Show confirmation as a modern bottom sheet
                      final confirmed = await showModalBottomSheet<bool>(
                        context: context,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(20))),
                        ),
                        isScrollControlled: true,
                        builder: (ctx) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(ctx).viewInsets.bottom + SizeConfig.adaptiveHeight(20),
                              top: SizeConfig.adaptiveHeight(20),
                              left: SizeConfig.adaptiveWidth(20),
                              right: SizeConfig.adaptiveWidth(20),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: SizeConfig.adaptiveWidth(40),
                                  height: SizeConfig.adaptiveHeight(4),
                                  margin: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(20)),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: SizeConfig.adaptiveHeight(48)),
                                SizedBox(height: SizeConfig.adaptiveHeight(12)),
                                Text(
                                  "Reset Allotment?",
                                  style: TextStyle(
                                    fontSize: SizeConfig.adaptiveFontSize(20),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                                Text(
                                  "Are you sure you want to reset this duty?\nBus, driver, and conductor will be cleared.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: SizeConfig.adaptiveFontSize(16),
                                    color: Colors.black54,
                                  ),
                                ),
                                SizedBox(height: SizeConfig.adaptiveHeight(24)),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => Navigator.of(ctx).pop(false),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.grey[300],
                                          foregroundColor: Colors.black87,
                                          padding: EdgeInsets.symmetric(
                                            vertical: SizeConfig.adaptiveHeight(14),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10)),
                                          ),
                                        ),
                                        child: Text("Cancel"),
                                      ),
                                    ),
                                    SizedBox(width: SizeConfig.adaptiveWidth(12)),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => Navigator.of(ctx).pop(true),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.orangeAccent,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                            vertical: SizeConfig.adaptiveHeight(14),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10)),
                                          ),
                                        ),
                                        child: Text("Reset"),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );

                      if (confirmed != true) return;

                      await viewModel.submitResetDuties(
                        context: context,
                        dutyId: dutyId,
                      );

                      await Future.delayed(const Duration(milliseconds: 200));
                      await viewModel.fetchData("duty", operationDate: DateTime.now().toIso8601String().split('T')[0]);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: SizeConfig.adaptiveHeight(14.0),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                      ),
                    ),
                    child: Text(
                      "Reset",
                      style: TextStyle(
                        fontSize: SizeConfig.adaptiveFontSize(18),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            )
            :Row(
            children: [
              // Allot Duty Button (50% width)
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final dutyId = widget.dutyDetails['duty_id']?.toString() ?? '';

                    if (dutyId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Duty ID is missing!')),
                      );
                      return;
                    }

                    await viewModel.submitDutiesAllotment(
                      context: context,
                      dutyId: dutyId,
                      bus: selectedBus ?? '',
                      // driver: selectedDriver ?? '',
                      driver: selectedDriverModel?.driverCode,
                      // conductor: selectedConductor ?? '',
                      conductor: selectedConductorModel?.conductorId,
                    );

                    await Future.delayed(const Duration(milliseconds: 200));
                    await viewModel.fetchData("duty", operationDate: DateTime.now().toIso8601String().split('T')[0]);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF00559D),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: SizeConfig.adaptiveHeight(12.0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                    ),
                  ),
                  child: Text(
                    "Allot Duty",
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Gap between buttons
              SizedBox(width: SizeConfig.adaptiveWidth(12.0)),


              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    String? selectedReason;

                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(SizeConfig.adaptiveRadius(20.0)),
                        ),
                      ),
                      builder: (context) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom,
                            top: SizeConfig.adaptiveHeight(20),
                            left: SizeConfig.adaptiveWidth(20),
                            right: SizeConfig.adaptiveWidth(20),
                          ),
                          child: StatefulBuilder(
                            builder: (context, setState) {
                              return SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Center(
                                      child: Container(
                                        width: SizeConfig.adaptiveWidth(40),
                                        height: 4,
                                        margin: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(20)),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "Heldup Duties",
                                      style: TextStyle(
                                        fontSize: SizeConfig.adaptiveFontSize(20),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: SizeConfig.adaptiveHeight(20)),
                                    DropdownButtonFormField<String>(
                                      value: selectedReason,
                                      items: [
                                        "Heldup due to bus not available",
                                        "Heldup due to driver not available",
                                        "Heldup due to conductor not available",
                                        "Other",
                                      ].map((reason) => DropdownMenuItem(
                                        value: reason,
                                        child: Text(reason),
                                      )).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedReason = value;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        labelText: "Select HeldUp reason",
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: SizeConfig.adaptiveHeight(14.0),
                                          horizontal: SizeConfig.adaptiveWidth(16.0),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: SizeConfig.adaptiveHeight(16)),
                                    TextFormField(
                                      controller: remarkController,
                                      maxLines: 3,
                                      decoration: InputDecoration(
                                        labelText: "Remark",
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: SizeConfig.adaptiveHeight(14.0),
                                          horizontal: SizeConfig.adaptiveWidth(16.0),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: SizeConfig.adaptiveHeight(24)),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () => Navigator.pop(context),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.grey[400],
                                              foregroundColor: Colors.black87,
                                              padding: EdgeInsets.symmetric(
                                                vertical: SizeConfig.adaptiveHeight(14.0),
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                                              ),
                                            ),
                                            child: Text("Cancel"),
                                          ),
                                        ),
                                        SizedBox(width: SizeConfig.adaptiveWidth(16)),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              final dutyId = widget.dutyDetails['duty_id']?.toString() ?? '';

                                              if (dutyId.isEmpty) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Duty ID is missing!')),
                                                );
                                                return;
                                              }

                                              if (selectedReason == null) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Please Select Held_up Reason.')),
                                                );
                                                return;
                                              }

                                              await viewModel.submitHeldupDuties(
                                                context: context,
                                                dutyId: dutyId,
                                                remarks: remarkController.text.trim(),
                                                reason: selectedReason!,
                                              );


                                              await Future.delayed(const Duration(milliseconds: 200));
                                              Navigator.of(context).pop(true);// This takes user back to Allotment screen
                                              await viewModel.fetchData("duty", operationDate: DateTime.now().toIso8601String().split('T')[0]);

                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.redAccent,
                                              foregroundColor: Colors.white,
                                              padding: EdgeInsets.symmetric(
                                                vertical: SizeConfig.adaptiveHeight(14.0),
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                                              ),
                                            ),
                                            child: Text("Held Up"),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: SizeConfig.adaptiveHeight(10)),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: SizeConfig.adaptiveHeight(12.0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                    ),
                  ),
                  // Button styling...
                  child: Text(
                    "Held Up",
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(String title, {bool isMandatory = false}) => Padding(
    padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8.0)),
    child: Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: SizeConfig.adaptiveFontSize(18.0),
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        if (isMandatory)
          Text(
            " *",
            style: TextStyle(
              fontSize: SizeConfig.adaptiveFontSize(18.0),
              color: Colors.red,
            ),
          ),
      ],
    ),
  );

  Widget _buildDetailRow(String label1, String value1, String label2, String value2) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label1, style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blueGrey,fontSize: SizeConfig.adaptiveFontSize(18.0))),
            SizedBox(
              height: SizeConfig.adaptiveHeight(50.0),
              child: Card(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12.0)),
                    child: Text(value1, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54,fontSize: SizeConfig.adaptiveFontSize(16.0)),),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      SizedBox(width: SizeConfig.adaptiveWidth(8.0)),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label2, style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blueGrey,fontSize: SizeConfig.adaptiveFontSize(18.0))),
            SizedBox(
              height: SizeConfig.adaptiveHeight(50.0),
              child: Card(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12.0)),
                    child: Text(value2,style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54,fontSize: SizeConfig.adaptiveFontSize(16.0)),),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  // Widget _buildSearchableField(
  //     BuildContext context,
  //     String label,
  //     List<String> items,
  //     String? selectedItem,
  //     Function(String?) onSelect,
  //     ) {
  //   return GestureDetector(
  //     onTap: () => _showSearchBottomSheet(context, label, items, onSelect),
  //     child: Card(
  //       child: Padding(
  //         padding: EdgeInsets.symmetric(
  //           horizontal: SizeConfig.adaptiveWidth(12.0),
  //           vertical: SizeConfig.adaptiveHeight(16.0),
  //         ),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Text(
  //               selectedItem ?? label,
  //               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.black54),
  //             ),
  //             Icon(Icons.arrow_drop_down, color: Colors.black54),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
  // Widget _buildSearchableField(
  //     BuildContext context,
  //     String label,
  //     List<String> items,
  //     String? selectedItem,
  //     Function(String?) onSelect,
  //     ) {
  //   return GestureDetector(
  //     onTap: () => _showSearchBottomSheet(context, label, items, onSelect),
  //     child: Card(
  //       child: Padding(
  //         padding: EdgeInsets.symmetric(
  //           horizontal: SizeConfig.adaptiveWidth(12.0),
  //           vertical: SizeConfig.adaptiveHeight(16.0),
  //         ),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             /// Wrap the text to avoid overflow
  //             Expanded(
  //               child: Text(
  //                 selectedItem ?? label,
  //                 style: TextStyle(
  //                   fontSize: SizeConfig.adaptiveFontSize(16.0),
  //                   color: Colors.black54,
  //                 ),
  //                 overflow: TextOverflow.ellipsis, // Prevent overflow
  //               ),
  //             ),
  //             Icon(Icons.arrow_drop_down, color: Colors.black54),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSearchableField(
      BuildContext context,
      String label,
      List<String> items,
      String? selectedItem,
      Function(String?) onSelect, {
        bool isEnabled = true, // <-- new optional param
      }) {
    return GestureDetector(
      onTap: isEnabled ? () => _showSearchBottomSheet(context, label, items, onSelect) : null,
      child: AbsorbPointer(
        absorbing: !isEnabled,
        child: Opacity(
          opacity: isEnabled ? 1.0 : 0.6, // visually indicate disabled state
          child: Card(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: SizeConfig.adaptiveWidth(12.0),
                vertical: SizeConfig.adaptiveHeight(16.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// Wrap the text to avoid overflow
                  Expanded(
                    child: Text(
                      selectedItem ?? label,
                      style: TextStyle(
                        fontSize: SizeConfig.adaptiveFontSize(16.0),
                        color: Colors.black54,
                      ),
                      overflow: TextOverflow.ellipsis, // Prevent overflow
                    ),
                  ),
                  Icon(Icons.arrow_drop_down, color: Colors.black54),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  void _showSearchBottomSheet(BuildContext context, String title, List<String> items, Function(String) onSelect) {
    final TextEditingController searchController = TextEditingController();
    List<String> filteredItems = List.from(items);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void filterItems() {
              if (context.mounted) {
                setModalState(() {
                  filteredItems = items
                      .where((item) => item.toLowerCase().contains(searchController.text.toLowerCase()))
                      .toList();
                });
              }
            }

            searchController.addListener(filterItems);

            return Container(
              height: MediaQuery.of(context).size.height * 0.5,
              padding: SizeConfig.adaptivePadding(12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Card(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12.0), vertical: SizeConfig.adaptiveHeight(8.0)),
                      child: Row(
                        children: [
                          Icon(Icons.search),
                          SizedBox(width: SizeConfig.adaptiveWidth(8.0)),
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              decoration: InputDecoration(
                                hintText: "Search $title",
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: filteredItems.isEmpty
                        ? Center(child: Text("No results found"))
                        : ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(filteredItems[index]),
                        onTap: () {
                          if (filteredItems[index].isNotEmpty) {
                            onSelect(filteredItems[index]);
                          }
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  void showCustomSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }


}