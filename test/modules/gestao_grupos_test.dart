import 'package:centelha_claudia/modules/grupos/domain/tipo_grupo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:centelha_claudia/modules/grupos/data/datasources/gestao_grupo_datasource.dart';
import 'package:centelha_claudia/modules/grupos/data/repositories/gestao_grupo_repository.dart';
import 'package:centelha_claudia/modules/grupos/presentation/controllers/gestao_grupo_controller.dart';
import 'package:centelha_claudia/modules/grupos/presentation/pages/gerenciar_grupos_page.dart';

import 'package:centelha_claudia/modules/grupos/presentation/pages/relatorios_grupos_page.dart';

class Dados extends Fake implements GestaoGrupoDatasource {
  Dados(this.categoria);
  @override
  final TipoGrupo categoria;
  @override
  String get tipo => categoria.codigo;
  late final lista = <Registro>[
    {'id': 'a', 'nome': 'Paz', 'tipo': tipo},
  ];
  final links = <Registro>[];
  @override
  Future<List<Registro>> grupos() async => lista;
  @override
  Future<List<Registro>> pessoas() async => [
    {'id': '1', 'nome': 'Ana', 'cadastro': '001', 'status': 'MEMBRO ATIVO'},
    {'id': '2', 'nome': 'Bia', 'status': 'EXCLUÍDO'},
  ];
  @override
  Future<List<Registro>> vinculos() async => links;
  @override
  Future<void> salvarGrupo(String? id, String nome, String descricao) async {
    if (id == null) {
      lista.add({'id': 'b', 'nome': nome, 'tipo': tipo});
    } else {
      lista.firstWhere((g) => g['id'] == id)['nome'] = nome;
    }
  }

  @override
  Future<void> excluirGrupo(String id) async =>
      lista.removeWhere((g) => g['id'] == id);
  @override
  Future<void> salvarVinculo(
    String grupo,
    String? id,
    Registro pessoa,
    String funcao,
    String? atividade,
  ) async {
    if (id != null) {
      links.single['funcao'] = funcao;
      return;
    }
    links.add({
      'id': 'v',
      'grupo_id': grupo,
      'membro_id': pessoa['id'],
      'funcao': funcao,
      'grupos': lista.first,
    });
  }

  @override
  Future<void> remover(String grupo, String id) async =>
      links.removeWhere((v) => v['grupo_id'] == grupo && v['id'] == id);
}

void main() {
  for (final tipo in TipoGrupo.values) {
    group(tipo.titulo, () {
      late Dados dados;
      late GestaoGrupoController c;
      setUp(() {
        dados = Dados(tipo);
        c = Get.put(
          GestaoGrupoController(GestaoGrupoRepository(dados)),
          tag: tipo.codigo,
        );
      });
      tearDown(() => Get.reset());
      Future<void> tocar(WidgetTester t, Finder f) async {
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      testWidgets('Relatório usa os vínculos e as colunas do tipo de grupo', (
        t,
      ) async {
        await dados.salvarVinculo(
          'a',
          null,
          (await dados.pessoas()).first,
          tipo.funcaoPadrao,
          null,
        );
        await t.pumpWidget(MaterialApp(home: RelatoriosGruposPage(tipo)));
        await t.pumpAndSettle();
        await tocar(t, find.text('Gerar Relatório'));
        expect(find.text('Ana'), findsOneWidget);
        expect(
          find.text('Atividade'),
          tipo.temAtividade ? findsOneWidget : findsNothing,
        );
      });

      testWidgets('Administrador cria, edita e exclui grupo com confirmação', (
        t,
      ) async {
        await t.pumpWidget(
          MaterialApp(home: PainelGrupos(tipo: tipo, admin: true)),
        );
        await t.pumpAndSettle();
        await tocar(t, find.text('Criar grupo'));
        await t.enterText(find.byType(TextFormField).at(1), 'Luz');
        await tocar(t, find.text('Salvar'));
        await tocar(t, find.text('Luz'));
        await tocar(t, find.text('Editar grupo'));
        await t.enterText(find.byType(TextFormField).at(1), 'União');
        await tocar(t, find.text('Salvar'));
        expect(find.text('União'), findsOneWidget);
        await tocar(t, find.text('Excluir grupo'));
        expect(dados.lista, hasLength(2));
        await tocar(t, find.text('Excluir'));
        expect(dados.lista, hasLength(1));
      });
      testWidgets(
        'Secretaria gerencia vínculos sem excluir grupo ou cadastro',
        (t) async {
          await t.pumpWidget(
            MaterialApp(home: PainelGrupos(tipo: tipo, admin: false)),
          );
          await t.pumpAndSettle();
          await tocar(t, find.text('Paz'));
          expect(find.text('Excluir grupo'), findsNothing);
          expect(c.disponiveis('a'), hasLength(1));
          await tocar(t, find.text('Adicionar membro'));
          expect(
            find.text('Atividade espiritual'),
            tipo.temAtividade ? findsOneWidget : findsNothing,
          );
          await t.enterText(find.byType(TextFormField).last, 'Ana');
          await t.pumpAndSettle();
          await tocar(t, find.text('001 · Ana'));
          await tocar(t, find.text('Salvar'));
          expect(c.disponiveis('a'), isEmpty);
          expect(c.disponiveis('b'), hasLength(1));
          await tocar(t, find.byTooltip('Editar membro'));
          await tocar(t, find.text(tipo.funcaoPadrao).last);
          await tocar(t, find.text('Líder').last);
          await tocar(t, find.text('Salvar'));
          expect(c.filtrar(funcao: 'Líder'), hasLength(1));
          await tocar(t, find.byTooltip('Remover membro'));
          await tocar(t, find.text('Remover'));
          expect(c.membros, isEmpty);
          expect(c.disponiveis('a'), hasLength(1));
        },
      );
    });
  }
}
