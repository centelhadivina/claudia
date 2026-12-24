import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/navigation/claudia_layout.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../auth/domain/entities/usuario_sistema.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../membros/data/repositories/membro_repository.dart';
import '../../data/escala_service.dart';
import '../../data/escala_supabase.dart';

class EscalaPageScope extends StatelessWidget {
  const EscalaPageScope({
    super.key,
    required this.breadcrumb,
    required this.child,
  });

  final String breadcrumb;
  final Widget child;

  static EscalaService criarService() => EscalaService(
    datasource: EscalaSupabase(di.sl<SupabaseService>()),
    membros: di.sl<MembroRepository>(),
  );

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (context, state) {
      if (state is! AuthAuthenticated ||
          !state.usuario.ativo ||
          !state.usuario.temPermissao(NivelAcesso.nivel3)) {
        return const Scaffold(
          body: Center(
            child: Text('Acesso restrito a usuários ativos de nível 3 ou 4.'),
          ),
        );
      }

      return ClaudiaLayout(
        usuario: state.usuario,
        breadcrumb: breadcrumb,
        child: child,
      );
    },
  );
}
