/// Stands in for FirebaseRemoteConfig, so no Firebase setup is needed.
class FirebaseRemoteConfig {
  Future<void> setDefaults(Map<String, dynamic> defaults) async {}
  Future<bool> activate() async => true;
  Future<void> fetch() async {}
  bool getBool(String key) => false;
}
