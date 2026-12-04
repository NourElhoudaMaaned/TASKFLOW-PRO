import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_pro/core/constants/api_constants.dart';
import 'package:taskflow_pro/features/tasks/data/datasources/task_soap_data_source.dart';
import 'package:taskflow_pro/features/tasks/domain/entities/task.dart';
import 'package:taskflow_pro/features/tasks/presentation/providers/task_soap_provider.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(
  RequestOptions options,
);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  final _AdapterHandler handler;

  _FakeHttpClientAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('TaskSoapDataSource', () {
    test('formatDueDate formats local calendar date as yyyy-MM-dd', () {
      final date = DateTime(2026, 12, 5, 23, 59);
      expect(TaskSoapDataSource.formatDueDate(date), '2026-12-05');
    });

    test('mapPriority maps TaskPriority to uppercase SOAP strings', () {
      expect(TaskSoapDataSource.mapPriority(TaskPriority.high), 'HIGH');
      expect(TaskSoapDataSource.mapPriority(TaskPriority.medium), 'MEDIUM');
      expect(TaskSoapDataSource.mapPriority(TaskPriority.low), 'LOW');
    });

    test('build envelopes contain expected SOAP namespace and parameters', () {
      final dio = Dio();
      final dataSource = TaskSoapDataSource(dio: dio);
      final dueDate = DateTime(2026, 12, 15);

      final daysEnvelope = dataSource.buildDaysRemainingEnvelope(dueDate);
      expect(daysEnvelope, contains('xmlns:tns="http://soap.taskflow.com/"'));
      expect(daysEnvelope, contains('<tns:calculateDaysRemaining>'));
      expect(daysEnvelope, contains('<dueDate>2026-12-15</dueDate>'));

      final urgencyEnvelope =
          dataSource.buildUrgencyEnvelope(dueDate, TaskPriority.high);
      expect(urgencyEnvelope, contains('<tns:calculateUrgency>'));
      expect(urgencyEnvelope, contains('<dueDate>2026-12-15</dueDate>'));
      expect(urgencyEnvelope, contains('<priority>HIGH</priority>'));
    });

    test('calculateDaysRemaining parses unprefixed and prefixed return tags',
        () async {
      RequestOptions? capturedOptions;
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        capturedOptions = options;
        return ResponseBody.fromString(
          '''
          <S:Envelope xmlns:S="http://schemas.xmlsoap.org/soap/envelope/">
            <S:Body>
              <ns2:calculateDaysRemainingResponse xmlns:ns2="http://soap.taskflow.com/">
                <return>5</return>
              </ns2:calculateDaysRemainingResponse>
            </S:Body>
          </S:Envelope>
          ''',
          200,
          headers: {
            Headers.contentTypeHeader: ['text/xml; charset=utf-8'],
          },
        );
      });

      final dataSource = TaskSoapDataSource(dio: dio);
      final days = await dataSource.calculateDaysRemaining(
        DateTime(2026, 12, 10),
      );

      expect(days, 5);
      expect(capturedOptions?.uri.toString(), ApiConstants.soapUrl);
      expect(
        capturedOptions?.headers['Content-Type'],
        'text/xml; charset=utf-8',
      );
      expect(capturedOptions?.responseType, ResponseType.plain);
    });

    test('calculateUrgency parses namespace-prefixed ns2:return tag', () async {
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          '''
          <S:Envelope xmlns:S="http://schemas.xmlsoap.org/soap/envelope/">
            <S:Body>
              <ns2:calculateUrgencyResponse xmlns:ns2="http://soap.taskflow.com/">
                <ns2:return>URGENT</ns2:return>
              </ns2:calculateUrgencyResponse>
            </S:Body>
          </S:Envelope>
          ''',
          200,
        );
      });

      final dataSource = TaskSoapDataSource(dio: dio);
      final urgency = await dataSource.calculateUrgency(
        DateTime(2026, 12, 6),
        TaskPriority.high,
      );

      expect(urgency, 'URGENT');
    });

    test('getTaskUrgencyInfo combines daysRemaining and urgency', () async {
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        final body = options.data.toString();
        if (body.contains('calculateDaysRemaining')) {
          return ResponseBody.fromString(
            '<Envelope><Body><calculateDaysRemainingResponse><return>-2</return></calculateDaysRemainingResponse></Body></Envelope>',
            200,
          );
        }
        return ResponseBody.fromString(
          '<Envelope><Body><calculateUrgencyResponse><return>OVERDUE</return></calculateUrgencyResponse></Body></Envelope>',
          200,
        );
      });

      final dataSource = TaskSoapDataSource(dio: dio);
      final info = await dataSource.getTaskUrgencyInfo(
        DateTime(2026, 12, 2),
        TaskPriority.medium,
      );

      expect(info.daysRemaining, -2);
      expect(info.urgency, 'OVERDUE');
      expect(info.daysLabel, 'Overdue by 2d');
    });

    test('throws SoapException when backend returns SOAP Fault', () async {
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          '''
          <S:Envelope xmlns:S="http://schemas.xmlsoap.org/soap/envelope/">
            <S:Body>
              <S:Fault>
                <faultcode>S:Server</faultcode>
                <faultstring>Invalid date format. Expected yyyy-MM-dd.</faultstring>
              </S:Fault>
            </S:Body>
          </S:Envelope>
          ''',
          500,
        );
      });

      final dataSource = TaskSoapDataSource(dio: dio);

      expect(
        () => dataSource.calculateDaysRemaining(DateTime(2026, 12, 10)),
        throwsA(
          isA<SoapException>().having(
            (e) => e.message,
            'message',
            'Invalid date format. Expected yyyy-MM-dd.',
          ),
        ),
      );
    });

    test('throws SoapException on network error', () async {
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });

      final dataSource = TaskSoapDataSource(dio: dio);

      expect(
        () => dataSource.calculateDaysRemaining(DateTime(2026, 12, 10)),
        throwsA(isA<SoapException>()),
      );
    });
  });

  group('TaskUrgencyQuery', () {
    test('uses value equality for Riverpod family caching', () {
      const q1 = TaskUrgencyQuery(
        dueDate: '2026-12-15',
        priority: TaskPriority.high,
      );
      const q2 = TaskUrgencyQuery(
        dueDate: '2026-12-15',
        priority: TaskPriority.high,
      );
      const q3 = TaskUrgencyQuery(
        dueDate: '2026-12-16',
        priority: TaskPriority.high,
      );

      expect(q1, equals(q2));
      expect(q1.hashCode, equals(q2.hashCode));
      expect(q1, isNot(equals(q3)));
    });
  });
}
