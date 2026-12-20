// Крок 1: набери клас FeatureFlags БЕЗ primary constructor.
//
// - приватне поле _config типу FirebaseRemoteConfig і конструктор;
// - init(): defaults {'new_checkout': false}, activate, потім fetch без await;
// - getter newCheckout.

import 'remote_config_stub.dart';

