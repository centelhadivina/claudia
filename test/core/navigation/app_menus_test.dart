import 'package:centelha_claudia/core/navigation/app_menus.dart';
import 'package:centelha_claudia/modules/auth/domain/entities/usuario_sistema.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('não exibe a opção de importar sistema antigo no menu', () {
    bool hasLegacyImport(MenuItem item) =>
        item.title == 'Importar Sistema Antigo' ||
        item.subItems?.any(hasLegacyImport) == true;

    expect(AppMenus.menuItems.any(hasLegacyImport), isFalse);
  });

  test('oferece as páginas de escala para níveis 3 e 4', () {
    final menu = AppMenus.menuItems.singleWhere(
      (item) => item.title == 'Escalas',
    );

    expect(menu.nivelRequerido, NivelAcesso.nivel3);
    expect(menu.subItems?.map((item) => item.route), [
      '/escalas/configurar',
      '/escalas/historico',
    ]);
    expect(
      menu.subItems!.every((item) => item.nivelRequerido == NivelAcesso.nivel3),
      isTrue,
    );
  });
}
