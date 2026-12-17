import '../../../core/services/supabase_service.dart';
import '../domain/financeiro.dart';

class FinanceiroSupabase implements FinanceiroRepository {
  final SupabaseService service;
  FinanceiroSupabase(this.service);
  @override
  Future<PainelFinanceiro> listar(int ano) async {
    final dados =
        await service.client.rpc('financeiro_listar', params: {'p_ano': ano})
            as Map;
    final config = dados['config'] as Map?;
    final periodo = Competencia(
      ano: ano,
      hoje: DateTime.parse(dados['hoje']),
      dia: config?['dia_vencimento'] ?? 11,
      mensalidade: config == null
          ? null
          : ((config['mensalidade'] as num) * 100).round(),
    );
    final contas = (dados['membros'] as List)
        .map(
          (m) => ContaMembro(
            id: m['id'],
            matricula: m['matricula'] ?? '',
            nome: m['nome'] ?? '',
            inicio: DateTime.parse(m['inicio']),
            periodo: periodo,
            pagoAte: DateTime.tryParse(m['pago_ate'] ?? ''),
            acordos: ((m['acordos'] as List?) ?? [])
                .map(
                  (a) => Acordo(
                    List<int>.from(a['meses']),
                    ((a['total'] as num) * 100).round(),
                    a['parcelas'],
                    data: DateTime.parse(a['data']),
                  ),
                )
                .toList(),
            negociando: m['negociando'] == true,
            versao: m['versao'] ?? 0,
            debitosAnteriores: (m['anteriores'] as num?)?.toDouble() ?? 0,
            ajustes: (m['meses'] as List?)
                ?.map(
                  (v) => v == null
                      ? null
                      : SituacaoMes.values.firstWhere((s) => s.rotulo == v),
                )
                .toList(),
          ),
        )
        .toList();
    return (periodo: periodo, contas: contas);
  }

  @override
  Future<void> configurar(int ano, int mensalidade, int dia) async {
    await service.client.from('financeiro_config').upsert({
      'ano': ano,
      'mensalidade': mensalidade / 100,
      'dia_vencimento': dia,
    });
  }

  @override
  Future<bool> salvar(ContaMembro conta) async =>
      await service.client.rpc(
            'financeiro_salvar',
            params: {
              'p_membro': conta.id,
              'p_ano': conta.periodo.ano,
              'p_anteriores': conta.debitosAnteriores,
              'p_meses': conta.ajustes.map((v) => v?.rotulo).toList(),
              'p_versao': conta.versao,
              'p_negociando': conta.status == SituacaoAnual.negociando,
            },
          )
          as bool;
  @override
  Future<bool> acordar(
    ContaMembro conta,
    List<int> meses,
    int parcelas,
  ) async =>
      await service.client.rpc(
            'financeiro_acordar',
            params: {
              'p_membro': conta.id,
              'p_ano': conta.periodo.ano,
              'p_meses': meses,
              'p_parcelas': parcelas,
              'p_versao': conta.versao,
              'p_mensalidade': conta.periodo.mensalidade! / 100,
            },
          )
          as bool;
  @override
  Future<String?> celular(String membro) async =>
      await service.client.rpc(
            'financeiro_celular',
            params: {'p_membro': membro},
          )
          as String?;
  static const funcao = String.fromEnvironment('FINANCEIRO_PUSH_FUNCTION');
  @override
  bool get pushConfigurado => funcao.isNotEmpty;
  @override
  Future<bool> enviarPush(ContaMembro conta, String mensagem) async {
    if (!pushConfigurado) return false;
    final resposta = await service.client.functions.invoke(
      funcao,
      body: {'membro_id': conta.id, 'mensagem': mensagem},
    );
    return resposta.status == 200 &&
        resposta.data is Map &&
        resposta.data['enviado'] == true;
  }
}
