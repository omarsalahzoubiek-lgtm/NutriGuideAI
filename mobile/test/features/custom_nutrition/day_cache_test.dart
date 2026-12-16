import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/db/app_database.dart';
import 'package:nutriguide/core/db/personal_data.dart';
import 'package:nutriguide/features/custom_nutrition/data/custom_nutrition_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const today = '2026-12-16';
  const tomorrow = '2026-12-17';
  const initial = {'date': today, 'name': 'New'};
  const next = {'date': tomorrow, 'name': 'Next'};
  late CustomNutritionApi api;
  late SharedPreferences preferences;
  late PersonalDataStore personal;
  late Future<Object?> Function(RequestOptions) respond;

  setUp(() async {
    SharedPreferences.setMockInitialValues({accountOwnerPreferenceKey: '1'});
    preferences = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    personal = PersonalDataStore(db);
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final data = await respond(options);
            handler.resolve(
              Response<Object?>(requestOptions: options, data: data),
            );
          } on DioException catch (error) {
            handler.reject(error);
          }
        },
      ),
    );
    api = CustomNutritionApi(dio, personal);
  });

  Future<Object?> offline(RequestOptions request) async => throw DioException(
    requestOptions: request,
    type: DioExceptionType.connectionError,
  );

  test(
    'activation, edits and return update only the assigned dates and owner',
    () async {
      await preferences.setString('ng.custom.day.2.$tomorrow', 'other account');
      respond = (_) async => [initial, next];
      await api.activate(4, {});
      respond = offline;
      expect(await api.day(today), initial);
      expect(await api.day(tomorrow), next);
      respond = (_) async => {...initial, 'name': 'Changed'};
      await api.changeDay(today, {});
      respond = (_) async => null;
      await api.returnToSystem(tomorrow);
      respond = offline;
      expect((await api.day(today))?['name'], 'Changed');
      await expectLater(api.day(tomorrow), throwsA(isA<DioException>()));
      expect(
        preferences.getString('ng.custom.day.2.$tomorrow'),
        'other account',
      );
    },
  );

  test(
    'a failed write keeps the cache and an authorization error never reads it',
    () async {
      respond = (_) async => initial;
      await api.day(today);
      respond = (options) async => throw DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<void>(requestOptions: options, statusCode: 403),
      );
      await expectLater(
        api.returnToSystem(today),
        throwsA(isA<DioException>()),
      );
      await expectLater(api.day(today), throwsA(isA<DioException>()));
      respond = offline;
      expect(await api.day(today), initial);
    },
  );

  test(
    'stale GET cannot resurrect a day after switching back to system plans',
    () async {
      final pending = Completer<Object?>();
      final started = Completer<void>();
      respond = (options) async {
        if (options.method == 'GET') {
          started.complete();
          return pending.future;
        }
        return null;
      };
      final read = api.day(today);
      await started.future;
      await api.returnToSystem(today);
      pending.complete(initial);
      expect(await read, isNull);
      expect(preferences.containsKey('ng.custom.day.1.$today'), isFalse);
    },
  );

  test('late activation cannot restore data after account change', () async {
    final pending = Completer<Object?>();
    final started = Completer<void>();
    respond = (_) async {
      started.complete();
      return pending.future;
    };
    final activation = api.activate(4, {});
    await started.future;
    await personal.claim(2);
    pending.complete([initial, next]);
    await activation;
    expect(
      preferences.getKeys().where((key) => key.startsWith('ng.custom.day.')),
      isEmpty,
    );
  });
}
