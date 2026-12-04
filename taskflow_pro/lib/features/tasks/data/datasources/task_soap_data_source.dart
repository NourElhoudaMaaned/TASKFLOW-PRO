import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_urgency_info.dart';

class SoapException implements Exception {
  final String message;

  const SoapException(this.message);

  @override
  String toString() => message;
}

class TaskSoapDataSource {
  static const String _targetNamespace = 'http://soap.taskflow.com/';

  final Dio dio;
  final String soapUrl;

  TaskSoapDataSource({
    required this.dio,
    this.soapUrl = ApiConstants.soapUrl,
  });

  static String formatDueDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String mapPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'HIGH';
      case TaskPriority.medium:
        return 'MEDIUM';
      case TaskPriority.low:
        return 'LOW';
    }
  }

  Future<int> calculateDaysRemaining(DateTime dueDate) async {
    final formattedDate = formatDueDate(dueDate);
    final envelope = _buildEnvelope(
      operation: 'calculateDaysRemaining',
      parametersXml: '<dueDate>${_escapeXml(formattedDate)}</dueDate>',
    );

    final responseXml = await _postSoap(envelope);
    final rawValue = _extractReturn(responseXml);
    final parsed = int.tryParse(rawValue.trim());
    if (parsed == null) {
      throw const SoapException('Invalid daysRemaining value in SOAP response.');
    }
    return parsed;
  }

  Future<String> calculateUrgency(
    DateTime dueDate,
    TaskPriority priority,
  ) async {
    final formattedDate = formatDueDate(dueDate);
    final priorityValue = mapPriority(priority);
    final envelope = _buildEnvelope(
      operation: 'calculateUrgency',
      parametersXml:
          '<dueDate>${_escapeXml(formattedDate)}</dueDate>'
          '<priority>${_escapeXml(priorityValue)}</priority>',
    );

    final responseXml = await _postSoap(envelope);
    return _extractReturn(responseXml).trim();
  }

  Future<TaskUrgencyInfo> getTaskUrgencyInfo(
    DateTime dueDate,
    TaskPriority priority,
  ) async {
    final results = await Future.wait<dynamic>([
      calculateDaysRemaining(dueDate),
      calculateUrgency(dueDate, priority),
    ]);

    return TaskUrgencyInfo(
      daysRemaining: results[0] as int,
      urgency: results[1] as String,
    );
  }

  String buildDaysRemainingEnvelope(DateTime dueDate) {
    return _buildEnvelope(
      operation: 'calculateDaysRemaining',
      parametersXml:
          '<dueDate>${_escapeXml(formatDueDate(dueDate))}</dueDate>',
    );
  }

  String buildUrgencyEnvelope(DateTime dueDate, TaskPriority priority) {
    return _buildEnvelope(
      operation: 'calculateUrgency',
      parametersXml:
          '<dueDate>${_escapeXml(formatDueDate(dueDate))}</dueDate>'
          '<priority>${_escapeXml(mapPriority(priority))}</priority>',
    );
  }

  String _buildEnvelope({
    required String operation,
    required String parametersXml,
  }) {
    return '''<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tns="$_targetNamespace"><soapenv:Header/><soapenv:Body><tns:$operation>$parametersXml</tns:$operation></soapenv:Body></soapenv:Envelope>''';
  }

  Future<String> _postSoap(String envelope) async {
    try {
      final response = await dio.post<String>(
        soapUrl,
        data: envelope,
        options: Options(
          headers: const {
            'Content-Type': 'text/xml; charset=utf-8',
            'Accept': 'text/xml, application/xml',
            'SOAPAction': '',
          },
          responseType: ResponseType.plain,
        ),
      );

      final body = response.data ?? '';
      _throwIfSoapFault(body);
      return body;
    } on SoapException {
      rethrow;
    } on DioException catch (e) {
      final responseBody = e.response?.data?.toString() ?? '';
      if (responseBody.isNotEmpty) {
        _throwIfSoapFault(responseBody);
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const SoapException(
          'Network error while calling SOAP service.',
        );
      }

      throw SoapException(
        'SOAP request failed (HTTP ${e.response?.statusCode ?? 'unknown'}).',
      );
    }
  }

  void _throwIfSoapFault(String xml) {
    final faultMatch = RegExp(
      r'<(?:[a-zA-Z0-9_-]+:)?faultstring(?:\s[^>]*)?>([\s\S]*?)<\/(?:[a-zA-Z0-9_-]+:)?faultstring>',
      caseSensitive: false,
    ).firstMatch(xml);

    if (faultMatch != null) {
      final message = _unescapeXml(faultMatch.group(1)?.trim() ?? '');
      throw SoapException(message.isEmpty ? 'SOAP Fault' : message);
    }
  }

  String _extractReturn(String xml) {
    final returnMatch = RegExp(
      r'<(?:[a-zA-Z0-9_-]+:)?return(?:\s[^>]*)?>([\s\S]*?)<\/(?:[a-zA-Z0-9_-]+:)?return>',
      caseSensitive: false,
    ).firstMatch(xml);

    if (returnMatch == null) {
      throw const SoapException('SOAP response is invalid.');
    }

    return _unescapeXml(returnMatch.group(1) ?? '');
  }

  String _escapeXml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  String _unescapeXml(String input) {
    return input
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&');
  }
}
