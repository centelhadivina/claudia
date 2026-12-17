import '../datasources/gestao_grupo_datasource.dart';
import '../models/gestao_grupo_membro_model.dart';
import '../../../organizacao/domain/entities/grupo.dart';

class GestaoGrupoRepository {
  final GestaoGrupoDatasource dados;
  GestaoGrupoRepository(this.dados);

  Future<
    ({
      List<Grupo> grupos,
      List<String> atividades,
      List<Registro> ativos,
      List<Participacao> membros,
    })
  >
  carregar() async {
    final (catalogo, pessoas, vinculos) = await (
      dados.grupos(),
      dados.pessoas(),
      dados.vinculos(),
    ).wait;
    final porId = {for (final p in pessoas) p['id']: p};
    final membros =
        vinculos.map((v) => Participacao(v, porId[v['membro_id']])).toList()
          ..sort((a, b) => a.nome.compareTo(b.nome));
    return (
      grupos: catalogo
          .where((g) => g['tipo'] == dados.tipo)
          .map(Grupo.fromJson)
          .toList(),
      atividades: catalogo
          .where((g) => g['tipo'] == 'atividade_espiritual')
          .map((g) => g['nome'] as String)
          .toSet()
          .toList(),
      ativos: pessoas
          .where(
            (p) =>
                p['status']?.toString().trim().toUpperCase() == 'MEMBRO ATIVO',
          )
          .toList(),
      membros: membros,
    );
  }
}
