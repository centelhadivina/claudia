import 'package:centelha_claudia/modules/usuarios_sistema/data/models/usuario_sistema_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Alterar acesso financeiro não carrega nem regrava a senha', () {
    final perfil = UsuarioSistemaModel.fromJson({
      'id': 'perfil',
      'nome': 'Tesouraria',
      'email': 'teste@example.org',
      'nivel_permissao': 1,
      'financeiro': false,
      'senha_hash': 'valor-antigo',
      'created_at': '2026-12-16T12:00:00Z',
    });
    final atualizado = UsuarioSistemaModel.fromEntity(
      perfil.copyWith(financeiro: true),
    );
    expect(perfil.senha, isEmpty);
    expect(atualizado.toJson(), isNot(contains('senha_hash')));
    expect(atualizado.toJson()['financeiro'], isTrue);
    expect(atualizado.nivelPermissao, 1);
  });
}
