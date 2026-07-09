import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Masters-ViewModel/DriverMaster/NewDriverVerificationViewModel.dart';

class NewDriverVerificationForm extends StatefulWidget {
  @override
  _NewDriverVerificationFormState createState() => _NewDriverVerificationFormState();
}

class _NewDriverVerificationFormState extends State<NewDriverVerificationForm> {
  bool _isMobileErrorShown = false;
  bool _isAadhaarErrorShown = false;

  @override
  void initState() {
    super.initState();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<NetworkService>(context, listen: false).initialize(context);
    // });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    final newDriverVerificationViewModel = Provider.of<NewDriverVerificationViewModel>(context);

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    // final int driverId = args['driverId'];
    final String mobile_no = args['mobile_no'];
    final String aadhaar_no = args['aadhaar_no'];

    // Set the driverId in the view model
    // newDriverVerificationViewModel.setDriverId(driverId);

    // Set the mobile and aadhaar numbers in the controllers
    if (mobile_no != null && newDriverVerificationViewModel.mobileNumberController.text.isEmpty) {
      newDriverVerificationViewModel.mobileNumberController.text = mobile_no;
    }
    if (aadhaar_no != null && newDriverVerificationViewModel.aadhaarNumberController.text.isEmpty) {
      newDriverVerificationViewModel.aadhaarNumberController.text = aadhaar_no;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Driver Verification',
          style: TextStyle(color: Colors.white,fontSize: SizeConfig.adaptiveFontSize(20)),
        ),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child:  Padding(
          padding: SizeConfig.adaptivePadding(25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: SizeConfig.adaptiveHeight(80)), // Adjustable top margin

              // Text for Mobile Number
              RichText(
                text: TextSpan(
                  text: 'Enter Mobile Number ',
                  style: TextStyle(color: Colors.black, fontSize: SizeConfig.adaptiveFontSize(16.0)),
                  children: [
                    TextSpan(
                      text: '*',
                      style: TextStyle(color: Colors.red, fontSize: SizeConfig.adaptiveFontSize(16.0)),
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
                ),
                child: TextField(
                  controller: newDriverVerificationViewModel.mobileNumberController,
                  // enabled: mobile_no != null || mobile_no.isEmpty,
                  enabled: newDriverVerificationViewModel.mobileNumberController.text.isEmpty || newDriverVerificationViewModel.mobileNumberController.text !=null,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  onChanged: (value) {
                    if (value.length != 10 && !_isMobileErrorShown) {
                      setState(() {
                        _isMobileErrorShown = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Mobile number must be 10 digits long')),
                      );
                    } else if (value.length == 10 && _isMobileErrorShown) {
                      setState(() {
                        _isMobileErrorShown = false;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    contentPadding: SizeConfig.adaptivePadding(20.0),
                    hintText: 'Enter 10 digit number (without country code)',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.phone, color: Color(0xFF00559D)),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(30.0)),

              // Text for Aadhaar Number
              RichText(
                text: TextSpan(
                  text: 'Enter Aadhaar Number ',
                  style: TextStyle(color: Colors.black, fontSize: SizeConfig.adaptiveFontSize(16.0)),
                  children: [
                    TextSpan(
                      text: '*',
                      style: TextStyle(color: Colors.red, fontSize: SizeConfig.adaptiveFontSize(16.0)),
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
                ),
                child: TextField(
                  controller: newDriverVerificationViewModel.aadhaarNumberController,
                  // enabled: aadhaar_no == null || aadhaar_no.isEmpty,
                  enabled: newDriverVerificationViewModel.aadhaarNumberController.text.isEmpty || newDriverVerificationViewModel.aadhaarNumberController.text != null,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  onChanged: (value) {
                    if (value.length != 12 && !_isAadhaarErrorShown) {
                      setState(() {
                        _isAadhaarErrorShown = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Aadhaar number must be 12 digits long')),
                      );
                    } else if (value.length == 12 && _isAadhaarErrorShown) {
                      setState(() {
                        _isAadhaarErrorShown = false;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    hintText: 'Enter Aadhaar Number',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.credit_card, color: Color(0xFF00559D)),
                  ),
                ),
              ),
              SizedBox(height: 40),

              // Get OTP Button
              Center(
                child: SizedBox(
                  width:  SizeConfig.adaptiveWidth(0.8 * SizeConfig.screenWidth),
                  child: ElevatedButton(
                    onPressed: () async {


                      final mobileNumber = newDriverVerificationViewModel.mobileNumberController.text;
                      final aadhaarNumber = newDriverVerificationViewModel.aadhaarNumberController.text;

                      if (mobileNumber.length != 10) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Mobile number must be 10 digits long')),
                        );
                        return;
                      }

                      if (aadhaarNumber.length != 12) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Aadhaar number must be 12 digits long')),
                        );
                        return;
                      }


                      await newDriverVerificationViewModel.getOtp(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF00559D),
                      padding: SizeConfig.adaptivePadding(20.0),
                    ),
                    child: Text(
                      'Get OTP',
                      style: TextStyle(color: Colors.white),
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
}
