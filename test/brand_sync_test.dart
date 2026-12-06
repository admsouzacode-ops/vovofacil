import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vovofacil/app_config.dart';

void main() {
  test('display name is only in the brand config and the Android string', () {
    final xml = File('android/app/src/main/res/values/strings.xml')
        .readAsStringSync();
    expect(
      xml,
      contains('<string name="app_name">${AppConfig.appName}</string>'),
    );
    expect(AppConfig.appName.allMatches(xml).length, 1);

    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="@string/app_name"'));
    expect(manifest.contains(AppConfig.appName), isFalse);
    expect(manifest, contains('android.permission.CALL_PHONE'));
    expect(manifest, isNot(contains('CALL_PHONE" tools:node="remove"')));
    expect(
      manifest,
      contains('android.hardware.telephony" android:required="false"'),
    );
    expect(
      manifest,
      contains('android.permission.SEND_SMS" tools:node="remove"'),
    );
    expect(
      manifest,
      contains('android.permission.READ_CONTACTS" tools:node="remove"'),
    );
    expect(
      manifest,
      contains('android.permission.RECORD_AUDIO" tools:node="remove"'),
    );
    expect(
      manifest,
      contains('android.permission.SCHEDULE_EXACT_ALARM" tools:node="remove"'),
    );
    expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
    expect(manifest, contains('android.permission.CALL_PHONE"/>'));
  });

  test('applicationId is a single assignment', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    const id = 'br.com.souzacode.alodecasa';
    expect(gradle, contains('val appApplicationId = "$id"'));
    expect(id.allMatches(gradle).length, 1);
    expect(gradle, contains('applicationId = appApplicationId'));
    expect(gradle, contains('namespace = appApplicationId'));
    expect(gradle, contains('minSdk = 24'));
    expect(gradle, contains('targetSdk = 36'));
    expect(gradle, contains('compileSdk = 37'));
    expect(gradle, contains('versionCode = flutter.versionCode'));

    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: 1.0.1+2'));
  });
}
