import 'package:centelha_claudia/core/navigation/app_menus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('não exibe a opção de importar sistema antigo no menu', () {
    bool hasLegacyImport(MenuItem item) =>
        item.title == 'Importar Sistema Antigo' ||
        item.subItems?.any(hasLegacyImport) == true;

    expect(AppMenus.menuItems.any(hasLegacyImport), isFalse);
  });
}
