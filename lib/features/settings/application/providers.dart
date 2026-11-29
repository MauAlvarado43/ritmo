import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/settings/data/settings_repository.dart';
import 'package:fitness_local_first/features/settings/domain/personal_settings.dart';

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);
final personalSettingsProvider = StreamProvider<PersonalSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
final appInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);
