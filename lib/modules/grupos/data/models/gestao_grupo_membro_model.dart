import '../../domain/entities/gestao_grupo_membro.dart';

class Participacao extends GestaoGrupoMembro {
  final String id;
  final String grupoId;
  final String membroId;

  Participacao(Map<String, dynamic> row, Map<String, dynamic>? pessoa)
    : id = row['id'],
      grupoId = row['grupo_id'],
      membroId = row['membro_id'],
      super(
        numeroCadastro: pessoa?['cadastro'] ?? '',
        nome: pessoa?['nome'] ?? row['membro_nome'],
        status: pessoa?['status'] ?? 'Cadastro indisponível',
        atividadeEspiritual: row['atividade_espiritual'] ?? '',
        nomeGrupo: row['grupos']['nome'],
        funcao: row['funcao'],
        dataUltimaAlteracao: DateTime.tryParse(row['updated_at'] ?? ''),
      );
}
