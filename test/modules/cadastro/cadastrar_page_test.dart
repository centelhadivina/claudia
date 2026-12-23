import 'package:centelha_claudia/modules/auth/domain/entities/usuario_sistema.dart';
import 'package:centelha_claudia/modules/auth/domain/repositories/auth_repository.dart';
import 'package:centelha_claudia/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:centelha_claudia/modules/auth/presentation/bloc/auth_state.dart';
import 'package:centelha_claudia/modules/cadastro/data/datasources/usuario_datasource.dart';
import 'package:centelha_claudia/modules/cadastro/data/models/usuario_model.dart';
import 'package:centelha_claudia/modules/cadastro/presentation/controllers/cadastro_controller.dart';
import 'package:centelha_claudia/modules/cadastro/presentation/pages/cadastrar_page.dart';
import 'package:centelha_claudia/modules/organizacao/data/datasources/nucleo_datasource.dart';
import 'package:centelha_claudia/modules/organizacao/domain/entities/nucleo.dart';
import 'package:centelha_claudia/modules/organizacao/presentation/controllers/nucleo_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _AuthRepository extends Fake implements AuthRepository {}

class _UsuarioDatasource extends Fake implements UsuarioDatasource {
  @override
  Future<List<UsuarioModel>> getUsuarios() async => [];
}

class _NucleoDatasource extends Fake implements NucleoSupabaseDatasource {
  @override
  Future<List<Nucleo>> getTodos({bool? apenasAtivos}) async => const [
    Nucleo(cod: '07', sigla: 'REAL', nome: 'Núcleo Real'),
    Nucleo(cod: '08', sigla: 'INAT', nome: 'Núcleo Inativo', ativo: false),
  ];
}

class _AuthenticatedAuthBloc extends AuthBloc {
  _AuthenticatedAuthBloc() : super(repository: _AuthRepository()) {
    emit(
      const AuthAuthenticated(
        UsuarioSistema(
          id: 'test',
          nome: 'Cinthia Dutra',
          login: 'cinthia',
          email: 'cinthia@example.com',
          nivelAcesso: NivelAcesso.nivel4,
        ),
      ),
    );
  }
}

void main() {
  late _AuthenticatedAuthBloc authBloc;

  setUp(() {
    authBloc = _AuthenticatedAuthBloc();
    Get.put(CadastroController(_UsuarioDatasource()));
    Get.put(NucleoController(_NucleoDatasource()));
  });

  tearDown(() async {
    await authBloc.close();
    Get.reset();
  });

  testWidgets('mantém os dados preenchidos ao trocar de aba', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: const GetMaterialApp(home: CadastrarPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Pessoa teste');
    await tester.tap(find.text('Contato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dados pessoais'));
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextFormField>(
      find.byType(TextFormField).first,
    );
    expect(nameField.controller?.text, 'Pessoa teste');
  });

  testWidgets('usa somente núcleos ativos cadastrados', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: const GetMaterialApp(home: CadastrarPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Núcleo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    expect(find.text('07 - Núcleo Real'), findsOneWidget);
    expect(find.text('08 - Núcleo Inativo'), findsNothing);
    expect(find.text('Núcleo Centro'), findsNothing);
  });

  testWidgets('valida todas as abas e identifica a primeira com erro', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: const GetMaterialApp(home: CadastrarPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Batismo'));
    await tester.pumpAndSettle();
    expect(find.text('Data de batismo'), findsOneWidget);

    await tester.tap(find.text('Responsável'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar cadastro'));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Nome completo *'), findsOneWidget);
    expect(find.text('Campo obrigatório'), findsWidgets);
  });

  testWidgets('adapta o cadastro e permite abrir o menu no celular', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: const GetMaterialApp(home: CadastrarPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Importar dados'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'antes de abrir o menu');
    await tester.tap(find.byTooltip('Abrir ou recolher menu'));
    await tester.pumpAndSettle();

    expect(find.text('Centelha Divina'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'depois de abrir o menu');
  });
}
