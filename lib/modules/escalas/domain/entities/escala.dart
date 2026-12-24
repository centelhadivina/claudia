enum TipoEscala {
  atendimento('Atendimento / consultas'),
  festa('Festa');

  const TipoEscala(this.rotulo);

  final String rotulo;

  static TipoEscala fromJson(String value) => TipoEscala.values.firstWhere(
    (tipo) => tipo.name == value,
    orElse: () => throw FormatException('Tipo de escala desconhecido: $value'),
  );
}

class EscalaDesignacao {
  const EscalaDesignacao({
    required this.chave,
    required this.grupo,
    required this.perfil,
    required this.horario,
    required this.membroId,
    required this.membroNome,
    required this.numeroCadastro,
    required this.tarefaComBebida,
  });

  final String chave;
  final String grupo;
  final String perfil;
  final String horario;
  final String membroId;
  final String membroNome;
  final String numeroCadastro;
  final bool tarefaComBebida;

  factory EscalaDesignacao.fromJson(Map<String, dynamic> json) =>
      EscalaDesignacao(
        chave: json['chave'] as String,
        grupo: json['grupo'] as String,
        perfil: json['perfil'] as String,
        horario: json['horario'] as String,
        membroId: json['membro_id'] as String,
        membroNome: json['membro_nome'] as String,
        numeroCadastro: json['numero_cadastro'] as String,
        tarefaComBebida: json['tarefa_com_bebida'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
    'chave': chave,
    'grupo': grupo,
    'perfil': perfil,
    'horario': horario,
    'membro_id': membroId,
    'membro_nome': membroNome,
    'numero_cadastro': numeroCadastro,
    'tarefa_com_bebida': tarefaComBebida,
  };

  EscalaDesignacao copyWith({
    String? grupo,
    String? horario,
    String? membroId,
    String? membroNome,
    String? numeroCadastro,
    bool? tarefaComBebida,
  }) => EscalaDesignacao(
    chave: chave,
    grupo: grupo ?? this.grupo,
    perfil: perfil,
    horario: horario ?? this.horario,
    membroId: membroId ?? this.membroId,
    membroNome: membroNome ?? this.membroNome,
    numeroCadastro: numeroCadastro ?? this.numeroCadastro,
    tarefaComBebida: tarefaComBebida ?? this.tarefaComBebida,
  );
}

class Escala {
  const Escala({
    this.id,
    required this.tipo,
    required this.titulo,
    required this.data,
    required this.horario,
    this.nucleo,
    required this.designacoes,
    this.notificacaoEnviadaEm,
  });

  final String? id;
  final TipoEscala tipo;
  final String titulo;
  final DateTime data;
  final String horario;
  final String? nucleo;
  final List<EscalaDesignacao> designacoes;
  final DateTime? notificacaoEnviadaEm;

  factory Escala.fromJson(Map<String, dynamic> json) {
    final designacoes = json['designacoes'];
    if (designacoes is! List) {
      throw const FormatException('Designações de escala em formato inválido.');
    }

    return Escala(
      id: json['id']?.toString(),
      tipo: TipoEscala.fromJson(json['tipo'] as String),
      titulo: json['titulo'] as String,
      data: DateTime.parse(json['data'] as String),
      horario: json['horario'] as String,
      nucleo: json['nucleo'] as String?,
      designacoes: designacoes
          .map(
            (item) => EscalaDesignacao.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      notificacaoEnviadaEm: json['notificacao_enviada_em'] == null
          ? null
          : DateTime.parse(json['notificacao_enviada_em'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'tipo': tipo.name,
    'titulo': titulo,
    'data': _formatarData(data),
    'horario': horario,
    'nucleo': nucleo,
    'designacoes': designacoes.map((item) => item.toJson()).toList(),
    'notificacao_enviada_em': notificacaoEnviadaEm?.toIso8601String(),
  };

  Escala copyWith({
    String? titulo,
    DateTime? data,
    String? horario,
    String? nucleo,
    List<EscalaDesignacao>? designacoes,
    DateTime? notificacaoEnviadaEm,
    bool limparNotificacaoEnviadaEm = false,
  }) => Escala(
    id: id,
    tipo: tipo,
    titulo: titulo ?? this.titulo,
    data: data ?? this.data,
    horario: horario ?? this.horario,
    nucleo: nucleo ?? this.nucleo,
    designacoes: designacoes ?? this.designacoes,
    notificacaoEnviadaEm: limparNotificacaoEnviadaEm
        ? null
        : notificacaoEnviadaEm ?? this.notificacaoEnviadaEm,
  );
}

String _formatarData(DateTime data) =>
    '${data.year.toString().padLeft(4, '0')}-'
    '${data.month.toString().padLeft(2, '0')}-'
    '${data.day.toString().padLeft(2, '0')}';
