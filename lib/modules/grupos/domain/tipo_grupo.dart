enum TipoGrupo {
  tarefa('grupo_tarefa', 'gt', 'Grupos-tarefa', 'Grupo-Tarefa', 'Membro'),
  social(
    'acao_social',
    'gas',
    'Grupos de ação social',
    'Ação Social',
    'Participante',
  ),
  espiritual(
    'grupo_trabalho_espiritual',
    'gte',
    'Grupos de trabalho espiritual',
    'Trabalho Espiritual',
    'Participante',
  );

  const TipoGrupo(
    this.codigo,
    this.prefixo,
    this.titulo,
    this.planilha,
    this.funcaoPadrao,
  );
  final String codigo;
  final String prefixo;
  final String titulo;
  final String planilha;
  final String funcaoPadrao;

  List<String> get funcoes => ['Líder', funcaoPadrao];
  bool get temAtividade => this == TipoGrupo.espiritual;
  String get arquivo => this == TipoGrupo.social
      ? 'relatorio_grupo_acao_social'
      : 'relatorio_$codigo';
}
