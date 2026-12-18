import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../modules/auth/domain/entities/usuario_sistema.dart';
import '../../modules/auth/presentation/bloc/auth_bloc.dart';
import '../../modules/auth/presentation/bloc/auth_event.dart';
import 'app_menus.dart';

class ClaudiaLayout extends StatefulWidget {
  final UsuarioSistema usuario;
  final String breadcrumb;
  final Widget child;

  const ClaudiaLayout({
    super.key,
    required this.usuario,
    required this.breadcrumb,
    required this.child,
  });

  @override
  State<ClaudiaLayout> createState() => _ClaudiaLayoutState();
}

class _ClaudiaLayoutState extends State<ClaudiaLayout> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 900;

        return Scaffold(
          key: _scaffoldKey,
          drawer: isMobile
              ? Drawer(
                  width: constraints.maxWidth * 0.84,
                  child: AppSidebar(usuario: widget.usuario),
                )
              : null,
          body: Row(
            children: [
              if (!isMobile)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _isCollapsed ? 76 : 280,
                  child: AppSidebar(
                    usuario: widget.usuario,
                    isCollapsed: _isCollapsed,
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    ClaudiaAppBar(
                      usuario: widget.usuario,
                      breadcrumb: widget.breadcrumb,
                      isCompact: constraints.maxWidth < 680,
                      onMenuPressed: () {
                        if (isMobile) {
                          _scaffoldKey.currentState?.openDrawer();
                        } else {
                          setState(() => _isCollapsed = !_isCollapsed);
                        }
                      },
                    ),
                    Expanded(
                      child: ColoredBox(
                        color: const Color(0xFFF5F7F6),
                        child: widget.child,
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
}

class ClaudiaAppBar extends StatelessWidget {
  final UsuarioSistema usuario;
  final String breadcrumb;
  final bool isCompact;
  final VoidCallback onMenuPressed;

  const ClaudiaAppBar({
    super.key,
    required this.usuario,
    required this.breadcrumb,
    required this.isCompact,
    required this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onMenuPressed,
            tooltip: 'Abrir ou recolher menu',
            icon: const Icon(Icons.menu),
            color: const Color(0xFF1F2937),
          ),
          const Text(
            'CLAUDIA',
            style: TextStyle(
              color: Color(0xFF105C32),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 16),
          const SizedBox(
            height: 28,
            child: VerticalDivider(color: Color(0xFFCBD5E1), width: 1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              breadcrumb,
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Menu do usuário',
            onSelected: (value) {
              if (value == 'logout') {
                context.read<AuthBloc>().add(LogoutEvent());
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Sair'),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFFE5F5E9),
                    child: Text(
                      _initials(usuario.nome),
                      style: const TextStyle(
                        color: Color(0xFF105C32),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!isCompact) ...[
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usuario.nome,
                          style: const TextStyle(
                            color: Color(0xFF1F2937),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          usuario.nivelAcessoDescricao,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(width: 6),
                  const Icon(Icons.keyboard_arrow_down, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    final initials = parts.take(2).map((part) => part[0].toUpperCase()).join();
    return initials.isEmpty ? '?' : initials;
  }
}

class AppSidebar extends StatelessWidget {
  final UsuarioSistema usuario;
  final bool isCollapsed;

  const AppSidebar({
    super.key,
    required this.usuario,
    this.isCollapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    final menuItems = AppMenus.menuItems
        .where(
          (item) =>
              (!item.requerUsuarioAtivo || usuario.ativo) &&
              item.temPermissao(
                usuario.nivelAcesso,
                financeiro: usuario.financeiro,
              ),
        )
        .toList();

    return Material(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 72,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isCollapsed ? 12 : 16,
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/centelha.png',
                      width: 40,
                      height: 40,
                    ),
                    if (!isCollapsed) ...[
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Centelha Divina',
                          style: TextStyle(
                            color: Color(0xFF1F2937),
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      ClipOval(
                        child: Image.asset(
                          'assets/images/claudia.jpeg',
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
                children: [
                  _homeItem(context),
                  for (final section in MenuSection.values)
                    ..._sectionItems(
                      context,
                      section,
                      menuItems
                          .where((item) => item.section == section)
                          .toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeItem(BuildContext context) {
    final selected = Get.currentRoute == '/' || Get.currentRoute.isEmpty;
    if (isCollapsed) {
      return Tooltip(
        message: 'Início',
        child: IconButton(
          onPressed: () => Get.offAllNamed('/'),
          icon: const Icon(Icons.home_outlined),
          color: selected ? const Color(0xFF105C32) : const Color(0xFF475569),
        ),
      );
    }

    return _selectedTile(
      selected: selected,
      child: ListTile(
        leading: const Icon(Icons.home_outlined),
        title: const Text('Início'),
        selected: selected,
        onTap: () => Get.offAllNamed('/'),
      ),
    );
  }

  List<Widget> _sectionItems(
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

    if (visibleItems.isEmpty) return const [];

    return [
      if (!isCollapsed)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 22, 8, 8),
          child: Text(
            section.title,
            style: const TextStyle(
              color: Color(0xFF187A43),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
        ),
      ...visibleItems.map((item) => _menuItem(context, item)),
    ];
  }

  Widget _menuItem(BuildContext context, MenuItem item) {
    final subItems = (item.subItems ?? [])
        .where((subItem) => subItem.temPermissao(usuario.nivelAcesso))
        .toList();
    final selected =
        item.route == Get.currentRoute ||
        subItems.any((subItem) => subItem.route == Get.currentRoute);
    final icon = _icon(item.icon);

    if (isCollapsed) {
      if (subItems.isEmpty) {
        return Tooltip(
          message: item.title,
          child: IconButton(
            onPressed: item.route == null
                ? null
                : () => Get.toNamed(item.route!),
            icon: Icon(icon),
          ),
        );
      }

      return PopupMenuButton<MenuItem>(
        tooltip: item.title,
        icon: Icon(icon, color: const Color(0xFF475569)),
        onSelected: (subItem) {
          if (subItem.route != null) Get.toNamed(subItem.route!);
        },
        itemBuilder: (context) => subItems
            .map(
              (subItem) => PopupMenuItem<MenuItem>(
                value: subItem,
                child: Text(subItem.title),
              ),
            )
            .toList(),
      );
    }

    if (subItems.isEmpty) {
      return _selectedTile(
        selected: selected,
        child: ListTile(
          leading: Icon(icon),
          title: Text(item.title),
          selected: selected,
          onTap: item.route == null ? null : () => Get.toNamed(item.route!),
        ),
      );
    }

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: PageStorageKey<String>(item.title),
        initiallyExpanded: selected,
        leading: Icon(icon),
        title: Text(item.title),
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.only(left: 14),
        iconColor: const Color(0xFF64748B),
        collapsedIconColor: const Color(0xFF64748B),
        children: subItems
            .map(
              (subItem) => ListTile(
                dense: true,
                leading: Icon(_icon(subItem.icon), size: 18),
                title: Text(
                  subItem.title,
                  style: const TextStyle(fontSize: 13),
                ),
                selected: subItem.route == Get.currentRoute,
                selectedColor: const Color(0xFF105C32),
                selectedTileColor: const Color(0xFFE5F5E9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                onTap: subItem.route == null
                    ? null
                    : () => Get.toNamed(subItem.route!),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _selectedTile({required bool selected, required Widget child}) {
    return Material(
      color: selected ? const Color(0xFFE5F5E9) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: selected
              ? const Border(
                  left: BorderSide(color: Color(0xFF187A43), width: 4),
                )
              : null,
        ),
        child: IconTheme(
          data: IconThemeData(
            size: 20,
            color: selected ? const Color(0xFF105C32) : const Color(0xFF475569),
          ),
          child: DefaultTextStyle(
            style: TextStyle(
              color: selected
                  ? const Color(0xFF105C32)
                  : const Color(0xFF1F2937),
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  IconData _icon(String name) {
    return switch (name) {
      'payments' => Icons.payments_outlined,
      'notifications' => Icons.notifications_outlined,
      'warning' => Icons.warning_amber_outlined,
      'person_add' => Icons.person_add_alt_1_outlined,
      'add_circle' => Icons.add_circle_outline,
      'search' => Icons.search,
      'delete' => Icons.delete_outline,
      'people' => Icons.people_outline,
      'history' => Icons.history,
      'group_work' || 'groups' => Icons.groups_outlined,
      'volunteer_activism' => Icons.volunteer_activism,
      'psychology' => Icons.spa_outlined,
      'church' => Icons.church,
      'school' => Icons.school_outlined,
      'star' => Icons.star_border,
      'corporate_fare' => Icons.business_outlined,
      'admin_panel_settings' => Icons.manage_accounts_outlined,
      'home' => Icons.home_outlined,
      _ => Icons.circle_outlined,
    };
  }
}
