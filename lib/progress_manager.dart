import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef JsonMap = Map<String, dynamic>;
typedef UserDocRef = DocumentReference<JsonMap>;

class ProgressManager {
  static const List<String> schemes = [
    'Analogous',
    'Monochrome',
    'Complement',
    'Triangle',
    'Square',
    'Split Complement',
  ];

  static User? get _currentUser => FirebaseAuth.instance.currentUser;

  static UserDocRef? get _userDoc {
    final user = _currentUser;
    if (user == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(user.uid);
  }

  /// Dipanggil setelah Login atau Sign Up berhasil untuk menarik data dari Firestore ke HP
  static Future<void> syncFromCloud() async {
    final docRef = _userDoc;
    if (docRef == null) return;

    final prefs = await SharedPreferences.getInstance();
    final snap = await docRef.get();

    if (!snap.exists || snap.data() == null) {
      await _pushLocalToCloud(prefs, docRef);
      return;
    }

    final data = snap.data()!;
    final availableKeys = (data['availableKeys'] as num?)?.toInt() ?? 0;
    await prefs.setInt('available_keys', availableKeys);

    final schemeKeys = JsonMap.from(data['schemeKeys'] ?? {});
    for (final scheme in schemes) {
      final val = (schemeKeys[scheme] as num?)?.toInt() ?? 0;
      await prefs.setInt('scheme_key_$scheme', val);
    }

    final unlocked = JsonMap.from(data['unlockedLevels'] ?? {});
    final stars = JsonMap.from(data['levelStars'] ?? {});
    for (int i = 1; i <= 5; i++) {
      await prefs.setBool('map_level_${i}_unlocked', unlocked['$i'] == true);
      await prefs.setInt(
          'map_level_${i}_stars', (stars['$i'] as num?)?.toInt() ?? 0);
    }
  }

  /// Menghapus cache progres lokal saat user Logout agar tidak tercampur dengan akun lain
  static Future<void> clearLocalProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('available_keys');
    for (final scheme in schemes) {
      await prefs.remove('scheme_key_$scheme');
    }
    for (int i = 1; i <= 5; i++) {
      await prefs.remove('map_level_${i}_unlocked');
      await prefs.remove('map_level_${i}_stars');
    }
  }

  static Future<void> _pushLocalToCloud(
    SharedPreferences prefs,
    UserDocRef docRef,
  ) async {
    final Map<String, int> schemeKeys = {};
    for (final scheme in schemes) {
      schemeKeys[scheme] = prefs.getInt('scheme_key_$scheme') ?? 0;
    }

    final Map<String, bool> unlockedLevels = {};
    final Map<String, int> levelStars = {};
    for (int i = 1; i <= 5; i++) {
      unlockedLevels['$i'] = prefs.getBool('map_level_${i}_unlocked') ?? false;
      levelStars['$i'] = prefs.getInt('map_level_${i}_stars') ?? 0;
    }

    await docRef.set({
      'email': _currentUser?.email ?? '',
      'name': _currentUser?.displayName ?? 'Explorer',
      'availableKeys': prefs.getInt('available_keys') ?? 0,
      'schemeKeys': schemeKeys,
      'unlockedLevels': unlockedLevels,
      'levelStars': levelStars,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future getSchemeKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, int> data = {};
    for (final scheme in schemes) {
      data[scheme] = prefs.getInt('scheme_key_$scheme') ?? 0;
    }
    return data;
  }

  static Future<int> getAvailableKeys() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('available_keys') ?? 0;
  }

  static Future<void> updateSchemeKeys(String scheme, int newEarnedKeys) async {
    final prefs = await SharedPreferences.getInstance();
    final oldSchemeKeys = prefs.getInt('scheme_key_$scheme') ?? 0;
    final bestKeys = math.max(oldSchemeKeys, newEarnedKeys);
    final diff = bestKeys - oldSchemeKeys;

    await prefs.setInt('scheme_key_$scheme', bestKeys);

    int currentAvailable = prefs.getInt('available_keys') ?? 0;
    if (diff > 0) {
      currentAvailable += diff;
      await prefs.setInt('available_keys', currentAvailable);
    }

    final docRef = _userDoc;
    if (docRef != null) {
      await docRef.set({
        'availableKeys': currentAvailable,
        'schemeKeys': {scheme: bestKeys},
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  static Future<bool> unlockMapLevel(int level, int cost) async {
    final prefs = await SharedPreferences.getInstance();
    final currentAvailable = prefs.getInt('available_keys') ?? 0;
    if (currentAvailable < cost) return false;

    final newAvailable = currentAvailable - cost;
    await prefs.setInt('available_keys', newAvailable);
    await prefs.setBool('map_level_${level}_unlocked', true);

    final docRef = _userDoc;
    if (docRef != null) {
      await docRef.set({
        'availableKeys': newAvailable,
        'unlockedLevels': {'$level': true},
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    return true;
  }

  static Future getMapData() async {
    final prefs = await SharedPreferences.getInstance();
    final availableKeys = prefs.getInt('available_keys') ?? 0;
    final Map<int, bool> unlocked = {};
    final Map<int, int> stars = {};
    int totalStars = 0;

    for (int i = 1; i <= 5; i++) {
      unlocked[i] = prefs.getBool('map_level_${i}_unlocked') ?? false;
      final s = prefs.getInt('map_level_${i}_stars') ?? 0;
      stars[i] = s;
      totalStars += s;
    }

    return {
      'availableKeys': availableKeys,
      'unlocked': unlocked,
      'stars': stars,
      'totalStars': totalStars,
    };
  }

  static Future<void> saveLevelStars(int level, int earnedStars) async {
    final prefs = await SharedPreferences.getInstance();
    final oldStars = prefs.getInt('map_level_${level}_stars') ?? 0;
    if (earnedStars > oldStars) {
      await prefs.setInt('map_level_${level}_stars', earnedStars);

      final docRef = _userDoc;
      if (docRef != null) {
        await docRef.set({
          'levelStars': {'$level': earnedStars},
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
  }
}