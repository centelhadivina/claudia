import 'package:centelha_claudia/modules/membros/domain/entities/membro.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'copyWith can clear managed group fields without clearing other data',
    () {
      const membro = Membro(
        numeroCadastro: '123',
        cpf: '12345678900',
        nome: 'Pessoa de teste',
        nucleo: '001',
        status: 'Membro ativo',
        funcao: 'Médium',
        classificacao: 'Grau verde',
        diaSessao: 'Sexta-feira',
        grupoTarefa: 'Apoio',
        acaoSocial: 'Sopão',
        grupoTrabalhoEspiritual: 'Camarinhas',
        cargoLideranca: 'Presidente',
      );

      final atualizado = membro.copyWith(
        clearGrupoTarefa: true,
        clearAcaoSocial: true,
        clearGrupoTrabalhoEspiritual: true,
      );

      expect(atualizado.grupoTarefa, isNull);
      expect(atualizado.acaoSocial, isNull);
      expect(atualizado.grupoTrabalhoEspiritual, isNull);
      expect(atualizado.cargoLideranca, 'Presidente');
      expect(atualizado.nome, membro.nome);
    },
  );

  test('copyWith can clear baptism godparents independently', () {
    const membro = Membro(
      numeroCadastro: '123',
      cpf: '12345678900',
      nome: 'Pessoa de teste',
      nucleo: '001',
      status: 'Membro ativo',
      funcao: 'Médium',
      classificacao: 'Grau verde',
      diaSessao: 'Sexta-feira',
      padrinhoBatismo: 'João',
      madrinhaBatismo: 'Maria',
    );

    final atualizado = membro.copyWith(clearPadrinhoBatismo: true);

    expect(atualizado.padrinhoBatismo, isNull);
    expect(atualizado.madrinhaBatismo, 'Maria');
  });
}
