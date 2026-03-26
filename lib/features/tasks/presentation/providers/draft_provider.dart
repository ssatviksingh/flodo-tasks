import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/providers/isar_provider.dart';

class DraftService {
  static const _titleKey = 'draft_title';
  static const _descKey = 'draft_description';

  static Future<void> saveTitle(
    SharedPreferences prefs,
    String title,
  ) async {
    await prefs.setString(_titleKey, title);
  }

  static Future<void> saveDescription(
    SharedPreferences prefs,
    String desc,
  ) async {
    await prefs.setString(_descKey, desc);
  }

  static String loadTitle(SharedPreferences prefs) {
    return prefs.getString(_titleKey) ?? '';
  }

  static String loadDescription(SharedPreferences prefs) {
    return prefs.getString(_descKey) ?? '';
  }

  static Future<void> clearDraft(SharedPreferences prefs) async {
    await prefs.remove(_titleKey);
    await prefs.remove(_descKey);
  }
}

final draftTitleProvider = StateProvider<String>((ref) => '');

final draftDescriptionProvider = StateProvider<String>((ref) => '');

final draftDueDateProvider = StateProvider<DateTime?>((ref) => null);

final draftStatusProvider = StateProvider<String>((ref) => 'To-Do');

final draftBlockedByProvider = StateProvider<String?>((ref) => null);

final draftLoaderProvider = FutureProvider<void>((ref) async {
  final prefsAsync =
      ref.watch(sharedPreferencesProvider); // Provider exported correctly
  prefsAsync.whenData((prefs) {
    ref.read(draftTitleProvider.notifier).state = DraftService.loadTitle(prefs);
    ref.read(draftDescriptionProvider.notifier).state =
        DraftService.loadDescription(prefs);
  });
});
