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
