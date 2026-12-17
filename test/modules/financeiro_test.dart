import 'package:centelha_claudia/core/navigation/app_menus.dart';
import 'package:centelha_claudia/modules/auth/domain/entities/usuario_sistema.dart';
import 'package:centelha_claudia/modules/financeiro/domain/financeiro.dart';
import 'package:centelha_claudia/modules/financeiro/presentation/financeiro_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final periodo = Competencia(
  ano: 2026,
  hoje: DateTime(2026, 9, 12),
  dia: 10,
  mensalidade: 10005,
);
ContaMembro conta({String nome = 'João Silva', Competencia? config}) =>
    ContaMembro(
      id: 'a',
      matricula: '01',
      nome: nome,
      inicio: DateTime(2026, 7, 20),
      periodo: config ?? periodo,
    );

class Dados extends Fake implements FinanceiroRepository {
  ContaMembro registro = conta();
  @override
  Future<PainelFinanceiro> listar(int ano) async => (
    periodo: periodo,
    contas: [
      registro,
      conta(nome: 'Maria'),
    ],
  );
  @override
  Future<bool> salvar(ContaMembro c) async {
    registro = c;
    return true;
  }

  @override
  bool get pushConfigurado => false;
  @override
  Future<String?> celular(String membro) async => null;
}

void main() {
  test('Menu e autorização distinguem financeiro de administrador', () {
    final item = AppMenus.menuItems.singleWhere(
      (i) => i.route == '/financeiro',
    );
    for (final nivel in NivelAcesso.values) {
      expect(item.temPermissao(nivel), nivel == NivelAcesso.nivel4);
      expect(item.temPermissao(nivel, financeiro: true), isTrue);
    }
    const usuario = UsuarioSistema(
      id: 'u',
      nome: 'Ana',
      login: 'ana',
      email: 'a',
      nivelAcesso: NivelAcesso.nivel1,
      financeiro: true,
    );
    expect(usuario.podeVerFinanceiro, isTrue);
    expect(usuario.temPermissao(NivelAcesso.nivel2), isFalse);
  });
  test(
    'Entrada em julho, meses anteriores pagos e meses futuros sem débito',
    () {
      final c = conta();
      expect(c.situacoes.take(6), everyElement(SituacaoMes.pago));
      expect(c.situacoes.skip(6).take(3), everyElement(SituacaoMes.aberto));
      expect(c.situacoes.skip(9), everyElement(SituacaoMes.futuro));
      expect(c.total, 30015);
      expect(c.corresponde('joao', SituacaoAnual.aberto), isTrue);
      expect(c.corresponde('joao', SituacaoAnual.acordo), isFalse);
    },
  );
  test(
    'Soma anteriores, em aberto e acordo em centavos, com prioridade ao aberto',
    () {
      final meses = List<SituacaoMes?>.filled(12, SituacaoMes.pago);
      expect(conta().ajustar(0, meses).status, SituacaoAnual.pago);
      meses[10] = SituacaoMes.futuro;
      expect(conta().ajustar(0, meses).status, SituacaoAnual.futuro);
      meses[0] = SituacaoMes.acordo;
      expect(conta().ajustar(0, meses).status, SituacaoAnual.acordo);
      meses[3] = SituacaoMes.aberto;
      final c = conta().ajustar(1055, meses);
      expect(c.total, 21065);
      expect(c.status, SituacaoAnual.aberto);
      expect(lerCentavos('10,55'), 1055);
      expect(lerCentavos('0.1'), 10);
      expect(lerCentavos('-1'), isNull);
      expect(lerCentavos('5,009'), isNull);
    },
  );
  test('Vencimento 31 em fevereiro e mensalidade pendente', () {
    final p = Competencia(ano: 2028, hoje: DateTime(2028, 2, 29), dia: 31);
    expect(p.padrao(DateTime(2026), 2), SituacaoMes.futuro);
    expect(p.padrao(DateTime(2026), 3), SituacaoMes.futuro);
    expect(conta(config: p).total, isNull);
  });
  test('Corte da tesouraria, vencimento no dia 11 e ajuste retroativo', () {
    ContaMembro exemplo(int dia) => ContaMembro(
      id: 'u',
      matricula: '001',
      nome: 'Lu',
      inicio: DateTime(2026, 9, 24),
      pagoAte: DateTime(2027, 1, 31),
      periodo: Competencia(
        ano: 2027,
        hoje: DateTime(2027, 2, dia),
        mensalidade: 8000,
      ),
    );
    expect(exemplo(11).situacoes.first, SituacaoMes.pago);
    expect(exemplo(11).total, 0);
    expect(exemplo(12).total, 8000);
    final c = exemplo(12);
    final editado = c.ajustar(
      100,
      List.of(c.ajustes)..[0] = SituacaoMes.aberto,
      emNegociacao: true,
    );
    expect(editado.total, 16100);
    expect(editado.status, SituacaoAnual.negociando);
    expect(const Acordo([1, 2], 16000, 3).valores, [5334, 5333, 5333]);
  });
  Future<void> tocar(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Lista, filtra, edita só a pessoa escolhida e prepara boleto manual',
    (t) async {
      final dados = Dados();
      t.view.physicalSize = const Size(1440, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(MaterialApp(home: PainelMensalidades(repo: dados)));
      await t.pumpAndSettle();
      expect(find.text('Maria'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'joao');
      await t.pumpAndSettle();
      expect(find.text('Maria'), findsNothing);
      await tocar(t, find.byTooltip('Editar'));
      await t.enterText(find.byType(TextFormField).last, '1,50');
      await t.pumpAndSettle();
      await tocar(t, find.text('Salvar'));
      expect(dados.registro.anteriores, 150);
      await tocar(t, find.byTooltip('Enviar boleto'));
      expect(find.textContaining('linha digitável'), findsOneWidget);
      expect(find.text('Push ainda não configurado.'), findsOneWidget);
    },
  );
  testWidgets('O acordo soma somente os meses marcados e divide as parcelas', (
    t,
  ) async {
    await t.pumpWidget(MaterialApp(home: PainelMensalidades(repo: Dados())));
    await t.pumpAndSettle();
    await tocar(t, find.byTooltip('Acordo').first);
    expect(find.textContaining('Total do acordo · R\$ 300,15'), findsOneWidget);
    await tocar(t, find.widgetWithText(FilterChip, 'Jul'));
    await t.enterText(find.byType(TextFormField).last, '2');
    await t.pumpAndSettle();
    expect(find.text('2 × R\$ 100,05'), findsOneWidget);
  });
  testWidgets('Lista em celular com matrícula e ações fixas', (t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(home: PainelMensalidades(repo: Dados())));
    await t.pumpAndSettle();
    expect(find.textContaining('João Silva'), findsOneWidget);
    expect(find.byTooltip('Editar'), findsNWidgets(2));
  });
}
