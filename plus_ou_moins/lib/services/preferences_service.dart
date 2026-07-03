import 'package:shared_preferences/shared_preferences.dart';


class PreferencesService {
  static const String _bestScoreKey = 'best_score';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  int getBestScore() {
    return _prefs.getInt(_bestScoreKey) ?? 0;
  }

  
  Future<bool> updateBestScoreIfNeeded(int currentScore) async {
    final currentBest = getBestScore();
    
    if (currentScore > currentBest) {
      await _prefs.setInt(_bestScoreKey, currentScore);
      return true;
    }
    
    return false;
  }

  Future<void> resetBestScore() async {
    await _prefs.remove(_bestScoreKey);
  }
}
