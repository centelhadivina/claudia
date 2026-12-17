import 'package:centelha_claudia/core/di/injection_container.dart' as di;
import 'package:centelha_claudia/modules/auth/domain/repositories/auth_repository.dart';
import 'package:centelha_claudia/modules/auth/domain/repositories/password_recovery.dart';
import 'package:centelha_claudia/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:centelha_claudia/modules/auth/presentation/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements AuthRepository {}

class _Recovery extends Fake implements PasswordRecovery {
  @override
  void dispose() {}
}

void main() {
  testWidgets('Login abre a recuperação e preserva o cadastro ao cancelar', (
    tester,
  ) async {
    di.sl.registerFactory<PasswordRecovery>(_Recovery.new);
    addTearDown(() => di.sl.unregister<PasswordRecovery>());
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(repository: _Repository()),
        child: const MaterialApp(home: LoginPage()),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, '12345');
    await tester.tap(find.text('Esqueci minha senha'));
    await tester.pumpAndSettle();
    expect(find.text('E-mail cadastrado'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      isEmpty,
    );
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('12345'), findsOneWidget);
    expect(find.text('Recuperar senha'), findsNothing);
  });
}
