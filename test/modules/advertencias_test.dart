import 'package:centelha_claudia/modules/advertencias/domain/advertencia.dart';
import 'package:centelha_claudia/modules/advertencias/presentation/advertencias_page.dart';
import 'package:centelha_claudia/modules/advertencias/presentation/ocorrencia_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class Repositorio extends Fake implements AdvertenciasRepository {
  final agora = DateTime.utc(2026, 12, 17);
  bool bloqueado = false;
  String filtro = '', trecho = '', status = 'NOTIFICAR';
  int pontos = 7;
  TipoOcorrencia tipo = TipoOcorrencia.advertencia;
  int inclusoes = 0;
  @override
  bool get notificacoesConfiguradas => false;
  @override
  Future<Pessoa?> buscar(String cadastro) async =>
      cadastro == '123' ? (id: '1', cadastro: '123', nome: 'Ana Lima') : null;
  @override
  Future<void> incluir(
    Pessoa pessoa,
    TipoOcorrencia tipo,
    int pontos,
    String motivo,
    String responsavel,
    String status,
  ) async {
    inclusoes++;
    this.tipo = tipo;
    this.pontos = pontos;
    this.status = status;
  }

  @override
  Future<bool> editar(Advertencia atual, int pontos, String status) async {
    this.pontos = pontos;
    this.status = status;
    return true;
  }

  @override
  Future<List<Revisao>> historico(String id) async => [
    (versao: 1, pontos: 7, status: 'NOTIFICAR', data: agora),
  ];
  @override
  Future<List<Advertencia>> listar(
    String cadastro,
    String nome,
    int pagina,
  ) async {
    filtro = cadastro;
    trecho = nome;
    return [
      Advertencia.fromJson({
        'id': 'a',
        'cadastro': '123',
        'nome': 'Ana Lima',
        'motivo': 'Motivo original',
        'responsavel': 'Maria',
        'status': status,
        'situacao': 'AMARELO',
        'tipo': tipo.codigo,
        'criado_em': DateTime.now().toUtc().toIso8601String(),
        'data_local': '2026-12-17',
        'pontos': pontos,
        'pontos_ano': 7,
        'versao': 1,
        'editavel': !bloqueado,
      }),
    ];
  }
}

void main() {
  late Repositorio repo;
  setUp(() => repo = Repositorio());
  Future<void> abrir(WidgetTester t, {bool nova = false}) async {
    await t.pumpWidget(
      MaterialApp(
        home: ListaAdvertencias(repo: repo, responsavel: 'Maria', nova: nova),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  test(
    'Prazo inclui o instante anterior a 30 dias e bloqueia o limite',
    () async {
      final a = (await repo.listar('', '', 0)).single;
      final limite = a.criadoEm.add(const Duration(days: 30));
      expect(a.podeEditar(limite.subtract(const Duration(seconds: 1))), isTrue);
      expect(a.podeEditar(limite), isFalse);
    },
  );
  testWidgets(
    'Inclusão valida cadastro e carrega o nome antes de salvar a suspensão',
    (t) async {
      await abrir(t, nova: true);
      final campos = find.descendant(
        of: find.byType(OcorrenciaDialog),
        matching: find.byType(TextFormField),
      );
      await t.enterText(campos.first, '9');
      await tocar(t, find.text('Buscar cadastro'));
      expect(find.text('Cadastro não encontrado.'), findsOneWidget);
      expect(repo.inclusoes, 0);
      await t.enterText(campos.first, '123');
      await tocar(t, find.text('Buscar cadastro'));
      expect(find.text('Ana Lima'), findsOneWidget);
      await tocar(t, find.text('Advertência').last);
      await tocar(t, find.text('Suspensão').last);
      await t.enterText(campos.at(1), 'Motivo de teste');
      await t.enterText(campos.last, '2');
      await tocar(t, find.text('Salvar'));
      expect(repo.inclusoes, 1);
      expect(repo.status, 'SUSPENSO');
      expect(repo.tipo, TipoOcorrencia.suspensao);
      expect(repo.pontos, 2);
    },
  );
  testWidgets(
    'Cadastro e nome filtram a lista, edição permite apenas pontos e status',
    (t) async {
      await abrir(t);
      await t.enterText(find.byType(TextField).first, '123');
      await t.enterText(find.byType(TextField).last, 'Lim');
      await tocar(t, find.text('Filtrar'));
      expect((repo.filtro, repo.trecho), ('123', 'Lim'));
      expect(find.textContaining('7 pts · AMARELO'), findsOneWidget);
      await tocar(t, find.byTooltip('Editar pontos e status'));
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      await t.enterText(find.byType(TextFormField), '4');
      await tocar(t, find.text('NOTIFICAR').last);
      await tocar(t, find.text('REVISAO').last);
      await tocar(t, find.text('Salvar'));
      expect(repo.pontos, 4);
      expect(repo.status, 'REVISAO');
      expect(find.text('Motivo original'), findsOneWidget);
    },
  );
  testWidgets('Após o prazo mantém histórico e não simula envio', (t) async {
    repo.bloqueado = true;
    await abrir(t);
    expect(find.byTooltip('Editar pontos e status'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    await tocar(t, find.byTooltip('Histórico de alterações'));
    expect(find.textContaining('Inclusão ·'), findsOneWidget);
    await tocar(t, find.text('Fechar'));
    await tocar(t, find.byTooltip('Enviar SMS ou push'));
    expect(find.textContaining('Envio ainda não configurado'), findsOneWidget);
    expect(repo.status, 'NOTIFICAR');
  });
}
