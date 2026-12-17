import '../../../core/services/supabase_service.dart';
import '../domain/advertencia.dart';

class AdvertenciasSupabase implements AdvertenciasRepository {
  final SupabaseService service;
  AdvertenciasSupabase(this.service);

  @override
  Future<Pessoa?> buscar(String cadastro) async {
    final row = await service.client
        .from('membros_historico')
        .select('id,cadastro,nome')
        .eq('cadastro', cadastro)
        .maybeSingle();
    if (row == null || row['nome'] == null) return null;
    return (
      id: row['id'] as String,
      cadastro: row['cadastro'] as String,
      nome: row['nome'] as String,
    );
  }

  @override
  Future<List<Advertencia>> listar(
    String cadastro,
    String nome,
    int pagina,
  ) async {
    var query = service.client.from('advertencias_resumo').select();
    if (cadastro.isNotEmpty) query = query.eq('cadastro', cadastro);
    if (nome.isNotEmpty) {
      final parte = nome.replaceAllMapped(
        RegExp(r'[\\%_]'),
        (m) => '\\${m[0]}',
      );
      query = query.ilike('nome', '%$parte%');
    }
    const tamanho = AdvertenciasRepository.tamanhoPagina;
    final inicio = pagina * tamanho;
    // Um registro extra informa se existe outra página.
    final rows = await query
        .order('criado_em', ascending: false)
        .order('id')
        .range(inicio, inicio + tamanho);
    return rows.map(Advertencia.fromJson).toList();
  }

  @override
  Future<List<Revisao>> historico(String id) async {
    final rows = await service.client
        .from('advertencias_historico')
        .select('versao,pontos,status,alterado_em')
        .eq('advertencia_id', id)
        .order('versao', ascending: false);
    return rows
        .map(
          (r) => (
            versao: r['versao'] as int,
            pontos: r['pontos'] as int,
            status: r['status'] as String,
            data: DateTime.parse(r['alterado_em']).toLocal(),
          ),
        )
        .toList();
  }

  @override
  Future<void> incluir(
    Pessoa pessoa,
    TipoOcorrencia tipo,
    int pontos,
    String motivo,
    String responsavel,
    String status,
  ) async {
    await service.client.from('advertencias').insert({
      'membro_id': pessoa.id,
      'tipo': tipo.codigo,
      'pontos': pontos,
      'motivo': motivo,
      'responsavel': responsavel,
      'status': status,
    });
  }

  @override
  Future<bool> editar(Advertencia atual, int pontos, String status) async {
    final row = await service.client
        .from('advertencias')
        .update({'pontos': pontos, 'status': status})
        .eq('id', atual.id)
        .eq('versao', atual.versao)
        .select('id')
        .maybeSingle();
    return row != null;
  }

  // A função autenticada resolve o destinatário no servidor. Nunca envie as
  // credenciais do provedor nem o motivo da ocorrência no aplicativo.
  static const _funcao = String.fromEnvironment(
    'ADVERTENCIAS_NOTIFICAR_FUNCTION',
  );
  @override
  bool get notificacoesConfiguradas => _funcao.isNotEmpty;
  @override
  Future<bool> notificar(Advertencia atual, Canal canal) async {
    if (!notificacoesConfiguradas || atual.status == 'CANCELADO') return false;
    final resposta = await service.client.functions.invoke(
      _funcao,
      body: {
        'advertencia_id': atual.id,
        'versao': atual.versao,
        'canal': canal.name,
      },
    );
    return resposta.status == 200 &&
        resposta.data is Map &&
        resposta.data['enviado'] == true;
  }
}
