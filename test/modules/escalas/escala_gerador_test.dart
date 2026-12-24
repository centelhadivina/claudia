import 'package:centelha_claudia/modules/escalas/domain/entities/escala.dart';
import 'package:centelha_claudia/modules/escalas/domain/services/escala_gerador.dart';
import 'package:centelha_claudia/modules/membros/domain/entities/membro.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EscalaGerador', () {
    test('aplica o rodízio global de três meses entre tipos de escala', () {
      final membro = _membro('1');
      final anterior = _escala(
        data: DateTime(2026, 1, 15),
        tipo: TipoEscala.festa,
        designacoes: [_designacao(membro)],
      );

      expect(
        () => EscalaGerador.gerar(
          request: _request(DateTime(2026, 4, 14)),
          membros: [membro],
          historico: [anterior],
        ),
        throwsA(isA<EscalaGeracaoException>()),
      );

      final escalaElegivel = EscalaGerador.gerar(
        request: _request(DateTime(2026, 4, 15)),
        membros: [membro],
        historico: [anterior],
      );
      expect(escalaElegivel.designacoes.single.membroId, membro.id);
    });

    test('não escala flutuantes nem dirigentes em vagas de festa', () {
      final regular = _membro('1');
      final estagiario = _membro('4', nome: 'Estagiário', status: 'Estagiário');
      final flutuante = _membro('2', diaSessao: 'Flutuante');
      final dirigente = _membro('3', funcao: 'Dirigente');

      final candidatos = EscalaGerador.candidatos(
        membros: [regular, estagiario, flutuante, dirigente],
        perfil: 'Médium',
        tarefaComBebida: false,
      );

      expect(candidatos.map((membro) => membro.id).toSet(), {
        regular.id,
        estagiario.id,
      });
    });

    test('filtra participantes pelo núcleo escolhido', () {
      final doCcu = _membro('1');
      final doCpo = _membro('2', nucleo: 'CPO');

      final candidatos = EscalaGerador.candidatos(
        membros: [doCcu, doCpo],
        perfil: 'Grau vermelho',
        tarefaComBebida: false,
        nucleo: 'CCU',
      );

      expect(candidatos.map((membro) => membro.id), [doCcu.id]);
    });

    test('limita Oju a três e não permite designá-lo para bebida', () {
      final oju = _membro('oju', classificacao: 'Oju');
      final quatroOju = _request(
        DateTime(2026, 5, 1),
        vagas: const [
          EscalaVagaConfig(
            grupo: 'Oju A',
            perfil: 'Oju',
            horario: '19:00',
            quantidade: 2,
          ),
          EscalaVagaConfig(
            grupo: 'Oju B',
            perfil: 'Oju',
            horario: '19:00',
            quantidade: 2,
          ),
        ],
      );

      expect(
        () => EscalaGerador.gerar(
          request: quatroOju,
          membros: [oju],
          historico: const [],
        ),
        throwsA(isA<EscalaGeracaoException>()),
      );
      expect(
        () => EscalaGerador.gerar(
          request: _request(
            DateTime(2026, 5, 1),
            vagas: const [
              EscalaVagaConfig(
                grupo: 'Oju',
                perfil: 'Oju',
                horario: '19:00',
                quantidade: 1,
                tarefaComBebida: true,
              ),
            ],
          ),
          membros: [oju],
          historico: const [],
        ),
        throwsA(isA<EscalaGeracaoException>()),
      );
    });

    test(
      'prioriza quem está há mais tempo sem escala e não duplica pessoas',
      () {
        final primeiro = _membro('1', nome: 'Ana');
        final segundo = _membro('2', nome: 'Bia');
        final anterior = _escala(
          data: DateTime(2025, 1, 1),
          tipo: TipoEscala.atendimento,
          designacoes: [_designacao(primeiro)],
        );

        final escala = EscalaGerador.gerar(
          request: _request(
            DateTime(2026, 1, 1),
            vagas: const [
              EscalaVagaConfig(
                grupo: 'Vermelho',
                perfil: 'Grau vermelho',
                horario: '19:00',
                quantidade: 2,
              ),
            ],
          ),
          membros: [primeiro, segundo],
          historico: [anterior],
        );

        expect(
          escala.designacoes.map((designacao) => designacao.membroId).toSet(),
          {primeiro.id, segundo.id},
        );
        expect(escala.designacoes.first.membroId, segundo.id);
      },
    );
  });
}

Membro _membro(
  String id, {
  String nome = 'Pessoa',
  String status = 'Membro ativo',
  String funcao = 'Médium',
  String classificacao = 'Grau vermelho',
  String diaSessao = 'Terça-feira',
  String nucleo = 'CCU',
  String? cargoLideranca,
}) => Membro(
  id: id,
  numeroCadastro: id,
  cpf: id,
  nome: nome,
  nucleo: nucleo,
  status: status,
  funcao: funcao,
  classificacao: classificacao,
  diaSessao: diaSessao,
  cargoLideranca: cargoLideranca,
);

EscalaDesignacao _designacao(Membro membro) => EscalaDesignacao(
  chave: '1',
  grupo: 'Arrumação - grupo 1',
  perfil: 'Médium',
  horario: '17:00',
  membroId: membro.id!,
  membroNome: membro.nome,
  numeroCadastro: membro.numeroCadastro,
  tarefaComBebida: false,
);

Escala _escala({
  required DateTime data,
  required TipoEscala tipo,
  required List<EscalaDesignacao> designacoes,
}) => Escala(
  id: 'histórico',
  tipo: tipo,
  titulo: 'Evento anterior',
  data: data,
  horario: '19:00',
  designacoes: designacoes,
);

EscalaGeracaoRequest _request(
  DateTime data, {
  List<EscalaVagaConfig> vagas = const [
    EscalaVagaConfig(
      grupo: 'Grau vermelho',
      perfil: 'Grau vermelho',
      horario: '19:00',
      quantidade: 1,
    ),
  ],
}) => EscalaGeracaoRequest(
  tipo: TipoEscala.atendimento,
  titulo: 'Consulta',
  data: data,
  horario: '19:00',
  vagas: vagas,
);
