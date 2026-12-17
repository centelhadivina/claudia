import '../../modules/auth/domain/entities/usuario_sistema.dart';

class AppMenus {
  static final List<MenuItem> menuItems = [
    MenuItem(
      title: 'CADASTROS',
      icon: 'person_add',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Cadastrar',
          icon: 'add_circle',
          route: '/cadastrar',
        ),
        const MenuItem(
          title: 'Pesquisar Cadastro',
          icon: 'search',
          route: '/pesquisar',
        ),
        const MenuItem(
          title: 'Importar Sistema Antigo',
          icon: 'cloud_download',
          route: '/importar-pessoas-antigas',
          nivelRequerido: NivelAcesso.nivel4,
        ),
        const MenuItem(
          title: 'Excluir Cadastro',
          icon: 'delete',
          route: '/excluir',
          nivelRequerido: NivelAcesso.nivel3,
        ),
      ],
    ),
    MenuItem(
      title: 'MEMBROS DA CENTELHA',
      icon: 'people',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Incluir Novo Membro',
          icon: 'person_add',
          route: '/membros/incluir',
        ),
        const MenuItem(
          title: 'Pesquisar Dados de Membro',
          icon: 'person_search',
          route: '/membros/pesquisar',
        ),
        const MenuItem(
          title: 'Importar Histórico Antigo',
          icon: 'history',
          route: '/membros/importar-antigos',
          nivelRequerido: NivelAcesso.nivel4,
        ),
        const MenuItem(
          title: 'Gerar Relatórios de Membros',
          icon: 'assessment',
          route: '/membros/relatorios',
        ),
      ],
    ),
    const MenuItem(
      title: 'FINANCEIRO',
      icon: 'payments',
      route: '/financeiro',
      somenteFinanceiro: true,
    ),
    MenuItem(
      title: 'ADVERTÊNCIAS E SUSPENSÕES',
      icon: 'warning',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Nova ocorrência',
          icon: 'add_circle',
          route: '/advertencias/nova',
        ),
        const MenuItem(
          title: 'Lista geral e histórico',
          icon: 'history',
          route: '/advertencias',
        ),
      ],
    ),
    MenuItem(
      title: 'HISTÓRICO DE CONSULTAS',
      icon: 'history',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Nova Consulta',
          icon: 'add',
          route: '/consultas/nova',
        ),
        const MenuItem(
          title: 'Pesquisar Consulta',
          icon: 'search',
          route: '/consultas/pesquisar',
        ),
        const MenuItem(
          title: 'Ler Consultas',
          icon: 'visibility',
          route: '/consultas/ler',
        ),
      ],
    ),
    MenuItem(
      title: 'GRUPOS-TAREFAS',
      icon: 'group_work',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Gerenciar Grupos',
          icon: 'groups',
          route: '/grupos-tarefas/gerenciar',
        ),
        const MenuItem(
          title: 'Gerar Relatórios',
          icon: 'assessment',
          route: '/grupos-tarefas/relatorios',
        ),
      ],
    ),
    MenuItem(
      title: 'GRUPOS DE AÇÕES SOCIAIS',
      icon: 'volunteer_activism',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Gerenciar Grupos',
          icon: 'groups',
          route: '/grupos-acoes-sociais/gerenciar',
        ),
        const MenuItem(
          title: 'Gerar Relatórios',
          icon: 'assessment',
          route: '/grupos-acoes-sociais/relatorios',
        ),
      ],
    ),
    MenuItem(
      title: 'GRUPOS DE TRABALHOS ESPIRITUAIS',
      icon: 'psychology',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Gerenciar Grupos',
          icon: 'groups',
          route: '/grupos-trabalhos-espirituais/gerenciar',
        ),
        const MenuItem(
          title: 'Gerar Relatórios',
          icon: 'assessment',
          route: '/grupos-trabalhos-espirituais/relatorios',
        ),
      ],
    ),
    MenuItem(
      title: 'SACRAMENTOS',
      icon: 'church',
      nivelRequerido: NivelAcesso.nivel3,
      subItems: [
        const MenuItem(
          title: 'Batismo',
          icon: 'water_drop',
          route: '/sacramentos/batismo',
        ),
        const MenuItem(
          title: 'Casamento',
          icon: 'favorite',
          route: '/sacramentos/casamento',
        ),
        const MenuItem(
          title: 'Jogo de Orixá',
          icon: 'casino',
          route: '/sacramentos/jogo-orixa',
        ),
        const MenuItem(
          title: 'Camarinhas',
          icon: 'home',
          route: '/sacramentos/camarinhas',
        ),
        const MenuItem(
          title: 'Coroação Sacerdotal',
          icon: 'star',
          route: '/sacramentos/coroacao',
        ),
        const MenuItem(
          title: 'Relatórios',
          icon: 'assessment',
          route: '/sacramentos/relatorios',
        ),
      ],
    ),
    MenuItem(
      title: 'CURSOS E TREINAMENTOS',
      icon: 'school',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Criar Novo Curso',
          icon: 'add_circle',
          route: '/cursos/criar',
        ),
        const MenuItem(
          title: 'Abrir Nova Turma',
          icon: 'class',
          route: '/cursos/nova-turma',
        ),
        const MenuItem(
          title: 'Inscrição em Curso',
          icon: 'assignment',
          route: '/cursos/inscricao',
        ),
        const MenuItem(
          title: 'Lançar Notas',
          icon: 'grade',
          route: '/cursos/lancar-notas',
        ),
        const MenuItem(
          title: 'Relatórios de Cursos',
          icon: 'assessment',
          route: '/cursos/relatorios',
        ),
      ],
    ),
    MenuItem(
      title: 'SISTEMA DE PONTO',
      icon: 'star',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Importar Calendário 2026',
          icon: 'cloud_upload',
          route: '/sistema-ponto/importar-calendario',
        ),
        const MenuItem(
          title: 'Importar Presenças',
          icon: 'upload_file',
          route: '/sistema-ponto/importar-presencas',
        ),
        const MenuItem(
          title: 'Avaliações Mensais',
          icon: 'assessment',
          route: '/sistema-ponto/avaliacoes',
        ),
        const MenuItem(
          title: 'Rankings',
          icon: 'leaderboard',
          route: '/sistema-ponto/rankings',
        ),
        const MenuItem(
          title: 'Relatórios',
          icon: 'description',
          route: '/sistema-ponto/relatorios',
        ),
      ],
    ),
    MenuItem(
      title: 'ORGANIZAÇÃO DA CENTELHA',
      icon: 'corporate_fare',
      nivelRequerido: NivelAcesso.nivel2,
      subItems: [
        const MenuItem(
          title: 'Gerenciar Organização',
          icon: 'corporate_fare',
          route: '/organizacao/gerenciar',
        ),
        const MenuItem(
          title: 'Gerenciar Núcleos',
          icon: 'location_city',
          route: '/organizacao/nucleos',
        ),
        const MenuItem(
          title: 'Gerenciar Dias de Sessão',
          icon: 'calendar_today',
          route: '/organizacao/dias-sessao',
        ),
        const MenuItem(
          title: 'Gerenciar Grupos-Tarefa',
          icon: 'groups',
          route: '/organizacao/grupos-tarefa',
        ),
        const MenuItem(
          title: 'Gerenciar Grupos de Ação Social',
          icon: 'volunteer_activism',
          route: '/organizacao/grupos-acao-social',
        ),
        const MenuItem(
          title: 'Gerenciar Grupos de Trabalho Espiritual',
          icon: 'spa',
          route: '/organizacao/grupos-trabalho-espiritual',
        ),
        const MenuItem(
          title: 'Classificações Mediúnicas',
          icon: 'auto_awesome',
          route: '/organizacao/classificacoes-mediunicas',
        ),
        const MenuItem(
          title: 'Incluir/Excluir Núcleo',
          icon: 'add_business',
          route: '/organizacao/incluir-nucleo',
          nivelRequerido: NivelAcesso.nivel4,
        ),
        const MenuItem(
          title: 'Incluir/Excluir Dia de Sessão',
          icon: 'event',
          route: '/organizacao/incluir-dia-sessao',
          nivelRequerido: NivelAcesso.nivel4,
        ),
        const MenuItem(
          title: 'Incluir/Excluir Grupo-Tarefa',
          icon: 'add',
          route: '/organizacao/incluir-grupo-tarefa',
          nivelRequerido: NivelAcesso.nivel4,
        ),
        const MenuItem(
          title: 'Incluir/Excluir Grupo de Ação Social',
          icon: 'add',
          route: '/organizacao/incluir-grupo-acao-social',
          nivelRequerido: NivelAcesso.nivel4,
        ),
        const MenuItem(
          title: 'Incluir/Excluir Grupo de Trabalho Espiritual',
          icon: 'add',
          route: '/organizacao/incluir-grupo-trabalho-espiritual',
          nivelRequerido: NivelAcesso.nivel4,
        ),
      ],
    ),
    MenuItem(
      title: 'USUÁRIOS DO SISTEMA',
      icon: 'admin_panel_settings',
      nivelRequerido: NivelAcesso.nivel4,
      subItems: [
        const MenuItem(
          title: 'Cadastrar Novo Usuário',
          icon: 'person_add',
          route: '/usuarios-sistema/cadastrar',
        ),
        const MenuItem(
          title: 'Excluir Usuário',
          icon: 'person_remove',
          route: '/usuarios-sistema/excluir',
        ),
        const MenuItem(
          title: 'Ver Usuários Cadastrados',
          icon: 'people',
          route: '/usuarios-sistema/listar',
        ),
        const MenuItem(
          title: 'Ver Acessos de Usuários',
          icon: 'analytics',
          route: '/usuarios-sistema/acessos',
        ),
        const MenuItem(
          title: 'Logs de Erro do Sistema',
          icon: 'bug_report',
          route: '/sistema/erros',
        ),
      ],
    ),
  ];
}

class MenuItem {
  final String title;
  final String icon;
  final String? route;
  final List<MenuItem>? subItems;
  final NivelAcesso? nivelRequerido;
  final bool somenteFinanceiro;

  const MenuItem({
    required this.title,
    required this.icon,
    this.route,
    this.subItems,
    this.nivelRequerido,
    this.somenteFinanceiro = false,
  });

  bool temPermissao(NivelAcesso nivelUsuario, {bool financeiro = false}) {
    if (somenteFinanceiro) {
      return nivelUsuario == NivelAcesso.nivel4 || financeiro;
    }
    if (nivelRequerido == null) return true;
    return nivelUsuario.index >= nivelRequerido!.index;
  }
}
