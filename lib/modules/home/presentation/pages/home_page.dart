import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../../core/navigation/claudia_layout.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(body: Center(child: Text('Não autenticado')));
        }

        return ClaudiaLayout(
          usuario: state.usuario,
          breadcrumb: 'Início',
          child: _HomeContent(nomeUsuario: state.usuario.nome),
        );
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  final String nomeUsuario;

  const _HomeContent({required this.nomeUsuario});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 640;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isNarrow ? 20 : 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/images/claudia.jpeg',
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bem-vinda, $nomeUsuario',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sistema de Gestão Centelha Divina',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: const Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Central Lógica de Atendimento Unificado e de '
                              'Disponibilização de Informações Administrativas',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(isNarrow ? 20 : 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Organize e gerencie cadastros, membros, consultas e '
                            'atividades de forma eficiente e respeitosa.',
                            style: TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildFeature(
                            'Gestão completa de cadastros e membros',
                          ),
                          _buildFeature('Controle de grupos e atividades'),
                          _buildFeature('Gestão de consultas em tempo real'),
                          _buildFeature('Sacramentos e trabalhos espirituais'),
                          _buildFeature('Relatórios e estatísticas'),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => Get.toNamed('/cadastrar'),
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Iniciar trabalho'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Sistema desenvolvido com respeito e dedicação às práticas espirituais.',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 20,
            color: Color(0xFF187A43),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF1F2937), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
