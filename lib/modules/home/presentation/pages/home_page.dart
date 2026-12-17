import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../../core/navigation/app_menus.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(body: Center(child: Text('Não autenticado')));
        }

        return Scaffold(
          body: Row(
            children: [
              // Menu lateral fixo
              _AppDrawer(usuario: state.usuario),
              // Área principal
              Expanded(
                child: Column(
                  children: [
                    // Header superior
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 1,
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'CENTRAL LÓGICA DE ATENDIMENTO UNIFICADO E DE DISPONIBILIZAÇÃO DE INFORMAÇÕES ADMINISTRATIVAS - CLAUDIA',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(width: 24),
                          Text(
                            state.usuario.nome,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              state.usuario.nivelAcessoDescricao,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(Icons.logout, color: Colors.grey),
                            onPressed: () {
                              context.read<AuthBloc>().add(LogoutEvent());
                            },
                            tooltip: 'Sair',
                          ),
                        ],
                      ),
                    ),
                    // Conteúdo principal
                    Expanded(
                      child: Container(
                        color: Colors.grey.shade50,
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(48),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Logo
                                Image.asset(
                                  'assets/images/claudia.jpeg',
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 32),
                                const Text(
                                  'Centelha Divina',
                                  style: TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD81B60),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Sistema de Gestão CENTELHA',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Bem-vindo ao sistema de gestão completo da\nCentelha Divina.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Organize e gerencie cadastros, membros, consultas e\natividades de forma eficiente e respeitosa.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 48),
                                // Features
                                Container(
                                  constraints: const BoxConstraints(
                                    maxWidth: 500,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildFeature(
                                        'Gestão completa de cadastros e membros',
                                      ),
                                      _buildFeature(
                                        'Controle de grupos e atividades',
                                      ),
                                      _buildFeature(
                                        'Gestão de consultas em tempo real',
                                      ),
                                      _buildFeature(
                                        'Sacramentos e trabalhos espirituais',
                                      ),
                                      _buildFeature(
                                        'Relatórios e estatísticas',
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 48),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    // Navega para primeira opção disponível
                                    Get.toNamed('/cadastrar');
                                  },
                                  icon: const Icon(Icons.play_circle_outline),
                                  label: const Text('Iniciar Trabalho'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade600,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 48,
                                      vertical: 20,
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Text(
                                  'Sistema desenvolvido com respeito e dedicação às práticas espirituais',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, size: 16, color: Colors.green.shade700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final dynamic usuario;

  const _AppDrawer({required this.usuario});

  @override
  Widget build(BuildContext context) {
    final menuItems = AppMenus.menuItems
        .where(
          (item) => item.temPermissao(
            usuario.nivelAcesso,
            financeiro: usuario.financeiro,
          ),
        )
        .toList();

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/centelha.png',
                  width: 42,
                  height: 42,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Centelha',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF171717),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                ClipOval(
                  child: Image.asset(
                    'assets/images/claudia.jpeg',
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
              children: [
                _buildSimpleMenuItem(
                  context,
                  icon: Icons.home,
                  title: 'Início',
                  isSelected: true,
                  onTap: () {},
                ),
                for (final section in MenuSection.values)
                  _buildMenuSection(
                    context,
                    section,
                    menuItems.where((item) => item.section == section).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(
    BuildContext context,
    MenuSection section,
    List<MenuItem> items,
  ) {
    final visibleItems = items.where((item) {
      if (item.subItems == null || item.subItems!.isEmpty) return true;
      return item.subItems!.any(
        (subItem) => subItem.temPermissao(usuario.nivelAcesso),
      );
    }).toList();

    if (visibleItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 28, 8, 10),
          child: Text(
            section.title,
            style: TextStyle(
              color: Colors.green.shade800,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.4,
            ),
          ),
        ),
        ...visibleItems.map((item) => _buildMenuItem(context, item)),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, MenuItem item) {
    if (item.subItems != null && item.subItems!.isNotEmpty) {
      final filteredSubItems = item.subItems!
          .where((subItem) => subItem.temPermissao(usuario.nivelAcesso))
          .toList();

      if (filteredSubItems.isEmpty) {
        return const SizedBox.shrink();
      }

      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(
            _getIconData(item.icon),
            size: 24,
            color: Colors.black87,
          ),
          title: Text(
            item.title,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade900,
              fontWeight: FontWeight.w400,
            ),
          ),
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: EdgeInsets.zero,
          iconColor: Colors.grey.shade600,
          collapsedIconColor: Colors.grey.shade600,
          children: filteredSubItems
              .map(
                (subItem) => Container(
                  margin: const EdgeInsets.only(bottom: 2, left: 8),
                  child: ListTile(
                    leading: Icon(
                      _getIconData(subItem.icon),
                      size: 18,
                      color: Colors.grey.shade600,
                    ),
                    title: Text(
                      subItem.title,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    contentPadding: const EdgeInsets.only(left: 40, right: 12),
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    onTap: () {
                      if (subItem.route != null) {
                        _navigateToRoute(context, subItem.route!);
                      }
                    },
                  ),
                ),
              )
              .toList(),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Icon(_getIconData(item.icon), size: 24, color: Colors.black87),
        title: Text(
          item.title,
          style: TextStyle(fontSize: 18, color: Colors.grey.shade900),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onTap: () {
          if (item.route != null) {
            _navigateToRoute(context, item.route!);
          }
        },
      ),
    );
  }

  Widget _buildSimpleMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFE4F5E8) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            if (isSelected)
              Positioned.fill(
                left: 0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(width: 5, color: Colors.green.shade700),
                ),
              ),
            ListTile(
              leading: Icon(
                icon,
                size: 24,
                color: isSelected ? Colors.green.shade900 : Colors.black87,
              ),
              title: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  color: isSelected ? Colors.green.shade900 : Colors.black87,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              onTap: onTap,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    final iconMap = {
      'payments': Icons.payments_outlined,
      'warning': Icons.warning_amber_rounded,
      'person_add': Icons.person_add_alt_1_outlined,
      'add_circle': Icons.add_circle,
      'search': Icons.search,
      'edit': Icons.edit,
      'delete': Icons.delete,
      'people': Icons.people_outline,
      'person_search': Icons.person_search,
      'assessment': Icons.assessment,
      'history': Icons.history,
      'add': Icons.add,
      'visibility': Icons.visibility,
      'group_work': Icons.groups_outlined,
      'manage_accounts': Icons.manage_accounts,
      'volunteer_activism': Icons.volunteer_activism,
      'psychology': Icons.spa_outlined,
      'church': Icons.church,
      'water_drop': Icons.water_drop,
      'favorite': Icons.favorite,
      'casino': Icons.casino,
      'home': Icons.home,
      'star': Icons.star,
      'cloud_upload': Icons.cloud_upload,
      'leaderboard': Icons.leaderboard,
      'description': Icons.description,
      'cloud_download': Icons.cloud_download,
      'school': Icons.school_outlined,
      'class': Icons.class_,
      'assignment': Icons.assignment,
      'grade': Icons.grade,
      'admin_panel_settings': Icons.admin_panel_settings,
      'person_remove': Icons.person_remove,
      'analytics': Icons.analytics,
      'corporate_fare': Icons.business_outlined,
      'add_business': Icons.add_business,
      'remove_circle': Icons.remove_circle,
      'event': Icons.event,
      'event_busy': Icons.event_busy,
      'remove': Icons.remove,
      'auto_awesome': Icons.auto_awesome,
      'spa': Icons.spa,
      'bug_report': Icons.bug_report,
    };

    return iconMap[iconName] ?? Icons.circle;
  }

  void _navigateToRoute(BuildContext context, String route) {
    // Rotas implementadas mapeadas
    final routeMap = {
      // Cadastros
      '/cadastros/cadastrar': '/cadastrar',
      '/cadastros/pesquisar': '/pesquisar',
      '/cadastros/editar': '/editar',
      '/cadastros/excluir': '/excluir',
      '/importar-pessoas-antigas': '/importar-pessoas-antigas',

      // Membros
      '/membros/incluir': '/membros/incluir',
      '/membros/pesquisar': '/membros/pesquisar',
      '/membros/editar': '/membros/editar',
      '/membros/importar-antigos': '/membros/importar-antigos',
      '/membros/relatorios': '/membros/relatorios',

      // Consultas
      '/financeiro': '/financeiro',
      '/advertencias': '/advertencias',
      '/advertencias/nova': '/advertencias/nova',
      '/consultas/nova': '/consultas/nova',
      '/consultas/pesquisar': '/consultas/pesquisar',
      '/consultas/ler': '/consultas/ler',

      // Grupos Tarefas
      '/grupos-tarefas/gerenciar': '/grupos-tarefas/gerenciar',
      '/grupos-tarefas/relatorios': '/grupos-tarefas/relatorios',

      // Grupos Ações Sociais
      '/grupos-acoes-sociais/gerenciar': '/grupos-acoes-sociais/gerenciar',
      '/grupos-acoes-sociais/relatorios': '/grupos-acoes-sociais/relatorios',

      // Grupos Trabalhos Espirituais
      '/grupos-trabalhos-espirituais/gerenciar':
          '/grupos-trabalhos-espirituais/gerenciar',
      '/grupos-trabalhos-espirituais/relatorios':
          '/grupos-trabalhos-espirituais/relatorios',

      // Sistema de Ponto
      '/sistema-ponto/importar-calendario':
          '/sistema-ponto/importar-calendario',
      '/sistema-ponto/importar-presencas': '/sistema-ponto/importar-presencas',
      '/sistema-ponto/avaliacoes': '/sistema-ponto/avaliacoes',
      '/sistema-ponto/rankings': '/sistema-ponto/rankings',
      '/sistema-ponto/relatorios': '/sistema-ponto/relatorios',

      // Usuários Sistema
      '/usuarios-sistema/cadastrar': '/usuarios-sistema/cadastrar',
      '/usuarios-sistema/excluir': '/usuarios-sistema/excluir',
      '/usuarios-sistema/listar': '/usuarios-sistema/listar',
      '/usuarios-sistema/acessos': '/usuarios-sistema/acessos',

      // Organização
      '/organizacao/gerenciar': '/organizacao/gerenciar',
      '/organizacao/nucleos': '/organizacao/nucleos',
      '/organizacao/dias-sessao': '/organizacao/dias-sessao',
      '/organizacao/grupos-tarefa': '/organizacao/grupos-tarefa',
      '/organizacao/grupos-acao-social': '/organizacao/grupos-acao-social',
      '/organizacao/grupos-trabalho-espiritual':
          '/organizacao/grupos-trabalho-espiritual',
      '/organizacao/classificacoes-mediunicas':
          '/organizacao/classificacoes-mediunicas',
      '/organizacao/incluir-nucleo': '/organizacao/gerenciar',
      '/organizacao/excluir-nucleo': '/organizacao/gerenciar',
      '/organizacao/incluir-dia-sessao': '/organizacao/gerenciar',
      '/organizacao/excluir-dia-sessao': '/organizacao/gerenciar',
      '/organizacao/incluir-grupo-tarefa': '/organizacao/gerenciar',
      '/organizacao/excluir-grupo-tarefa': '/organizacao/gerenciar',
      '/organizacao/incluir-grupo-acao-social': '/organizacao/gerenciar',
      '/organizacao/excluir-grupo-acao-social': '/organizacao/gerenciar',
      '/organizacao/incluir-grupo-trabalho-espiritual':
          '/organizacao/gerenciar',
      '/organizacao/excluir-grupo-trabalho-espiritual':
          '/organizacao/gerenciar',
    };

    Get.toNamed(routeMap[route] ?? route);
  }
}
