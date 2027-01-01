import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String leer(String ruta) => File(ruta).readAsStringSync();

void main() {
  const id = 'com.nickname.generatorff';
  final plist = leer('ios/Runner/Info.plist');

  test('iOS: AdMob, rastreo y cifrado declarados', () {
    for (final clave in [
      'NSUserTrackingUsageDescription',
      'GADApplicationIdentifier',
      'ITSAppUsesNonExemptEncryption',
      'SKAdNetworkItems',
    ]) {
      expect(plist, contains('<key>$clave</key>'));
    }
    expect(
      leer('ios/Flutter/Release.xcconfig'),
      contains('ADMOB_APP_ID = ca-app-pub-4473546092325949~4388446117'),
    );
    expect(
      leer('ios/Flutter/Debug.xcconfig'),
      contains('ADMOB_APP_ID = ca-app-pub-3940256099942544~'),
    );
  });

  test('iOS: mismo ID de la app publicada, equipo e iOS mínimo', () {
    final p = leer('ios/Runner.xcodeproj/project.pbxproj');
    expect('PRODUCT_BUNDLE_IDENTIFIER = $id;'.allMatches(p).length, 3);
    expect(p, contains('DEVELOPMENT_TEAM = S7BNBPHN94;'));
    expect(p, isNot(contains('IPHONEOS_DEPLOYMENT_TARGET = 13')));
    expect(leer('ios/Podfile'), contains("platform :ios, '15.0'"));
    expect(leer('ios/Runner/GoogleService-Info.plist'), contains(id));
  });

  test('iOS: la ficha dice inglés, español y portugués', () {
    final p = leer('ios/Runner.xcodeproj/project.pbxproj');
    for (final idioma in ['en', 'es', 'pt-BR']) {
      expect(plist, contains('<string>$idioma</string>'));
      expect(p, contains('$idioma.lproj/InfoPlist.strings'));
      final t = leer('ios/Runner/$idioma.lproj/InfoPlist.strings');
      expect(t, contains('CFBundleDisplayName'));
      expect(t, contains('NSUserTrackingUsageDescription'));
    }
  });

  test('Android y los workflows usan el mismo ID', () {
    final w = leer('.github/workflows/subir_tiendas.yml');
    expect(w, contains('BUNDLE_ID: $id'));
    expect(w, contains('packageName: $id'));
    final g = leer('android/app/build.gradle.kts');
    expect(g, contains('applicationId = "$id"'));
    expect(g, contains('ca-app-pub-4473546092325949~7701039588'));
  });
}
