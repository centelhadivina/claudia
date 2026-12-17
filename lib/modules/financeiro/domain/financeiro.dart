import '../../../core/utils/string_utils.dart';

const meses = [
  'Jan',
  'Fev',
  'Mar',
  'Abr',
  'Mai',
  'Jun',
  'Jul',
  'Ago',
  'Set',
  'Out',
  'Nov',
  'Dez',
];

enum SituacaoMes {
  pago('PAGO'),
  aberto('EM ABERTO'),
  futuro('A VENCER'),
  acordo('ACORDO');

  const SituacaoMes(this.rotulo);
  final String rotulo;
  bool get soma => this == aberto || this == acordo;
}

enum SituacaoAnual {
  negociando('NEGOCIANDO'),
  aberto('EM ABERTO'),
  acordo('ACORDO'),
  futuro('A VENCER'),
  pago('TUDO PAGO');

  const SituacaoAnual(this.rotulo);
  final String rotulo;
}

int? lerCentavos(String entrada) {
  final valor = entrada.trim();
  if (!RegExp(r'^\d{1,10}([,.]\d{1,2})?$').hasMatch(valor)) return null;
  final partes = valor.replaceAll(',', '.').split('.');
  return int.parse(partes.first) * 100 +
      (partes.length == 2 ? int.parse(partes.last.padRight(2, '0')) : 0);
}

String decimal(int centavos) =>
    '${centavos ~/ 100},${(centavos % 100).toString().padLeft(2, '0')}';
String reais(int centavos) => 'R\$ ${decimal(centavos)}';

class Competencia {
  const Competencia({
    required this.ano,
    required this.hoje,
    this.mensalidade,
    this.dia = 11,
  });
  final int ano, dia;
  final DateTime hoje;
  final int? mensalidade;

  SituacaoMes padrao(DateTime inicio, int mes) {
    if (DateTime(ano, mes + 1, 0).isBefore(inicio)) return SituacaoMes.pago;
    final vencimento = DateTime(
      ano,
      mes,
      dia.clamp(1, DateTime(ano, mes + 1, 0).day),
    );
    return hoje.isAfter(vencimento) ? SituacaoMes.aberto : SituacaoMes.futuro;
  }
}

class ContaMembro {
  final String id, matricula, nome;
  final DateTime inicio;
  final DateTime? pagoAte;
  final List<Acordo> acordos;
  final int versao;
  final bool negociando;
  final double debitosAnteriores;
  final List<SituacaoMes?> ajustes;
  final Competencia periodo;

  ContaMembro({
    required this.id,
    required this.matricula,
    required this.nome,
    required this.inicio,
    this.pagoAte,
    this.acordos = const [],
    required this.periodo,
    this.versao = 0,
    this.negociando = false,
    this.debitosAnteriores = 0,
    List<SituacaoMes?>? ajustes,
  }) : ajustes = List.unmodifiable(
         ajustes ?? List<SituacaoMes?>.filled(12, null),
       ) {
    if (this.ajustes.length != 12) throw ArgumentError('Informe os 12 meses');
  }
  int get anteriores => (debitosAnteriores * 100).round();
  SituacaoMes automatico(int mes) {
    if (pagoAte != null && !DateTime(periodo.ano, mes).isAfter(pagoAte!)) {
      return SituacaoMes.pago;
    }
    return periodo.padrao(inicio, mes);
  }

  late final List<SituacaoMes> situacoes = List.generate(
    12,
    (i) => ajustes[i] ?? automatico(i + 1),
  );
  int? get total {
    final quantidade = situacoes.where((s) => s.soma).length;
    if (quantidade == 0) return anteriores;
    if (periodo.mensalidade == null) return null;
    return anteriores + quantidade * periodo.mensalidade!;
  }

  SituacaoAnual get status {
    if (anteriores > 0 || situacoes.contains(SituacaoMes.aberto)) {
      return negociando ? SituacaoAnual.negociando : SituacaoAnual.aberto;
    }
    if (situacoes.contains(SituacaoMes.acordo)) return SituacaoAnual.acordo;
    if (situacoes.contains(SituacaoMes.futuro)) return SituacaoAnual.futuro;
    return SituacaoAnual.pago;
  }

  bool corresponde(String nomeFiltro, SituacaoAnual? filtro) =>
      (filtro == null || status == filtro) &&
      normalizarParaBusca(nome).contains(normalizarParaBusca(nomeFiltro));

  ContaMembro ajustar(
    int valor,
    List<SituacaoMes?> lista, {
    bool? emNegociacao,
  }) => ContaMembro(
    id: id,
    matricula: matricula,
    nome: nome,
    inicio: inicio,
    pagoAte: pagoAte,
    acordos: acordos,
    periodo: periodo,
    versao: versao,
    negociando: emNegociacao ?? negociando,
    debitosAnteriores: valor / 100,
    ajustes: lista,
  );
}

typedef PainelFinanceiro = ({Competencia periodo, List<ContaMembro> contas});

abstract interface class FinanceiroRepository {
  Future<PainelFinanceiro> listar(int ano);
  Future<void> configurar(int ano, int mensalidade, int dia);
  Future<bool> salvar(ContaMembro conta);
  Future<bool> acordar(ContaMembro conta, List<int> meses, int parcelas);
  Future<String?> celular(String membro);
  bool get pushConfigurado;
  Future<bool> enviarPush(ContaMembro conta, String mensagem);
}

class Acordo {
  final List<int> competencias;
  final int total, parcelas;
  final DateTime? data;
  const Acordo(this.competencias, this.total, this.parcelas, {this.data});
  List<int> get valores => List.generate(
    parcelas,
    (i) => total ~/ parcelas + (i < total % parcelas ? 1 : 0),
  );
  String get descricao {
    final base = total ~/ parcelas;
    final resto = total % parcelas;
    if (resto == 0) return '$parcelas × ${reais(base)}';
    return '$resto × ${reais(base + 1)} + ${parcelas - resto} × ${reais(base)}';
  }
}
