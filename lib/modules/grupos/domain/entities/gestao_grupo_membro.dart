import 'package:equatable/equatable.dart';

/// Entidade que representa a participação de um membro em um grupo
class GestaoGrupoMembro extends Equatable {
  final String numeroCadastro;
  final String nome;
  final String status;
  final String atividadeEspiritual;
  final String nomeGrupo;
  final String funcao;
  final DateTime? dataUltimaAlteracao;

  const GestaoGrupoMembro({
    required this.numeroCadastro,
    required this.nome,
    required this.status,
    required this.atividadeEspiritual,
    required this.nomeGrupo,
    required this.funcao,
    this.dataUltimaAlteracao,
  });

  @override
  List<Object?> get props => [
    numeroCadastro,
    nome,
    status,
    atividadeEspiritual,
    nomeGrupo,
    funcao,
    dataUltimaAlteracao,
  ];

  GestaoGrupoMembro copyWith({
    String? numeroCadastro,
    String? nome,
    String? status,
    String? atividadeEspiritual,
    String? nomeGrupo,
    String? funcao,
    DateTime? dataUltimaAlteracao,
  }) {
    return GestaoGrupoMembro(
      numeroCadastro: numeroCadastro ?? this.numeroCadastro,
      nome: nome ?? this.nome,
      status: status ?? this.status,
      atividadeEspiritual: atividadeEspiritual ?? this.atividadeEspiritual,
      nomeGrupo: nomeGrupo ?? this.nomeGrupo,
      funcao: funcao ?? this.funcao,
      dataUltimaAlteracao: dataUltimaAlteracao ?? this.dataUltimaAlteracao,
    );
  }
}
