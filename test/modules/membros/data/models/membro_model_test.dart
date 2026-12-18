import 'package:centelha_claudia/modules/membros/data/models/membro_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializa e carrega padrinho e madrinha como campos próprios', () {
    const membro = MembroModel(
      id: 'membro-1',
      numeroCadastro: '123',
      cpf: '12345678900',
      nome: 'Pessoa de teste',
      nucleo: '001',
      status: 'Membro ativo',
      funcao: 'Médium',
      classificacao: 'Grau verde',
      diaSessao: 'Sexta-feira',
      padrinhoBatismo: 'João da Silva',
      madrinhaBatismo: 'Maria da Silva',
    );

    final json = membro.toJson();
    final carregado = MembroModel.fromJson(json);

    expect(json['padrinho_batismo'], 'JOÃO DA SILVA');
    expect(json['madrinha_batismo'], 'MARIA DA SILVA');
    expect(carregado.padrinhoBatismo, 'JOÃO DA SILVA');
    expect(carregado.madrinhaBatismo, 'MARIA DA SILVA');
  });
}
