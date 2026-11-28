import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Saves anime IDs (not names): an id is unique and never changes,
/// and the API can load many ids at once with filter[id].
class FavouritesService {
  static late SharedPreferences _prefs;

  static void init(SharedPreferences prefs) => _prefs = prefs;

  /// Every user has their own list.
  static String get _key => 'favourites_${AuthService.currentUser}';

  /// A copy of the saved ids of the logged-in user.
  static List<String> getIds() => [...?_prefs.getStringList(_key)];

  static Future<void> toggle(String id) async {
    final ids = getIds();
    if (!ids.remove(id)) ids.add(id);
    await _prefs.setStringList(_key, ids);
  }

  static Future<void> remove(String id) async {
    final ids = getIds()..remove(id);
    await _prefs.setStringList(_key, ids);
  }
}
