import '../../data/datasources/gestao_grupo_datasource.dart';
import '../../data/models/gestao_grupo_membro_model.dart';
import '../../data/repositories/gestao_grupo_repository.dart';
import '../../../organizacao/domain/entities/grupo.dart';

class GestaoGrupoController {
  final GestaoGrupoRepository repository;
  GestaoGrupoController(this.repository);
  List<Grupo> grupos = [];
  List<String> atividades = [];
  List<Registro> ativos = [];
  List<Participacao> membros = [];

  Future<void> carregarTodos() async {
    final dados = await repository.carregar();
    grupos = dados.grupos;
    atividades = dados.atividades;
    ativos = dados.ativos;
    membros = dados.membros;
  }

  List<Registro> disponiveis(String grupo) {
    final ids = membros
        .where((m) => m.grupoId == grupo)
        .map((m) => m.membroId)
        .toSet();
    return ativos.where((p) => !ids.contains(p['id'])).toList();
  }

  List<Participacao> filtrar({
    String? atividadeEspiritual,
    String? nomeGrupo,
    String? funcao,
    String? grupoId,
  }) => membros
      .where(
        (m) =>
            (grupoId == null || m.grupoId == grupoId) &&
            (atividadeEspiritual == null ||
                m.atividadeEspiritual == atividadeEspiritual) &&
            (nomeGrupo == null || m.nomeGrupo == nomeGrupo) &&
            (funcao == null || m.funcao == funcao),
      )
      .toList();
}
