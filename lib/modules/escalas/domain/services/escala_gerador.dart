import '../../../../core/utils/string_utils.dart';
import '../../../membros/domain/entities/membro.dart';
import '../entities/escala.dart';

class EscalaVagaConfig {
  const EscalaVagaConfig({
    required this.grupo,
    required this.perfil,
    required this.horario,
    required this.quantidade,
    this.tarefaComBebida = false,
  });

  final String grupo;
  final String perfil;
  final String horario;
  final int quantidade;
  final bool tarefaComBebida;
}

class EscalaGeracaoRequest {
  const EscalaGeracaoRequest({
    required this.tipo,
    required this.titulo,
    required this.data,
    required this.horario,
    required this.vagas,
    this.nucleo,
  });

  final TipoEscala tipo;
  final String titulo;
  final DateTime data;
  final String horario;
  final String? nucleo;
  final List<EscalaVagaConfig> vagas;
}

class EscalaGeracaoException implements Exception {
  const EscalaGeracaoException(this.message);

  final String message;

  @override
  String toString() => message;
}

class EscalaGerador {
  static const intervaloRodizioMeses = 3;
  static const quantidadeMaximaOju = 3;

  static Escala gerar({
    required EscalaGeracaoRequest request,
    required List<Membro> membros,
    required List<Escala> historico,
  }) {
    if (request.vagas.any((vaga) => vaga.quantidade < 0)) {
      throw const EscalaGeracaoException(
        'A quantidade de participantes não pode ser negativa.',
      );
    }
    if (request.vagas.every((vaga) => vaga.quantidade == 0)) {
      throw const EscalaGeracaoException(
        'Configure pelo menos uma vaga para gerar a escala.',
      );
    }

    final quantidadeOju = request.vagas
        .where((vaga) => _normalizar(vaga.perfil) == 'oju')
        .fold<int>(0, (total, vaga) => total + vaga.quantidade);
    if (quantidadeOju > quantidadeMaximaOju) {
      throw const EscalaGeracaoException(
        'A escala de atendimento permite no máximo 3 Oju.',
      );
    }

    final duplicada = historico.any(
      (escala) =>
          escala.tipo == request.tipo &&
          escala.titulo.trim().toLowerCase() ==
              request.titulo.trim().toLowerCase() &&
          _dataIgual(escala.data, request.data) &&
          escala.horario == request.horario &&
          escala.nucleo == request.nucleo,
    );
    if (duplicada) {
      throw const EscalaGeracaoException(
        'Já existe uma escala para esse evento, data, horário e núcleo.',
      );
    }

    final ultimoUso = <String, DateTime>{};
    for (final escala in historico) {
      if (escala.data.isAfter(request.data)) continue;
      for (final designacao in escala.designacoes) {
        final anterior = ultimoUso[designacao.membroId];
        if (anterior == null || escala.data.isAfter(anterior)) {
          ultimoUso[designacao.membroId] = escala.data;
        }
      }
    }

    final designacoes = <EscalaDesignacao>[];
    final usadosNaEscala = <String>{};

    for (var indexVaga = 0; indexVaga < request.vagas.length; indexVaga++) {
      final vaga = request.vagas[indexVaga];
      if (vaga.tarefaComBebida && _normalizar(vaga.perfil) == 'oju') {
        throw const EscalaGeracaoException(
          'Oju não pode ser designado para tarefa com bebida.',
        );
      }

      for (var indexPessoa = 0; indexPessoa < vaga.quantidade; indexPessoa++) {
        final elegiveis =
            membros
                .where(
                  (membro) =>
                      _podeExecutar(membro, vaga) &&
                      _correspondeAoNucleo(membro, request.nucleo) &&
                      membro.id != null &&
                      membro.id!.isNotEmpty &&
                      !usadosNaEscala.contains(membro.id) &&
                      _cumpriuRodizio(ultimoUso[membro.id], request.data),
                )
                .toList()
              ..sort((a, b) {
                final usoA = ultimoUso[a.id];
                final usoB = ultimoUso[b.id];
                if (usoA == null && usoB != null) return -1;
                if (usoA != null && usoB == null) return 1;
                if (usoA != null && usoB != null) {
                  final porData = usoA.compareTo(usoB);
                  if (porData != 0) return porData;
                }
                return a.nome.compareTo(b.nome);
              });

        if (elegiveis.isEmpty) {
          throw EscalaGeracaoException(
            'Não há participantes elegíveis para ${vaga.grupo} '
            '(${indexPessoa + 1}/${vaga.quantidade}). Revise quantidade, '
            'classificação, núcleo e rodízio de 3 meses.',
          );
        }

        final membro = elegiveis.first;
        final id = membro.id!;
        usadosNaEscala.add(id);
        ultimoUso[id] = request.data;
        designacoes.add(
          EscalaDesignacao(
            chave: '${indexVaga + 1}-${indexPessoa + 1}',
            grupo: vaga.grupo,
            perfil: vaga.perfil,
            horario: vaga.horario,
            membroId: id,
            membroNome: membro.nome,
            numeroCadastro: membro.numeroCadastro,
            tarefaComBebida: vaga.tarefaComBebida,
          ),
        );
      }
    }

    return Escala(
      tipo: request.tipo,
      titulo: request.titulo.trim(),
      data: DateTime(request.data.year, request.data.month, request.data.day),
      horario: request.horario,
      nucleo: request.nucleo,
      designacoes: designacoes,
    );
  }

  static List<Membro> candidatos({
    required List<Membro> membros,
    required String perfil,
    required bool tarefaComBebida,
    String? nucleo,
    DateTime? data,
    List<Escala> historico = const [],
  }) =>
      membros
          .where(
            (membro) =>
                _pessoaAtiva(membro) &&
                !_flutuante(membro) &&
                !_dirigente(membro) &&
                membro.id != null &&
                membro.id!.isNotEmpty &&
                _correspondeAoNucleo(membro, nucleo) &&
                _cumpriuRodizio(
                  _ultimaEscala(membro.id!, historico, data),
                  data ?? DateTime.now(),
                ) &&
                !(tarefaComBebida && _classificacao(membro) == 'oju') &&
                _correspondeAoPerfil(membro, perfil),
          )
          .toList()
        ..sort((a, b) => a.nome.compareTo(b.nome));

  static bool _podeExecutar(Membro membro, EscalaVagaConfig vaga) {
    if (!_pessoaAtiva(membro) || _flutuante(membro) || _dirigente(membro)) {
      return false;
    }
    if (vaga.tarefaComBebida && _classificacao(membro) == 'oju') return false;
    if (vaga.grupo.startsWith('Arrumação') ||
        vaga.grupo == 'Desarrumação' ||
        _normalizar(vaga.perfil) == 'medium') {
      return _normalizar(membro.funcao).contains('medium');
    }
    return _correspondeAoPerfil(membro, vaga.perfil);
  }

  static bool _correspondeAoPerfil(Membro membro, String perfil) {
    final perfilNormalizado = _normalizar(perfil);
    if (perfilNormalizado == 'medium') {
      return _normalizar(membro.funcao).contains('medium');
    }
    if (perfilNormalizado == 'cambono') {
      return _normalizar(membro.funcao).contains('cambon');
    }
    return _classificacao(membro) == perfilNormalizado &&
        _normalizar(membro.funcao).contains('medium');
  }

  static bool _pessoaAtiva(Membro membro) {
    final status = _normalizar(membro.status);
    return status == 'membro ativo' ||
        status == 'ativo' ||
        status == 'estagiario';
  }

  static bool _flutuante(Membro membro) =>
      _normalizar(membro.diaSessao).contains('flutuante');

  static bool _correspondeAoNucleo(Membro membro, String? nucleo) =>
      nucleo == null || _normalizar(membro.nucleo) == _normalizar(nucleo);

  static DateTime? _ultimaEscala(
    String membroId,
    List<Escala> historico,
    DateTime? data,
  ) {
    DateTime? ultima;
    for (final escala in historico) {
      if (data != null && escala.data.isAfter(data)) continue;
      if (escala.designacoes.any(
        (designacao) => designacao.membroId == membroId,
      )) {
        if (ultima == null || escala.data.isAfter(ultima)) ultima = escala.data;
      }
    }
    return ultima;
  }

  static bool _dataIgual(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _dirigente(Membro membro) {
    final dados = [
      membro.funcao,
      membro.classificacao,
      membro.cargoLideranca ?? '',
    ].map(_normalizar);
    return dados.any(
      (valor) => valor.contains('dirigent') || valor.contains('diretor'),
    );
  }

  static String _classificacao(Membro membro) =>
      _normalizar(membro.classificacao);

  static String _normalizar(String valor) => normalizarParaBusca(valor);

  static bool _cumpriuRodizio(DateTime? ultimaEscala, DateTime data) {
    if (ultimaEscala == null) return true;
    final dataElegivel = _adicionarMeses(ultimaEscala, intervaloRodizioMeses);
    return !data.isBefore(dataElegivel);
  }

  static DateTime _adicionarMeses(DateTime data, int meses) {
    final mesAbsoluto = data.month - 1 + meses;
    final ano = data.year + mesAbsoluto ~/ 12;
    final mes = mesAbsoluto % 12 + 1;
    final ultimoDia = DateTime(ano, mes + 1, 0).day;
    return DateTime(ano, mes, data.day > ultimoDia ? ultimoDia : data.day);
  }
}
