import 'package:flutter_test/flutter_test.dart';
import 'package:centelha_claudia/modules/notificacoes_push/data/notificacoes_push_supabase.dart';

void main() {
  group('PushNotificationStats', () {
    test('lê os contadores de dispositivos retornados pela RPC', () {
      final stats = PushNotificationStats.fromJson({
        'total_devices': 12,
        'android': 5,
        'ios_pwa': 4,
        'desktop': 3,
      });

      expect(stats.totalDevices, 12);
      expect(stats.android, 5);
      expect(stats.iosPwa, 4);
      expect(stats.desktop, 3);
    });

    test('não aceita valores ausentes ou inválidos nos contadores', () {
      expect(
        () => PushNotificationStats.fromJson({
          'total_devices': 12,
          'android': '5',
          'ios_pwa': 4,
          'desktop': 3,
        }),
        throwsFormatException,
      );
    });
  });

  group('PushNotificationResult', () {
    test('retém alvos, envios e falhas confirmados pela função', () {
      final result = PushNotificationResult.fromJson({
        'success': true,
        'total_targets': 10,
        'sent_count': 8,
        'failed_count': 2,
        'cleaned_stale': 1,
      });

      expect(result.totalTargets, 10);
      expect(result.sentCount, 8);
      expect(result.failedCount, 2);
      expect(result.cleanedStale, 1);
    });

    test('não trata resposta sem confirmação como envio concluído', () {
      expect(
        () => PushNotificationResult.fromJson({
          'success': false,
          'total_targets': 0,
          'sent_count': 0,
          'failed_count': 0,
          'cleaned_stale': 0,
        }),
        throwsStateError,
      );
    });
  });
}
