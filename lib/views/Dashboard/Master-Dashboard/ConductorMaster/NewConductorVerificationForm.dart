import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../Utils/size_config.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Masters-ViewModel/ConductorMaster/NewConductorVerificationViewModel.dart';

class NewConductorVerificationForm extends StatefulWidget {
  @override
  _NewConductorVerificationFormState createState() => _NewConductorVerificationFormState();
}

class _NewConductorVerificationFormState extends State<NewConductorVerificationForm> {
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
    final newConductorVerificationViewModel = Provider.of<NewConductorVerificationViewModel>(context);

    // final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    // if(args != null){
    //   final int conductorId = args['id'];
    //   final String mobile_no = args['mobile_no'];
    //   final String aadhaar_no = args['aadhaar_no'];
    //
    //    newConductorVerificationViewModel.setConductorId(conductorId);
    //
    //   if (mobile_no.isNotEmpty && newConductorVerificationViewModel.mobileNumberController.text.isEmpty) {
    //     newConductorVerificationViewModel.mobileNumberController.text = mobile_no;
    //   }
    //   if (aadhaar_no.isNotEmpty && newConductorVerificationViewModel.aadhaarNumberController.text.isEmpty) {
    //     newConductorVerificationViewModel.aadhaarNumberController.text = aadhaar_no;
    //   }
    // }

    // final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    //
    // if (args != null) {
    //   print('Received Navigation Arguments: $args');
    //
    //   final int conductorId = args['id'];
    //   final String mobile_no = args['mobile_no'];
    //   final String aadhaar_no = args['aadhaar_no'];
    //
    //   newConductorVerificationViewModel.setConductorId(conductorId);
    //
    //   if (mobile_no.isNotEmpty && newConductorVerificationViewModel.mobileNumberController.text.isEmpty) {
    //     newConductorVerificationViewModel.mobileNumberController.text = mobile_no;
    //   }
    //   if (aadhaar_no.isNotEmpty && newConductorVerificationViewModel.aadhaarNumberController.text.isEmpty) {
    //     newConductorVerificationViewModel.aadhaarNumberController.text = aadhaar_no;
    //   }
    // }
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    final int conductorId = args['id'];
    final String mobile_no = args['mobile_no'];
    final String aadhaar_no = args['aadhaar_no'];

    // Set the driverId in the view model
    newConductorVerificationViewModel.setConductorId(conductorId);

    // Set the mobile and aadhaar numbers in the controllers
    if (mobile_no != null && newConductorVerificationViewModel.mobileNumberController.text.isEmpty) {
      newConductorVerificationViewModel.mobileNumberController.text = mobile_no;
    }
    if (aadhaar_no != null && newConductorVerificationViewModel.aadhaarNumberController.text.isEmpty) {
      newConductorVerificationViewModel.aadhaarNumberController.text = aadhaar_no;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Conductor Verification',
          style: TextStyle(color: Colors.white,fontSize: SizeConfig.adaptiveFontSize(20)),
        ),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(padding: SizeConfig.adaptivePadding(25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: SizeConfig.adaptiveHeight(80)),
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
                  controller: newConductorVerificationViewModel.mobileNumberController,
                  enabled: newConductorVerificationViewModel.mobileNumberController.text.isEmpty || newConductorVerificationViewModel.mobileNumberController.text !=null,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Allow only digits
                    LengthLimitingTextInputFormatter(10),   // Limit to 10 characters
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
                    contentPadding: EdgeInsets.symmetric( horizontal: SizeConfig.adaptiveWidth(20),
                    vertical: SizeConfig.adaptiveHeight(20)),
                    hintText: 'Enter 10 digit number (without country code)',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.phone, color: Color(0xFF00559D)),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(30.0)),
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
                  controller: newConductorVerificationViewModel.aadhaarNumberController,
                  enabled: newConductorVerificationViewModel.aadhaarNumberController.text.isEmpty || newConductorVerificationViewModel.aadhaarNumberController.text != null,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Allow only digits
                    LengthLimitingTextInputFormatter(12),   // Limit to 12 characters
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
                    contentPadding: EdgeInsets.symmetric( horizontal: SizeConfig.adaptiveWidth(20),
                    vertical: SizeConfig.adaptiveHeight(20)),
                    hintText: 'Enter Aadhaar Number',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.credit_card, color: Color(0xFF00559D)),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(40.0)),
              Center(
                child: SizedBox(
                  width: SizeConfig.adaptiveWidth(0.8 * SizeConfig.screenWidth),
                  child: ElevatedButton(
                    onPressed: () async {
                      final mobileNumber = newConductorVerificationViewModel.mobileNumberController.text;
                      final aadhaarNumber = newConductorVerificationViewModel.aadhaarNumberController.text;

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

                      // await newConductorVerificationViewModel.getOtp(context);
                      await newConductorVerificationViewModel.getOtp(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF00559D),
                      padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20), vertical: SizeConfig.adaptiveHeight(20)),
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
