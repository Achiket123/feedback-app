import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  final DeviceInfoPlugin _plugin = DeviceInfoPlugin();

  Future<String> getDeviceDescription() async {
    try {
      if (Platform.isAndroid) {
        final info = await _plugin.androidInfo;
        return 'Android ${info.version.release} '
            '(SDK ${info.version.sdkInt}), '
            '${info.manufacturer} ${info.model}';
      }
      if (Platform.isIOS) {
        final info = await _plugin.iosInfo;
        return 'iOS ${info.systemVersion}, '
            '${info.utsname.machine} (${info.model})';
      }
      return Platform.operatingSystem;
    } catch (_) {
      return 'Unknown device';
    }
  }
}
