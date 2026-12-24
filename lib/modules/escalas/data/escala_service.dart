import '../../membros/data/repositories/membro_repository.dart';
import '../../membros/domain/entities/membro.dart';
import '../domain/entities/escala.dart';
import '../domain/services/escala_gerador.dart';
import 'escala_supabase.dart';

class EscalaService {
  EscalaService({
    required EscalaSupabase datasource,
    required MembroRepository membros,
  }) : _datasource = datasource,
       _membros = membros;

  final EscalaSupabase _datasource;
  final MembroRepository _membros;

  Future<List<Membro>> carregarMembros() async {
    await _membros.garantirDadosCarregados();
    return _membros.getMembros();
  }

  Future<List<Escala>> listar() => _datasource.listar();

  Future<Escala> gerar(EscalaGeracaoRequest request) async {
    final membros = await carregarMembros();
    final historico = await _datasource.listar();
    final escala = EscalaGerador.gerar(
      request: request,
      membros: membros,
      historico: historico,
    );
    return _datasource.criar(escala);
  }

  Future<Escala> atualizar(Escala escala) => _datasource.atualizar(escala);
}
