import 'package:centelha_claudia/modules/membros/data/datasources/membro_datasource.dart';
import 'package:centelha_claudia/modules/membros/data/models/membro_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MembroDatasourceImpl datasource;

  setUp(() {
    datasource = MembroDatasourceImpl();
  });

  test(
    'busca cadastro com ou sem zeros à esquerda sem aceitar sufixos',
    () async {
      await datasource.adicionarMembro(
        const MembroModel(
          id: 'target',
          numeroCadastro: '0053',
          cpf: '',
          nome: 'Pessoa alvo',
          nucleo: '',
          status: '',
          funcao: '',
          classificacao: '',
          diaSessao: '',
        ),
      );
      await datasource.adicionarMembro(
        const MembroModel(
          id: 'suffix',
          numeroCadastro: '0453',
          cpf: '',
          nome: 'Pessoa com sufixo igual',
          nucleo: '',
          status: '',
          funcao: '',
          classificacao: '',
          diaSessao: '',
        ),
      );

      for (final numero in ['53', '0053']) {
        expect(datasource.getMembroPorNumero(numero)?.id, 'target');
      }
    },
  );

  test('pesquisa parte do nome sem diferenciar maiúsculas e minúsculas', () {
    final resultados = datasource.pesquisarPorNome('mArIa');

    expect(resultados.single.nome, 'Maria Silva Santos');
  });
}
