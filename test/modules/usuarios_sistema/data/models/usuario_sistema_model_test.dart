import 'package:flutter_test/flutter_test.dart';

import 'package:centelha_claudia/modules/usuarios_sistema/data/models/usuario_sistema_model.dart';

void main() {
  group('UsuarioSistemaModel', () {
    final model = UsuarioSistemaModel(
      id: '',
      numeroCadastro: '123',
      nome: 'Usuário de teste',
      email: 'teste@example.com',
      senha: 'senha-segura',
      nivelPermissao: 2,
      ativo: true,
      dataCriacao: DateTime.utc(2026, 12, 17),
    );

    test('does not serialize the password into the database payload', () {
      final json = model.toJson();

      expect(json, isNot(contains('senha')));
      expect(json, isNot(contains('senha_hash')));
      expect(json, isNot(contains('password')));
    });

    test('includes the password only in the Auth creation request', () {
      final payload = model.toCreateUserPayload();

      expect(payload['password'], 'senha-segura');
      expect(payload, isNot(contains('senha_hash')));
    });
  });
}
