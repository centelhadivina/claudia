const statusAdvertencia = [
  'ASSINADO',
  'NOTIFICADO',
  'CANCELADO',
  'REVISAO',
  'NOTIFICAR',
  'SUSPENSO',
];

enum TipoOcorrencia {
  advertencia('ADVERTENCIA', 'Advertência'),
  suspensao('SUSPENSAO', 'Suspensão');

  const TipoOcorrencia(this.codigo, this.titulo);
  final String codigo, titulo;
}

enum Canal { sms, push }

class Advertencia {
  final String id, cadastro, nome, motivo, responsavel, status, situacao;
  final TipoOcorrencia tipo;
  final DateTime criadoEm, dataLocal;
  final int pontos, pontosAno, versao;
  final bool editavel;
  Advertencia.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      cadastro = json['cadastro'],
      nome = json['nome'],
      motivo = json['motivo'],
      responsavel = json['responsavel'],
      status = json['status'],
      situacao = json['situacao'],
      tipo = TipoOcorrencia.values.firstWhere((t) => t.codigo == json['tipo']),
      criadoEm = DateTime.parse(json['criado_em']).toUtc(),
      dataLocal = DateTime.parse(json['data_local']),
      pontos = json['pontos'],
      pontosAno = json['pontos_ano'],
      versao = json['versao'],
      editavel = json['editavel'];

  bool podeEditar(DateTime agora) =>
      editavel && agora.isBefore(criadoEm.add(const Duration(days: 30)));
}

typedef Pessoa = ({String id, String nome, String cadastro});
typedef Revisao = ({int versao, int pontos, String status, DateTime data});

abstract interface class AdvertenciasRepository {
  static const tamanhoPagina = 30;
  Future<Pessoa?> buscar(String cadastro);
  Future<List<Advertencia>> listar(String cadastro, String nome, int pagina);
  Future<List<Revisao>> historico(String id);
  Future<void> incluir(
    Pessoa pessoa,
    TipoOcorrencia tipo,
    int pontos,
    String motivo,
    String responsavel,
    String status,
  );
  Future<bool> editar(Advertencia atual, int pontos, String status);
  bool get notificacoesConfiguradas;
  Future<bool> notificar(Advertencia atual, Canal canal);
}
