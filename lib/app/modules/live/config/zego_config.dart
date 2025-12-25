
class ZegoConfig {

  static const int appID = 661197418;
  static const String appSign = 'c2035c46d2361b4b719e38fbf56d92c2d1b3e2a1546b25ea7f1e2a8c31ebb3e3';


  static bool get isConfigured => appID != 0 && appSign.isNotEmpty;

  static void validateConfig() {
    if (appID == 0) {
      throw Exception(
          'ZegoCloud App ID is not configured!\n'
              'Please set your App ID in lib/config/zego_config.dart\n'
              'Get it from: https://console.zegocloud.com/'
      );
    }
    if (appSign.isEmpty) {
      throw Exception(
          'ZegoCloud App Sign is not configured!\n'
              'Please set your App Sign in lib/config/zego_config.dart\n'
              'Get it from: https://console.zegocloud.com/'
      );
    }
    if (appSign.length != 64) {
      throw Exception(
          'ZegoCloud App Sign should be 64 characters long!\n'
              'Current length: ${appSign.length}\n'
              'Please copy the complete App Sign from ZegoCloud console.'
      );
    }
  }
}