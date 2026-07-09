class AppConstants {
  static late String baseUrl;

  //static const String liveUrl = 'https://dtc.qtloads.com/camapi/webapi/api';
  static const String liveUrl = 'https://dtc.qtloads.com/camapi/webapi/testing-live-app';
  //static const String liveUrl = 'https://uat.qtloads.com/camapi/webapi/testing-live-app';

  ///=============live url  connect h testing complete to uncomment kr dena h =========================

  static const String permissionUrl = 'https://dtc.qtloads.com/camapi/webapi/testing-live-app';
  //static const String permissionUrl = 'https://uat.qtloads.com/camapi/webapi/testing-live-app';
  static const String uatUrl = 'https://uat.qtloads.com/camapi/webapi/api';
  static const String uat2Url = 'https://uat.qtloads.com/camapi/webapi/testing-live-app';
  static const String localhostUrl = 'http://10.0.2.2/qtloads_dtcLive/camapi/webapi/api';

  // Separate base URL for Waybill GE
  static const String waybillBaseUrl = 'https://dtc.qtloads.com/api/BMS';
  
 //static const String


  static void setEnvironment(String environment) {
    switch (environment) {
      case 'live':
        baseUrl = liveUrl;
        break;
      case 'permission':
        baseUrl = permissionUrl;
        break;
      case 'uat':
        baseUrl = uatUrl;
        break;
      case 'uat2':
        baseUrl = uat2Url;
        break;
      case 'local':
        baseUrl = localhostUrl;
        break;
      default:
        baseUrl = liveUrl;
    }
  }
}

