import '../../modules/auth/domain/entities/usuario_sistema.dart';

class AppMenus {
  static final List<MenuItem> menuItems = [
    MenuItem(
      title: 'Cadastros',
      icon: 'person_add',
      section: MenuSection.atendimento,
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
          title: 'Excluir Cadastro',
          icon: 'delete',
          route: '/excluir',
          nivelRequerido: NivelAcesso.nivel3,
        ),
      ],
    ),
    MenuItem(
      title: 'Membros da Centelha',
      icon: 'people',
      section: MenuSection.atendimento,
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
      title: 'Notificações Push (App)',
      icon: 'notifications',
      section: MenuSection.atendimento,
      route: '/notificacoes-push',
      requerUsuarioAtivo: true,
    ),
    const MenuItem(
      title: 'Financeiro',
      icon: 'payments',
      section: MenuSection.atendimento,
      route: '/financeiro',
      somenteFinanceiro: true,
    ),
    MenuItem(
      title: 'Advertências e suspensões',
      icon: 'warning',
      section: MenuSection.atendimento,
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
      title: 'Histórico de consultas',
      icon: 'history',
      section: MenuSection.atendimento,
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
      title: 'Grupos-tarefas',
      icon: 'group_work',
      section: MenuSection.gruposAtividades,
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
      title: 'Grupos de ações sociais',
      icon: 'volunteer_activism',
      section: MenuSection.gruposAtividades,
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
      title: 'Grupos de trabalhos espirituais',
      icon: 'psychology',
      section: MenuSection.gruposAtividades,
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
      title: 'Sacramentos',
      icon: 'church',
      section: MenuSection.gruposAtividades,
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
      title: 'Cursos e treinamentos',
      icon: 'school',
      section: MenuSection.gruposAtividades,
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
      title: 'Sistema de ponto',
      icon: 'star',
      section: MenuSection.administracao,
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
      title: 'Organização da Centelha',
      icon: 'corporate_fare',
      section: MenuSection.administracao,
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
      title: 'Escalas',
      icon: 'event_available',
      section: MenuSection.administracao,
      nivelRequerido: NivelAcesso.nivel3,
      subItems: [
        const MenuItem(
          title: 'Configurar e gerar escala',
          icon: 'edit_calendar',
          route: '/escalas/configurar',
          nivelRequerido: NivelAcesso.nivel3,
        ),
        const MenuItem(
          title: 'Histórico de escalas',
          icon: 'history',
          route: '/escalas/historico',
          nivelRequerido: NivelAcesso.nivel3,
        ),
      ],
    ),
    MenuItem(
      title: 'Usuários do sistema',
      icon: 'admin_panel_settings',
      section: MenuSection.administracao,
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

enum MenuSection {
  atendimento('ATENDIMENTO'),
  gruposAtividades('GRUPOS E ATIVIDADES'),
  administracao('ADMINISTRAÇÃO');

  const MenuSection(this.title);

  final String title;
}

class MenuItem {
  final String title;
  final String icon;
  final MenuSection? section;
  final String? route;
  final List<MenuItem>? subItems;
  final NivelAcesso? nivelRequerido;
  final bool somenteFinanceiro;
  final bool requerUsuarioAtivo;

  const MenuItem({
    required this.title,
    required this.icon,
    this.section,
    this.route,
    this.subItems,
    this.nivelRequerido,
    this.somenteFinanceiro = false,
    this.requerUsuarioAtivo = false,
  });

  bool temPermissao(NivelAcesso nivelUsuario, {bool financeiro = false}) {
    if (somenteFinanceiro) {
      return nivelUsuario == NivelAcesso.nivel4 || financeiro;
    }
    if (nivelRequerido == null) return true;
    return nivelUsuario.index >= nivelRequerido!.index;
  }
}
