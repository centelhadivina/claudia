import 'package:centelha_claudia/modules/auth/domain/repositories/password_recovery.dart';
import 'package:centelha_claudia/modules/auth/presentation/pages/password_recovery_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRecovery implements PasswordRecovery {
  String? email;
  String? password;
  bool disposed = false;

  @override
  Future<void> requestCode(String email) async {
    this.email = email;
  }

  @override
  Future<void> verifyCode(String email, String code) async {
    if (email != this.email || code != '012345') {
      throw RecoveryError.invalidCode;
    }
  }

  @override
  Future<void> changePassword(String password) async {
    this.password = password;
  }

  @override
  void dispose() => disposed = true;
}

void main() {
  testWidgets('Recuperação valida cada etapa e devolve o e-mail ao login', (
    tester,
  ) async {
    final service = FakeRecovery();
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<String>(
                  context: context,
                  builder: (_) => PasswordRecoveryDialog(
                    createRecovery: () => service,
                    initialEmail: '',
                  ),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    final fields = find.byType(TextFormField);
    await tap('Abrir');
    await tap('Enviar código');
    expect(service.email, isNull);
    await tester.enterText(fields, ' Teste@example.org ');
    await tap('Enviar código');
    expect(service.email, 'teste@example.org');
    await tester.enterText(fields, '123456');
    await tap('Verificar código');
    expect(find.textContaining('inválido ou expirado'), findsOneWidget);
    await tap('Alterar e-mail ou reenviar');
    await tap('Enviar código');
    await tester.enterText(fields, '012345');
    await tap('Verificar código');
    await tester.enterText(fields.first, 'abc');
    await tap('Salvar senha');
    expect(find.textContaining('6 a 128'), findsOneWidget);
    await tester.enterText(fields.first, 'novaSenha123');
    await tap('Salvar senha');
    expect(find.text('As senhas não coincidem'), findsOneWidget);
    expect(service.password, isNull);
    await tester.enterText(fields.last, 'novaSenha123');
    await tap('Salvar senha');
    expect(service.password, 'novaSenha123');
    expect(result, service.email);
    expect(service.disposed, isTrue);
  });
}
