import 'dart:io';
import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class DeviceService {
  static const _prefKey = 'device_id';
  static String? deviceId;

  static Future<void> init() async {
    // Already loaded this session — skip
    if (deviceId != null) return;

    final prefs = await SharedPreferences.getInstance();

    // 1. Pehle SharedPreferences se try karo (app restart ke baad bhi same ID mile)
    final saved = prefs.getString(_prefKey);
    if (saved != null && saved.isNotEmpty) {
      deviceId = saved;
      return;
    }

    // 2. Pehli baar — hardware se lo
    try {
      if (Platform.isAndroid) {
        const androidIdPlugin = AndroidId();
        final id = await androidIdPlugin.getId();

        // AndroidId kabhi kabhi null deta hai (emulator ya kuch devices)
        if (id != null && id.isNotEmpty) {
          deviceId = id;
        }
      } else if (Platform.isIOS) {
        final deviceInfo = DeviceInfoPlugin();
        final iosInfo = await deviceInfo.iosInfo;
        final idfv = iosInfo.identifierForVendor;

        if (idfv != null && idfv.isNotEmpty) {
          deviceId = idfv;
        }
      }
    } catch (_) {
      // Hardware fetch fail — fallback tak jaayenge
    }

    // 3. Fallback — stable UUID (sirf ek baar generate hoga, prefs mein save rahega)
    deviceId ??= const Uuid().v4();

    // 4. Hamesha save karo — agle restart pe step 1 se milega
    await prefs.setString(_prefKey, deviceId!);
  }

  // ApiService ya kahin bhi easily access karo
  static String get id {
    assert(deviceId != null, 'DeviceService.init() pehle call karo');
    return deviceId!;
  }
}