import 'package:centelha_claudia/modules/cadastro/data/datasources/usuario_datasource.dart';
import 'package:centelha_claudia/modules/cadastro/data/models/usuario_model.dart';
import 'package:centelha_claudia/modules/cadastro/presentation/controllers/cadastro_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _UsuarioDatasource extends Fake implements UsuarioDatasource {
  @override
  Future<List<UsuarioModel>> getUsuarios() async => [
    const UsuarioModel(
      id: 'target',
      nome: 'Pessoa alvo',
      cpf: '',
      numeroCadastro: '0053',
    ),
    const UsuarioModel(
      id: 'suffix',
      nome: 'Pessoa com sufixo igual',
      cpf: '',
      numeroCadastro: '0453',
    ),
  ];
}

void main() {
  test(
    'busca número completo sem retornar cadastros com o mesmo sufixo',
    () async {
      final controller = CadastroController(_UsuarioDatasource());
      await controller.carregarUsuarios();

      for (final numero in ['53', '0053']) {
        await controller.pesquisar(numero: numero);

        expect(controller.searchResults.map((usuario) => usuario.id).toList(), [
          'target',
        ]);
      }
    },
  );

  test('busca parte do nome sem diferenciar maiúsculas e minúsculas', () async {
    final controller = CadastroController(_UsuarioDatasource());
    await controller.carregarUsuarios();

    await controller.pesquisar(nome: 'PESSOA');

    expect(controller.searchResults.map((usuario) => usuario.id).toList(), [
      'target',
      'suffix',
    ]);
  });
}
