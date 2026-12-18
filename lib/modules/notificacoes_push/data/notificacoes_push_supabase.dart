import '../../../core/services/supabase_service.dart';

class PushNotificationStats {
  const PushNotificationStats({
    required this.totalDevices,
    required this.android,
    required this.iosPwa,
    required this.desktop,
  });

  final int totalDevices;
  final int android;
  final int iosPwa;
  final int desktop;

  factory PushNotificationStats.fromJson(Map<String, dynamic> json) =>
      PushNotificationStats(
        totalDevices: _readCount(json, 'total_devices'),
        android: _readCount(json, 'android'),
        iosPwa: _readCount(json, 'ios_pwa'),
        desktop: _readCount(json, 'desktop'),
      );
}

class PushNotificationHistory {
  const PushNotificationHistory({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.targetType,
    required this.sentCount,
    required this.failedCount,
    required this.createdAt,
    this.targetValue,
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final String targetType;
  final String? targetValue;
  final int sentCount;
  final int failedCount;
  final DateTime createdAt;

  factory PushNotificationHistory.fromJson(Map<String, dynamic> json) =>
      PushNotificationHistory(
        id: json['id'].toString(),
        title: json['title'] as String,
        body: json['body'] as String,
        category: json['category'] as String,
        targetType: json['target_type'] as String,
        targetValue: json['target_value'] as String?,
        sentCount: _readCount(json, 'sent_count'),
        failedCount: _readCount(json, 'failed_count'),
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );
}

class PushNotificationResult {
  const PushNotificationResult({
    required this.totalTargets,
    required this.sentCount,
    required this.failedCount,
    required this.cleanedStale,
  });

  final int totalTargets;
  final int sentCount;
  final int failedCount;
  final int cleanedStale;

  factory PushNotificationResult.fromJson(Map<String, dynamic> json) {
    if (json['success'] != true) {
      throw StateError('A Edge Function não confirmou o envio.');
    }

    return PushNotificationResult(
      totalTargets: _readCount(json, 'total_targets'),
      sentCount: _readCount(json, 'sent_count'),
      failedCount: _readCount(json, 'failed_count'),
      cleanedStale: _readCount(json, 'cleaned_stale'),
    );
  }
}

class NotificacoesPushSupabase {
  NotificacoesPushSupabase(this._service);

  final SupabaseService _service;

  Future<PushNotificationStats> carregarEstatisticas() async {
    final response = await _service.client.rpc('app_push_stats');
    if (response is! Map) {
      throw const FormatException('Formato inválido nas estatísticas de push.');
    }
    return PushNotificationStats.fromJson(Map<String, dynamic>.from(response));
  }

  Future<List<PushNotificationHistory>> carregarHistorico() async {
    final response = await _service.client
        .from('app_notifications')
        .select(
          'id,title,body,category,target_type,target_value,sent_count,failed_count,created_at',
        )
        .order('created_at', ascending: false)
        .limit(50);
    return response
        .map(
          (row) =>
              PushNotificationHistory.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  Future<PushNotificationResult> enviar({
    required String title,
    required String body,
    required String category,
    required String targetType,
    String? targetValue,
    required String route,
  }) async {
    final response = await _service.client.functions.invoke(
      'send-push-notification',
      body: {
        'title': title,
        'body': body,
        'category': category,
        'target_type': targetType,
        'target_value': targetValue,
        'route': route,
      },
    );
    if (response.data is! Map) {
      throw const FormatException('Resposta inválida ao enviar a notificação.');
    }
    return PushNotificationResult.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}

int _readCount(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  throw FormatException('Valor inválido para "$key" na resposta do Supabase.');
}
