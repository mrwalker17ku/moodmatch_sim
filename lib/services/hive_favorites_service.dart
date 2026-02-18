// Minimal working version for mobile
import 'package:hive/hive.dart';

class HiveFavoritesService {
  static Future<void> saveFavorites(List<String> favorites) async {
    final box = await Hive.openBox('favorites');
    await box.put('moodmatch_favorites', favorites);
  }
  
  static Future<List<String>> loadFavorites() async {
    final box = await Hive.openBox('favorites');
    return box.get('moodmatch_favorites', defaultValue: []);
  }
}
