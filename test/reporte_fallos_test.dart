import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickname_generator/fallos/opciones_firebase.dart';
import 'package:nickname_generator/fallos/reporte_fallos.dart';

class _ReceptorFalso implements ReceptorFallos {
  final errores = <(Object, bool)>[];
  final erroresFlutter = <(FlutterErrorDetails, bool)>[];

  @override
  Future<void> registrar(
    Object error,
    StackTrace pila, {
    required bool fatal,
  }) async => errores.add((error, fatal));

  @override
  Future<void> registrarFlutter(
    FlutterErrorDetails detalles, {
    required bool fatal,
  }) async => erroresFlutter.add((detalles, fatal));
}

void main() {
  group('ReporteFallos.instalar', () {
    test('manda los errores de Flutter y sigue llamando al manejador '
        'anterior', () {
      final receptor = _ReceptorFalso();
      final vistos = <FlutterErrorDetails>[];
      final original = FlutterError.onError;
      FlutterError.onError = vistos.add;

      final desinstalar = ReporteFallos.instalar(receptor);
      final detalles = FlutterErrorDetails(exception: StateError('pintado'));
      FlutterError.onError!(detalles);
      desinstalar();

      expect(receptor.erroresFlutter, [(detalles, true)]);
      expect(vistos, [detalles]);
      FlutterError.onError = original;
    });

    test('manda los errores de Dart sin atrapar y los da por manejados', () {
      final receptor = _ReceptorFalso();
      final desinstalar = ReporteFallos.instalar(receptor);

      final error = StateError('async');
      final manejado = PlatformDispatcher.instance.onError!(
        error,
        StackTrace.current,
      );
      desinstalar();

      expect(manejado, isTrue);
      expect(receptor.errores, [(error, true)]);
    });

    test('desinstalar deja los manejadores como estaban', () {
      final antesFlutter = FlutterError.onError;
      final antesPlataforma = PlatformDispatcher.instance.onError;

      ReporteFallos.instalar(_ReceptorFalso())();

      expect(FlutterError.onError, same(antesFlutter));
      expect(PlatformDispatcher.instance.onError, same(antesPlataforma));
    });
  });

  group('OpcionesFirebase', () {
    test('sin valores no se considera configurada', () {
      expect(
        OpcionesFirebase.estaConfigurada(
          const FirebaseOptions(
            apiKey: '',
            appId: '',
            messagingSenderId: '',
            projectId: '',
          ),
        ),
        isFalse,
      );
    });

    test('no hay opciones para web ni escritorio', () {
      expect(OpcionesFirebase.paraPlataforma(TargetPlatform.macOS), isNull);
      expect(OpcionesFirebase.paraPlataforma(TargetPlatform.windows), isNull);
    });

    test('coinciden con google-services.json y GoogleService-Info.plist', () {
      if (!OpcionesFirebase.estaConfigurada(OpcionesFirebase.android)) {
        // Todavía sin registrar: tampoco deben estar los archivos sueltos.
        expect(File('android/app/google-services.json').existsSync(), isFalse);
        expect(
          File('ios/Runner/GoogleService-Info.plist').existsSync(),
          isFalse,
        );
        return;
      }
      final json = File('android/app/google-services.json').readAsStringSync();
      final plist = File(
        'ios/Runner/GoogleService-Info.plist',
      ).readAsStringSync();
      const android = OpcionesFirebase.android;
      const ios = OpcionesFirebase.ios;

      expect(json, contains('"package_name": "com.nickname.generatorff"'));
      expect(json, contains('"mobilesdk_app_id": "${android.appId}"'));
      expect(json, contains('"current_key": "${android.apiKey}"'));
      expect(json, contains('"project_id": "${android.projectId}"'));
      expect(plist, contains('<string>${ios.appId}</string>'));
      expect(plist, contains('<string>${ios.apiKey}</string>'));
      expect(plist, contains('<string>${ios.iosBundleId}</string>'));
      expect(plist, contains('<string>${ios.projectId}</string>'));
    });

    test('Android e iOS se configuran juntos y con el mismo proyecto', () {
      const android = OpcionesFirebase.android;
      const ios = OpcionesFirebase.ios;
      expect(
        OpcionesFirebase.estaConfigurada(android),
        OpcionesFirebase.estaConfigurada(ios),
        reason: 'Completa los dos bloques de opciones a la vez.',
      );
      if (!OpcionesFirebase.estaConfigurada(android)) return;

      expect(android.projectId, ios.projectId);
      expect(android.appId, contains(':android:'));
      expect(ios.appId, contains(':ios:'));
      expect(ios.iosBundleId, 'com.nickname.generatorff');
    });
  });
}
