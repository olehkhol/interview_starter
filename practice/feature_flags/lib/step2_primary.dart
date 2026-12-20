// Крок 2: набери той самий клас З primary constructor (Dart 3.13+).

import 'remote_config_stub.dart';

class FeatureFlags(final FirebaseRemoteConfig _config) {
  static const _newCheckout = 'new_checkout';

  Future<void> init() async {
    await _config.setDefaults(const {_newCheckout: false});
    await _config.activate();
    _config.fetch().ignore();
  }

  bool get newCheckout => _config.getBool(_newCheckout);
}
