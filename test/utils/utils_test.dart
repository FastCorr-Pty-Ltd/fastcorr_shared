import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/models/request_model.dart' show Status;
import 'package:fastcorr_shared/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeWebTimestamp {
  final int seconds;
  final int? nanoseconds;
  const _FakeWebTimestamp(this.seconds, [this.nanoseconds]);
}

void main() {
  group('cleanString', () {
    test('returns null for null, empty, whitespace, N/A, and TBC', () {
      expect(cleanString(null), isNull);
      expect(cleanString(''), isNull);
      expect(cleanString('   '), isNull);
      expect(cleanString('N/A'), isNull);
      expect(cleanString(' n/a '), isNull);
      expect(cleanString('TBC'), isNull);
      expect(cleanString('tbc'), isNull);
    });

    test('trims and returns meaningful values', () {
      expect(cleanString('  Johannesburg High Court  '), 'Johannesburg High Court');
      expect(cleanString(42), '42');
    });
  });

  group('processedTimestamp', () {
    test('returns null for null input', () {
      expect(processedTimestamp(null), isNull);
    });

    test('passes through Timestamp unchanged', () {
      final ts = Timestamp(1700000000, 123000000);
      expect(processedTimestamp(ts), same(ts));
    });

    test('parses ISO-8601 String', () {
      final dt = DateTime.utc(2026, 6, 15, 10, 30, 0);
      final ts = processedTimestamp(dt.toIso8601String());
      expect(ts, isNotNull);
      expect(ts!.toDate().toUtc(), dt);
    });

    test('parses map with _seconds/_nanoseconds and seconds/nanoseconds', () {
      final ts1 = processedTimestamp({'_seconds': 1700000000, '_nanoseconds': 500});
      expect(ts1, Timestamp(1700000000, 500));

      final ts2 = processedTimestamp({'seconds': '1700000001', 'nanoseconds': '250'});
      expect(ts2, Timestamp(1700000001, 250));

      final ts3 = processedTimestamp({'_seconds': 1700000002});
      expect(ts3, Timestamp(1700000002, 0));
    });

    test('parses web-like object with seconds and nanoseconds getters', () {
      final ts = processedTimestamp(const _FakeWebTimestamp(1700000010, 999));
      expect(ts, Timestamp(1700000010, 999));

      final tsNoNanos = processedTimestamp(const _FakeWebTimestamp(1700000011));
      expect(tsNoNanos, Timestamp(1700000011, 0));
    });

    test('throws ArgumentError for unsupported types', () {
      expect(() => processedTimestamp(12345), throwsArgumentError);
      expect(() => processedTimestamp(true), throwsArgumentError);
    });
  });

  group('processedGeoPoint', () {
    test('returns null for null input', () {
      expect(processedGeoPoint(null), isNull);
    });

    test('passes through GeoPoint unchanged', () {
      const gp = GeoPoint(-26.2041, 28.0473);
      expect(processedGeoPoint(gp), same(gp));
    });

    test('parses latitude/longitude map', () {
      final gp = processedGeoPoint(<String, dynamic>{
        'latitude': -33.9249,
        'longitude': 18.4241,
      });
      expect(gp, const GeoPoint(-33.9249, 18.4241));
    });

    test('throws ArgumentError for unsupported types', () {
      expect(() => processedGeoPoint('invalid'), throwsArgumentError);
    });
  });

  group('toDouble', () {
    test('handles null, int, double, numeric string, and invalid string', () {
      expect(toDouble(null), 0.0);
      expect(toDouble(7), 7.0);
      expect(toDouble(3.14), 3.14);
      expect(toDouble('12.5'), 12.5);
      expect(toDouble('not-a-number'), 0.0);
    });
  });

  group('safeList helpers', () {
    test('safeListFromJson filters nulls and empty strings', () {
      expect(safeListFromJson(null), isEmpty);
      expect(safeListFromJson('not-a-list'), isEmpty);
      expect(safeListFromJson(['a', null, '', 123, 'b']), ['a', '123', 'b']);
    });

    test('safeListFromSnapshot filters nulls and empty strings', () {
      expect(safeListFromSnapshot(null), isEmpty);
      expect(safeListFromSnapshot(42), isEmpty);
      expect(safeListFromSnapshot(['x', '', null, 'y']), ['x', 'y']);
    });

    test('safeListToJson drops empty strings and handles null', () {
      expect(safeListToJson(null), isEmpty);
      expect(safeListToJson(['doc1', '', 'doc2']), ['doc1', 'doc2']);
    });
  });

  group('encodeForHttpsCallable', () {
    test('encodes Firestore types, DateTime, Enum, primitives, and nested containers', () {
      final ts = Timestamp(1700000000, 500000000);
      final gp = const GeoPoint(-26.2, 28.0);
      final dt = DateTime.utc(2026, 1, 2, 3, 4, 5);

      final encoded = encodeForHttpsCallable({
        'nil': null,
        'ts': ts,
        'gp': gp,
        'dt': dt,
        'enum': Status.readyForPickup,
        'bool': true,
        'int': 10,
        'double': 2.5,
        'str': 'hello',
        'nested': [
          {'innerTs': ts},
          Status.completed,
        ],
      }) as Map<String, dynamic>;

      expect(encoded['nil'], isNull);
      expect(encoded['ts'], {'_seconds': 1700000000, '_nanoseconds': 500000000});
      expect(encoded['gp'], {'_latitude': -26.2, '_longitude': 28.0});
      expect(encoded['dt'], dt.toIso8601String());
      expect(encoded['enum'], 'readyForPickup');
      expect(encoded['bool'], isTrue);
      expect(encoded['int'], 10);
      expect(encoded['double'], 2.5);
      expect(encoded['str'], 'hello');
      expect(encoded['nested'], [
        {
          'innerTs': {'_seconds': 1700000000, '_nanoseconds': 500000000},
        },
        'completed',
      ]);
    });
  });
}
