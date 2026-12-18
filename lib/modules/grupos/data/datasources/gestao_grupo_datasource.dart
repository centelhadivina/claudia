import '../../domain/tipo_grupo.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/supabase_service.dart';

typedef Registro = Map<String, dynamic>;

class GestaoGrupoDatasource {
  GestaoGrupoDatasource(this.service, this.categoria);
  final SupabaseService service;
  final TipoGrupo categoria;
  String get tipo => categoria.codigo;
  String get semGrupo => '${categoria.prefixo}_sem_grupo';

  Future<List<Registro>> grupos() async => service.client
      .from('grupos')
      .select('id,nome,descricao,tipo')
      .inFilter('tipo', [
        tipo,
        if (categoria.temAtividade) 'atividade_espiritual',
      ])
      .eq('ativo', true)
      .neq('id', semGrupo)
      .order('nome');

  Future<List<Registro>> _paginar(
    Future<List<Registro>> Function(int inicio, int fim) ler,
  ) async {
    final rows = <Registro>[];
    while (true) {
      final lote = await ler(rows.length, rows.length + 499);
      rows.addAll(lote);
      if (lote.length < 500) return rows;
    }
  }

  Future<List<Registro>> pessoas() => _paginar(
    (a, b) => service.client
        .from('membros_historico')
        .select('id,cadastro,nome,nucleo,status')
        .order('nome')
        .order('id')
        .range(a, b),
  );
  Future<List<Registro>> vinculos() => _paginar(
    (a, b) => service.client
        .from('grupo_membros')
        .select(
          'id,grupo_id,membro_id,membro_nome,atividade_espiritual,funcao,updated_at,grupos!inner(nome,tipo,ativo)',
        )
        .eq('grupos.tipo', tipo)
        .eq('grupos.ativo', true)
        .eq('ativo', true)
        .neq('grupo_id', semGrupo)
        .order('id')
        .range(a, b),
  );

  Future<List<Registro>> vinculosDoMembro(String membroId) async {
    final response = await service.client
        .from('grupo_membros')
        .select(
          'id,grupo_id,membro_id,membro_nome,nucleo,funcao,atividade_espiritual,ativo,data_saida,grupos!inner(id,nome,tipo,ativo)',
        )
        .eq('membro_id', membroId)
        .eq('grupos.ativo', true)
        .inFilter(
          'grupos.tipo',
          TipoGrupo.values.map((tipo) => tipo.codigo).toList(),
        )
        .order('grupo_id');

    return (response as List).cast<Registro>();
  }

  Future<void> sincronizarVinculosDoMembro({
    required String membroId,
    required String membroNome,
    required String nucleo,
    required Map<TipoGrupo, Set<String>> gruposSelecionados,
  }) async {
    final idsSelecionados = gruposSelecionados.values
        .expand((ids) => ids)
        .toSet();

    final gruposNoBanco = <String, Registro>{};
    if (idsSelecionados.isNotEmpty) {
      final response = await service.client
          .from('grupos')
          .select('id,tipo,ativo')
          .inFilter('id', idsSelecionados.toList());
      for (final grupo in (response as List).cast<Registro>()) {
        gruposNoBanco[grupo['id'] as String] = grupo;
      }

      for (final entrada in gruposSelecionados.entries) {
        for (final id in entrada.value) {
          final grupo = gruposNoBanco[id];
          if (grupo == null ||
              grupo['tipo'] != entrada.key.codigo ||
              grupo['ativo'] != true) {
            throw StateError(
              'Um dos grupos selecionados não está mais disponível.',
            );
          }
        }
      }
    }

    final vinculosAtuais = await vinculosDoMembro(membroId);
    final vinculosPorGrupo = {
      for (final vinculo in vinculosAtuais)
        vinculo['grupo_id'] as String: vinculo,
    };
    final novosVinculos = <Registro>[];
    final atualizacoes = <Registro>[];

    for (final tipo in TipoGrupo.values) {
      for (final grupoId in gruposSelecionados[tipo] ?? const <String>{}) {
        final atual = vinculosPorGrupo[grupoId];
        if (atual == null) {
          novosVinculos.add({
            'grupo_id': grupoId,
            'membro_id': membroId,
            'membro_nome': membroNome,
            'nucleo': nucleo,
            'funcao': tipo.funcaoPadrao,
            'atividade_espiritual': null,
          });
        } else if (atual['ativo'] != true ||
            atual['membro_nome'] != membroNome ||
            atual['nucleo'] != nucleo) {
          atualizacoes.add({
            'id': atual['id'],
            'ativo': true,
            'data_saida': null,
            'membro_nome': membroNome,
            'nucleo': nucleo,
          });
        }
      }
    }

    if (novosVinculos.isNotEmpty) {
      await service.client.from('grupo_membros').insert(novosVinculos);
    }
    for (final atualizacao in atualizacoes) {
      final id = atualizacao.remove('id');
      await service.client
          .from('grupo_membros')
          .update(atualizacao)
          .eq('id', id);
    }

    final tiposPorCodigo = {
      for (final tipo in TipoGrupo.values) tipo.codigo: tipo,
    };
    final idsParaRemover = <String>[];
    for (final vinculo in vinculosAtuais) {
      if (vinculo['ativo'] != true) continue;

      final grupo = vinculo['grupos'] as Map<String, dynamic>;
      final tipo = tiposPorCodigo[grupo['tipo']];
      if (tipo == null ||
          (gruposSelecionados[tipo] ?? const <String>{}).contains(
            vinculo['grupo_id'],
          )) {
        continue;
      }

      idsParaRemover.add(vinculo['id'] as String);
    }

    if (idsParaRemover.isNotEmpty) {
      await service.client
          .from('grupo_membros')
          .delete()
          .inFilter('id', idsParaRemover);
    }
  }

  Future<void> salvarGrupo(String? id, String nome, String descricao) async {
    final dados = {'nome': nome.trim(), 'descricao': descricao.trim()};
    final tabela = service.client.from('grupos');
    if (id == null) {
      await tabela.insert({
        ...dados,
        'tipo': tipo,
        'id': '${categoria.prefixo}_${const Uuid().v4()}',
      });
    } else {
      await tabela
          .update(dados)
          .eq('tipo', tipo)
          .eq('id', id)
          .select('id')
          .single();
    }
  }

  Future<void> excluirGrupo(String id) async {
    await service.client
        .from('grupos')
        .delete()
        .eq('tipo', tipo)
        .eq('id', id)
        .neq('id', semGrupo)
        .select('id')
        .single();
  }

  Future<void> salvarVinculo(
    String grupo,
    String? id,
    Registro pessoa,
    String funcao,
    String? atividade,
  ) async {
    final tabela = service.client.from('grupo_membros');
    final dados = {'funcao': funcao, 'atividade_espiritual': atividade};
    if (id == null) {
      await tabela.insert({
        ...dados,
        'grupo_id': grupo,
        'membro_id': pessoa['id'],
        'membro_nome': pessoa['nome'],
        'nucleo': pessoa['nucleo'] ?? '',
      });
    } else {
      await tabela
          .update(dados)
          .eq('grupo_id', grupo)
          .eq('id', id)
          .select('id')
          .single();
    }
  }

  Future<void> remover(String grupo, String id) async {
    await service.client
        .from('grupo_membros')
        .delete()
        .eq('grupo_id', grupo)
        .eq('id', id)
        .select('id')
        .single();
  }
}
