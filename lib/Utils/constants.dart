// class AppConstants {
//   static const String baseUrl = 'https://dtc.qtloads.com/camapi/webapi/api';
//
//   static const String uatbaseUrl = 'https://uat.dms.qtloads.com/camapi/webapi/api';
//
//   static const String uat2baseUrl = 'https://uat.dms.qtloads.com/camapi/webapi/testing-live-app';
//
//   static const String localhostbaseUrl = 'http://10.0.2.2/qtloads_dtcLive/camapi/webapi/api';
//
// }

class AppConstants {
  static late String baseUrl;

  static const String liveUrl = 'https://dtc.qtloads.com/camapi/webapi/api';
  static const String permissionUrl = 'https://dtc.qtloads.com/camapi/webapi/testing-live-app';
  static const String uatUrl = 'https://uat.dms.qtloads.com/camapi/webapi/api';
  static const String uat2Url = 'https://uat.dms.qtloads.com/camapi/webapi/testing-live-app';
  static const String localhostUrl = 'http://10.0.2.2/qtloads_dtcLive/camapi/webapi/api';

  // ✅ Separate base URL for Waybill GET
  static const String waybillBaseUrl = 'https://dtc.qtloads.com/api/BMS';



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

