import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/player_style.dart';

// Remembers the chosen style of the full view of the player
class PlayerStyleService extends ValueNotifier<PlayerStyle> {
  PlayerStyleService._() : super(.disc);
  static final PlayerStyleService instance = PlayerStyleService._();

  static const _key = 'playerStyle';
  final _prefs = SharedPreferencesAsync();

  Future<void> init() async {
    value =
        PlayerStyle.values.asNameMap()[await _prefs.getString(_key)] ?? value;
  }

  Future<void> next() {
    value = PlayerStyle.values[(value.index + 1) % PlayerStyle.values.length];
    return _prefs.setString(_key, value.name);
  }
}
