import 'package:get/get.dart';
import 'package:get_it/get_it.dart';

import '../../modules/advertencias/data/advertencias_supabase.dart';
import '../../modules/advertencias/domain/advertencia.dart';
import '../../modules/auth/data/datasources/auth_datasource.dart';
import '../../modules/auth/data/datasources/auth_supabase_datasource.dart';
import '../../modules/auth/data/repositories/auth_repository_impl.dart';
import '../../modules/auth/data/repositories/supabase_password_recovery.dart';
import '../../modules/auth/domain/repositories/auth_repository.dart';
import '../../modules/auth/domain/repositories/password_recovery.dart';
import '../../modules/auth/presentation/bloc/auth_bloc.dart';
import '../../modules/cadastro/data/datasources/usuario_datasource.dart';
import '../../modules/cadastro/data/datasources/usuario_supabase_datasource.dart';
import '../../modules/cadastro/data/repositories/usuario_repository_impl.dart';
import '../../modules/cadastro/domain/repositories/usuario_repository.dart';
import '../../modules/cadastro/presentation/bloc/usuario_bloc.dart';
import '../../modules/cadastro/presentation/controllers/cadastro_controller.dart';
import '../../modules/consultas/data/datasources/consulta_datasource.dart';
import '../../modules/consultas/data/repositories/consulta_repository.dart';
import '../../modules/consultas/presentation/controllers/consulta_controller.dart';
import '../../modules/financeiro/data/financeiro_supabase.dart';
import '../../modules/financeiro/domain/financeiro.dart';
import '../../modules/grupos/data/datasources/gestao_grupo_datasource.dart';
import '../../modules/grupos/data/repositories/gestao_grupo_repository.dart';
import '../../modules/grupos/domain/tipo_grupo.dart';
import '../../modules/grupos/presentation/controllers/gestao_grupo_controller.dart';
import '../../modules/membros/data/datasources/membro_datasource.dart';
import '../../modules/membros/data/datasources/membro_supabase_datasource.dart';
import '../../modules/membros/data/repositories/membro_repository.dart';
import '../../modules/membros/presentation/controllers/membro_controller.dart';
import '../../modules/notificacoes_push/data/notificacoes_push_supabase.dart';
import '../../modules/organizacao/data/datasources/nucleo_datasource.dart';
import '../../modules/organizacao/data/datasources/organizacao_centelha_datasource.dart';
import '../../modules/organizacao/data/repositories/organizacao_centelha_repository.dart';
import '../../modules/organizacao/presentation/controllers/nucleo_controller.dart';
import '../../modules/organizacao/presentation/controllers/organizacao_centelha_controller.dart';
import '../../modules/usuarios_sistema/data/datasources/usuario_sistema_datasource.dart';
import '../../modules/usuarios_sistema/data/datasources/usuario_sistema_supabase_datasource.dart';
import '../../modules/usuarios_sistema/data/repositories/usuario_sistema_repository.dart';
import '../../modules/usuarios_sistema/data/repositories/usuario_sistema_repository_imp.dart';
import '../../modules/usuarios_sistema/presentation/controllers/usuario_sistema_controller.dart';
import '../services/supabase_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ============ CORE SERVICES ============

  // Supabase Service
  sl.registerLazySingleton<SupabaseService>(() => SupabaseService.instance);

  sl.registerLazySingleton<FinanceiroRepository>(
    () => FinanceiroSupabase(sl()),
  );
  sl.registerLazySingleton<AdvertenciasRepository>(
    () => AdvertenciasSupabase(sl()),
  );
  sl.registerLazySingleton<NotificacoesPushSupabase>(
    () => NotificacoesPushSupabase(sl()),
  );

  // ============ AUTH ============

  // Bloc
  sl.registerFactory<PasswordRecovery>(SupabasePasswordRecovery.new);
  sl.registerFactory(() => AuthBloc(repository: sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(datasource: sl()),
  );

  // Datasource - SUPABASE (substituiu Mock)
  sl.registerLazySingleton<AuthDatasource>(() => AuthSupabaseDatasource(sl()));

  // ============ CADASTRO ============

  // Bloc
  sl.registerFactory(() => UsuarioBloc(repository: sl()));

  // Repository
  sl.registerLazySingleton<UsuarioRepository>(
    () => UsuarioRepositoryImpl(datasource: sl()),
  );

  // Datasource - SUPABASE (substituiu Mock)
  sl.registerLazySingleton<UsuarioDatasource>(
    () => UsuarioSupabaseDatasource(sl()),
  );

  // ============ MEMBROS ============

  // Repository
  sl.registerLazySingleton<MembroRepository>(() => MembroRepositoryImpl(sl()));

  // Datasource - SUPABASE (substituiu Mock)
  sl.registerLazySingleton<MembroDatasource>(
    () => MembroSupabaseDatasource(sl()),
  );

  // ============ CONSULTAS ============

  // Repository
  sl.registerLazySingleton<ConsultaRepository>(
    () => ConsultaRepositoryImpl(sl()),
  );

  // Datasource
  sl.registerLazySingleton<ConsultaDatasource>(() => ConsultaDatasourceImpl());

  // ============ USUÁRIOS SISTEMA ============

  // Repository
  sl.registerLazySingleton<UsuarioSistemaRepository>(
    () => UsuarioSistemaRepositoryImpl(sl()),
  );

  // Datasource - SUPABASE (substituiu Mock)
  sl.registerLazySingleton<UsuarioSistemaDatasource>(
    () => UsuarioSistemaSupabaseDatasource(sl()),
  );

  // ============ ORGANIZACAO (NÚCLEOS) ============

  // Datasource - SUPABASE
  sl.registerLazySingleton<NucleoSupabaseDatasource>(
    () => NucleoSupabaseDatasource(sl()),
  );

  sl.registerLazySingleton<OrganizacaoCentelhaDatasource>(
    () => OrganizacaoCentelhaDatasourceImpl(),
  );

  sl.registerLazySingleton<OrganizacaoCentelhaRepository>(
    () => OrganizacaoCentelhaRepositoryImpl(sl()),
  );

  // ============ GETX CONTROLLERS ============
  // Registrar depois de todos os datasources e repositories

  Get.put(CadastroController(sl<UsuarioDatasource>()));
  Get.put(MembroController(sl<MembroRepository>()));
  Get.put(ConsultaController(sl<ConsultaRepository>()));
  for (final tipo in TipoGrupo.values) {
    Get.create(
      () => GestaoGrupoController(
        GestaoGrupoRepository(GestaoGrupoDatasource(sl(), tipo)),
      ),
      tag: tipo.codigo,
    );
  }
  Get.put(UsuarioSistemaController(sl<UsuarioSistemaRepository>()));
  Get.put(NucleoController(sl<NucleoSupabaseDatasource>()));
  Get.put(OrganizacaoCentelhaController(sl<OrganizacaoCentelhaRepository>()));
}
