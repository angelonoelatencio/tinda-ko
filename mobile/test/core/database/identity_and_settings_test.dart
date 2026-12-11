import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/settings/data/settings_repository.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

import '../../support/test_database.dart';

final _uuidPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  late Directory tempDir;
  late File dbFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tindako_test_');
    dbFile = File('${tempDir.path}/test.sqlite');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  test('store/device UUIDs persist across database reopen', () async {
    var db = openFileDatabase(dbFile);
    final first = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Tindahan', isDemo: false);
    await db.close();

    expect(first.storeId, matches(_uuidPattern));
    expect(first.deviceId, matches(_uuidPattern));

    db = openFileDatabase(dbFile);
    final second = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Other name', isDemo: false);

    expect(second.storeId, first.storeId);
    expect(second.deviceId, first.deviceId);
    expect(second.storeName, 'Tindahan');
    await db.close();
  });

  test('initialization is idempotent', () async {
    final db = openMemoryDatabase();
    final service = IdentityService(db);
    final a = await service.ensureInitialized(
      defaultStoreName: 'S',
      isDemo: true,
    );
    final b = await service.ensureInitialized(
      defaultStoreName: 'S',
      isDemo: true,
    );

    expect(b.storeId, a.storeId);
    expect(await db.select(db.stores).get(), hasLength(1));
    expect(await db.select(db.devices).get(), hasLength(1));
    expect(await db.select(db.appSettings).get(), hasLength(1));
    await db.close();
  });

  test('a real store database cannot be opened as demo', () async {
    final db = openMemoryDatabase();
    await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);

    await expectLater(
      IdentityService(db)
          .ensureInitialized(defaultStoreName: 'Real', isDemo: true),
      throwsStateError,
    );
    await db.close();
  });

  test('defaults are Filipino, normal text and simple mode', () async {
    final db = openMemoryDatabase();
    final identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'S', isDemo: true);
    final prefs = await SettingsRepository(db, identity.storeId).load();

    expect(prefs.language, AppLanguage.filipino);
    expect(prefs.textSize, TextSizePreference.normal);
    expect(prefs.mode, DisplayMode.simple);
    await db.close();
  });

  test('locale and text size survive reopening a file database', () async {
    var db = openFileDatabase(dbFile);
    final identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'S', isDemo: false);
    final settings = SettingsRepository(db, identity.storeId);
    await settings.setLocale(AppLanguage.english);
    await settings.setTextSize(TextSizePreference.extraLarge);
    await settings.setMode(DisplayMode.owner);
    await db.close();

    db = openFileDatabase(dbFile);
    final reopened = await SettingsRepository(db, identity.storeId).load();

    expect(reopened.language, AppLanguage.english);
    expect(reopened.textSize, TextSizePreference.extraLarge);
    expect(reopened.mode, DisplayMode.owner);
    await db.close();
  });

  test('foreign keys are enforced', () async {
    final db = openMemoryDatabase();
    final rows = await db.customSelect('PRAGMA foreign_keys').get();
    expect(rows.single.read<int>('foreign_keys'), 1);
    await db.close();
  });
}
