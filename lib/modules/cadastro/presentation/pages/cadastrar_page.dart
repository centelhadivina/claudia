import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../../core/constants/usuario_constants.dart';
import '../../../../core/navigation/claudia_layout.dart';
import '../../domain/entities/usuario.dart';
import '../controllers/cadastro_controller.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../organizacao/presentation/controllers/nucleo_controller.dart';

class CadastrarPage extends StatefulWidget {
  const CadastrarPage({super.key});

  @override
  State<CadastrarPage> createState() => _CadastrarPageState();
}

class _CadastrarPageState extends State<CadastrarPage> {
  static const _tabLabels = [
    'Dados pessoais',
    'Contato',
    'Endereço',
    'Núcleo',
    'Batismo',
    'Responsável',
  ];

  final _sectionFormKeys = List.generate(
    _tabLabels.length,
    (_) => GlobalKey<FormState>(),
  );
  final _tabsWithErrors = List<bool>.filled(_tabLabels.length, false);
  final Map<TextEditingController, GlobalKey<FormFieldState>> _fieldKeys = {};
  final Map<TextEditingController, FocusNode> _fieldFocusNodes = {};
  final _nucleoFieldKey = GlobalKey<FormFieldState>();
  final _nucleoFocusNode = FocusNode();
  final controller = Get.find<CadastroController>();
  final nucleoController = Get.find<NucleoController>();

  final cpfMask = MaskTextInputFormatter(
    mask: '###.###.###-##',
    filter: {'#': RegExp(r'[0-9]')},
  );
  final telefoneMask = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );
  final cepMask = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {'#': RegExp(r'[0-9]')},
  );

  final nomeController = TextEditingController();
  final cpfController = TextEditingController();
  final dataNascimentoController = TextEditingController();
  final telefoneController = TextEditingController();
  final emailController = TextEditingController();
  final enderecoController = TextEditingController();
  final bairroController = TextEditingController();
  final cidadeController = TextEditingController();
  final estadoController = TextEditingController();
  final cepController = TextEditingController();
  final apelido1Controller = TextEditingController();
  final apelido2Controller = TextEditingController();
  final nomeResponsavelController = TextEditingController();
  final telefoneResponsavelController = TextEditingController();
  final emailResponsavelController = TextEditingController();
  final dataBatismoController = TextEditingController();
  final mediumCelebranteBatismoController = TextEditingController();
  final guiaCelebranteBatismoController = TextEditingController();
  final padrinhoBatismoController = TextEditingController();
  final madrinhaBatismoController = TextEditingController();

  String? nucleoSelecionado;
  String? estadoCivilSelecionado;
  String? sexoSelecionado;
  String? tipoSanguineoSelecionado;
  DateTime? dataNascimento;
  DateTime? dataBatismo;
  int _activeTab = 0;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    nucleoController.carregarNucleos(apenasAtivos: true);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(body: Center(child: Text('Não autenticado')));
        }

        return PopScope<Object?>(
          canPop: !_hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _cancelar();
          },
          child: ClaudiaLayout(
            usuario: state.usuario,
            breadcrumb: 'Cadastros > Novo cadastro',
            child: _buildFormContent(),
          ),
        );
      },
    );
  }

  Widget _buildFormContent() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 620;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: EdgeInsets.all(isNarrow ? 16 : 28),
                child: Column(
                  children: [
                    _buildPageHeader(isNarrow),
                    const SizedBox(height: 20),
                    Expanded(
                      child: Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _buildTabBar(),
                            const Divider(height: 1),
                            Expanded(
                              child: IndexedStack(
                                index: _activeTab,
                                children: [
                                  _buildTabForm(0, _buildPersonalTab()),
                                  _buildTabForm(1, _buildContactTab()),
                                  _buildTabForm(2, _buildAddressTab()),
                                  _buildTabForm(3, _buildNucleusTab()),
                                  _buildTabForm(4, _buildBaptismTab()),
                                  _buildTabForm(5, _buildResponsibleTab()),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            _buildFormActions(isNarrow),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildPageHeader(bool isNarrow) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Novo cadastro',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '* Campos obrigatórios',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
        ),
      ],
    );
    final importButton = OutlinedButton.icon(
      onPressed: () => Get.toNamed('/importar-excel'),
      icon: const Icon(Icons.file_upload_outlined, size: 20),
      label: const Text('Importar dados'),
    );

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerRight, child: importButton),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: title),
        importButton,
      ],
    );
  }

  Widget _buildTabBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_tabLabels.length, (index) {
          final selected = index == _activeTab;
          return InkWell(
            onTap: () => setState(() => _activeTab = index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _tabLabels[index],
                        style: TextStyle(
                          color: selected
                              ? const Color(0xFF105C32)
                              : const Color(0xFF475569),
                          fontSize: 14,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (_tabsWithErrors[index]) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.error_outline,
                          size: 15,
                          color: Color(0xFFDC2626),
                        ),
                      ],
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 3,
                  width: selected ? 120 : 0,
                  color: const Color(0xFF187A43),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabForm(int index, Widget child) {
    return Form(
      key: _sectionFormKeys[index],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  Widget _buildPersonalTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCampoTexto(
          controller: nomeController,
          label: 'Nome completo *',
          validator: (value) =>
              value?.trim().isEmpty ?? true ? 'Campo obrigatório' : null,
        ),
        _buildFieldRow([
          _buildCampoTexto(controller: apelido1Controller, label: 'Apelido 1'),
          _buildCampoTexto(controller: apelido2Controller, label: 'Apelido 2'),
        ]),
        _buildFieldRow([
          _buildCampoTexto(
            controller: cpfController,
            label: 'CPF *',
            hintText: '000.000.000-00',
            mask: cpfMask,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Campo obrigatório';
              if (value!.replaceAll(RegExp(r'[^\d]'), '').length != 11) {
                return 'CPF inválido';
              }
              return null;
            },
          ),
          _buildCampoData(
            controller: dataNascimentoController,
            label: 'Data de nascimento *',
            hintText: 'dd/mm/aaaa',
            onTap: _selecionarData,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Campo obrigatório' : null,
          ),
        ]),
        _buildFieldRow([
          _buildDropdown(
            value: sexoSelecionado,
            label: 'Sexo',
            items: UsuarioConstants.sexoOpcoes,
            onChanged: (value) => sexoSelecionado = value,
          ),
          _buildDropdown(
            value: estadoCivilSelecionado,
            label: 'Estado civil',
            items: UsuarioConstants.estadoCivilOpcoes,
            onChanged: (value) => estadoCivilSelecionado = value,
          ),
          _buildDropdown(
            value: tipoSanguineoSelecionado,
            label: 'Tipo sanguíneo',
            items: UsuarioConstants.tipoSanguineoOpcoes,
            onChanged: (value) => tipoSanguineoSelecionado = value,
          ),
        ], columns: 3),
      ],
    );
  }

  Widget _buildContactTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldRow([
          _buildCampoTexto(
            controller: telefoneController,
            label: 'Telefone *',
            mask: telefoneMask,
            keyboardType: TextInputType.phone,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Campo obrigatório' : null,
          ),
          _buildCampoTexto(
            controller: emailController,
            label: 'E-mail *',
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Campo obrigatório';
              if (!GetUtils.isEmail(value!)) return 'E-mail inválido';
              return null;
            },
          ),
        ]),
      ],
    );
  }

  Widget _buildAddressTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldRow([
          _buildCampoTexto(
            controller: cepController,
            label: 'CEP *',
            hintText: '00000-000',
            mask: cepMask,
            keyboardType: TextInputType.number,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Campo obrigatório' : null,
          ),
          _buildCampoTexto(
            controller: enderecoController,
            label: 'Logradouro *',
            validator: (value) =>
                value?.trim().isEmpty ?? true ? 'Campo obrigatório' : null,
          ),
        ]),
        _buildFieldRow([
          _buildCampoTexto(
            controller: bairroController,
            label: 'Bairro *',
            validator: (value) =>
                value?.trim().isEmpty ?? true ? 'Campo obrigatório' : null,
          ),
          _buildCampoTexto(
            controller: cidadeController,
            label: 'Cidade *',
            validator: (value) =>
                value?.trim().isEmpty ?? true ? 'Campo obrigatório' : null,
          ),
          _buildCampoTexto(
            controller: estadoController,
            label: 'UF *',
            maxLength: 2,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Campo obrigatório' : null,
          ),
        ], columns: 3),
      ],
    );
  }

  Widget _buildNucleusTab() {
    return Obx(() {
      final nucleos = nucleoController.nucleos
          .where((nucleo) => nucleo.ativo)
          .map((nucleo) => '${nucleo.cod} - ${nucleo.nome}')
          .toList();

      if (nucleos.isEmpty) {
        final mensagem = nucleoController.isLoading.value
            ? 'Carregando núcleos...'
            : nucleoController.errorMessage.value.isNotEmpty
            ? 'Falha ao carregar núcleos'
            : 'Nenhum núcleo ativo cadastrado';

        return FormField<String>(
          key: _nucleoFieldKey,
          validator: (_) => 'Nenhum núcleo disponível',
          builder: (state) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Núcleo *',
                border: const OutlineInputBorder(),
                errorText: state.errorText,
              ),
              child: Text(mensagem),
            ),
          ),
        );
      }

      return KeyedSubtree(
        key: ValueKey(nucleos.join('|')),
        child: _buildDropdown(
          value: nucleos.contains(nucleoSelecionado) ? nucleoSelecionado : null,
          label: 'Núcleo *',
          items: nucleos,
          onChanged: (value) => nucleoSelecionado = value,
          validator: (value) => value == null ? 'Campo obrigatório' : null,
          formFieldKey: _nucleoFieldKey,
          focusNode: _nucleoFocusNode,
        ),
      );
    });
  }

  Widget _buildBaptismTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldRow([
          _buildCampoData(
            controller: dataBatismoController,
            label: 'Data de batismo',
            hintText: 'dd/mm/aaaa',
            onTap: _selecionarDataBatismo,
          ),
          _buildCampoTexto(
            controller: mediumCelebranteBatismoController,
            label: 'Médium celebrante',
          ),
        ]),
        _buildCampoTexto(
          controller: guiaCelebranteBatismoController,
          label: 'Guia celebrante',
        ),
        _buildFieldRow([
          _buildCampoTexto(
            controller: padrinhoBatismoController,
            label: 'Padrinho',
          ),
          _buildCampoTexto(
            controller: madrinhaBatismoController,
            label: 'Madrinha',
          ),
        ]),
      ],
    );
  }

  Widget _buildResponsibleTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Obrigatório somente para pessoas menores de 18 anos.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
        ),
        _buildFieldRow([
          _buildCampoTexto(
            controller: nomeResponsavelController,
            label: 'Nome do responsável${_responsavelObrigatorio ? ' *' : ''}',
            validator: (value) =>
                _responsavelObrigatorio && (value?.trim().isEmpty ?? true)
                ? 'Campo obrigatório para menores de 18 anos'
                : null,
          ),
          _buildCampoTexto(
            controller: telefoneResponsavelController,
            label:
                'Telefone do responsável${_responsavelObrigatorio ? ' *' : ''}',
            mask: telefoneMask,
            keyboardType: TextInputType.phone,
            validator: (value) =>
                _responsavelObrigatorio && (value?.isEmpty ?? true)
                ? 'Campo obrigatório para menores de 18 anos'
                : null,
          ),
        ]),
        _buildCampoTexto(
          controller: emailResponsavelController,
          label: 'E-mail do responsável',
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }

  bool get _responsavelObrigatorio =>
      dataNascimento != null && _calcularIdade(dataNascimento!) < 18;

  Widget _buildFieldRow(List<Widget> fields, {int columns = 2}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final actualColumns = columns == 3
            ? (availableWidth >= 760
                  ? 3
                  : availableWidth >= 520
                  ? 2
                  : 1)
            : (availableWidth >= 560 ? 2 : 1);
        const spacing = 16.0;
        final fieldWidth =
            (availableWidth - spacing * (actualColumns - 1)) / actualColumns;

        return Wrap(
          spacing: spacing,
          children: fields
              .map((field) => SizedBox(width: fieldWidth, child: field))
              .toList(),
        );
      },
    );
  }

  Widget _buildFormActions(bool isNarrow) {
    final backButton = _activeTab > 0
        ? OutlinedButton.icon(
            onPressed: _isSaving ? null : () => _changeTab(_activeTab - 1),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Voltar'),
          )
        : const SizedBox.shrink();
    final primaryButton = ElevatedButton.icon(
      onPressed: _isSaving
          ? null
          : _activeTab == _tabLabels.length - 1
          ? _salvar
          : _avancar,
      icon: _isSaving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(
              _activeTab == _tabLabels.length - 1
                  ? Icons.save_outlined
                  : Icons.arrow_forward,
              size: 18,
            ),
      label: Text(
        _isSaving
            ? 'Salvando...'
            : _activeTab == _tabLabels.length - 1
            ? 'Salvar cadastro'
            : 'Continuar',
      ),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: isNarrow ? 12 : 24,
          vertical: 14,
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 16 : 24,
        vertical: 16,
      ),
      child: Row(
        children: [
          TextButton(
            onPressed: _isSaving ? null : _cancelar,
            child: const Text('Cancelar'),
          ),
          if (_activeTab > 0) ...[const SizedBox(width: 8), backButton],
          const Spacer(),
          primaryButton,
        ],
      ),
    );
  }

  void _changeTab(int index) {
    setState(() => _activeTab = index);
  }

  void _avancar() {
    final isValid =
        _sectionFormKeys[_activeTab].currentState?.validate() ?? false;
    setState(() => _tabsWithErrors[_activeTab] = !isValid);
    if (isValid) {
      _changeTab(_activeTab + 1);
    } else {
      _focusFirstInvalidField(_activeTab);
    }
  }

  bool _validarTodasAsAbas() {
    var firstInvalidTab = -1;
    for (var index = 0; index < _sectionFormKeys.length; index++) {
      final isValid = _sectionFormKeys[index].currentState?.validate() ?? true;
      _tabsWithErrors[index] = !isValid;
      if (!isValid && firstInvalidTab == -1) firstInvalidTab = index;
    }

    if (firstInvalidTab == -1) return true;
    _changeTab(firstInvalidTab);
    _focusFirstInvalidField(firstInvalidTab);
    return false;
  }

  void _focusFirstInvalidField(int tabIndex) {
    final controllersByTab = [
      [nomeController, cpfController, dataNascimentoController],
      [telefoneController, emailController],
      [
        cepController,
        enderecoController,
        bairroController,
        cidadeController,
        estadoController,
      ],
      <TextEditingController>[],
      <TextEditingController>[],
      [nomeResponsavelController, telefoneResponsavelController],
    ];

    TextEditingController? firstInvalidController;
    for (final fieldController in controllersByTab[tabIndex]) {
      if (_fieldKeys[fieldController]?.currentState?.hasError ?? false) {
        firstInvalidController = fieldController;
        break;
      }
    }
    final fieldContext = firstInvalidController == null
        ? tabIndex == 3 && _nucleoFieldKey.currentState?.hasError == true
              ? _nucleoFieldKey.currentContext
              : null
        : _fieldKeys[firstInvalidController]?.currentContext;
    final focusNode = firstInvalidController == null
        ? tabIndex == 3
              ? _nucleoFocusNode
              : null
        : _fieldFocusNodes[firstInvalidController];

    if (fieldContext == null || focusNode == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        fieldContext,
        duration: const Duration(milliseconds: 180),
        alignment: 0.2,
      );
      FocusScope.of(context).requestFocus(focusNode);
    });
  }

  Future<void> _cancelar() async {
    if (_hasUnsavedChanges) {
      final shouldDiscard = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Descartar cadastro?'),
          content: const Text('As informações preenchidas serão perdidas.'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Continuar preenchendo'),
            ),
            FilledButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Descartar'),
            ),
          ],
        ),
      );
      if (shouldDiscard != true) return;
    }

    Get.back();
  }

  void _markChanged() {
    if (_hasUnsavedChanges || !mounted) return;
    setState(() => _hasUnsavedChanges = true);
  }

  @override
  void dispose() {
    nomeController.dispose();
    cpfController.dispose();
    dataNascimentoController.dispose();
    telefoneController.dispose();
    emailController.dispose();
    enderecoController.dispose();
    bairroController.dispose();
    cidadeController.dispose();
    estadoController.dispose();
    cepController.dispose();
    apelido1Controller.dispose();
    apelido2Controller.dispose();
    nomeResponsavelController.dispose();
    telefoneResponsavelController.dispose();
    emailResponsavelController.dispose();
    dataBatismoController.dispose();
    mediumCelebranteBatismoController.dispose();
    guiaCelebranteBatismoController.dispose();
    padrinhoBatismoController.dispose();
    madrinhaBatismoController.dispose();
    for (final focusNode in _fieldFocusNodes.values) {
      focusNode.dispose();
    }
    _nucleoFocusNode.dispose();
    super.dispose();
  }

  Widget _buildCampoData({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(label),
          const SizedBox(height: 6),
          TextFormField(
            key: _fieldKeys.putIfAbsent(
              controller,
              GlobalKey<FormFieldState>.new,
            ),
            focusNode: _fieldFocusNodes.putIfAbsent(controller, FocusNode.new),
            controller: controller,
            readOnly: true,
            onTap: onTap,
            validator: validator,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampoTexto({
    required TextEditingController controller,
    required String label,
    String? hintText,
    IconData? icon,
    MaskTextInputFormatter? mask,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(label),
          const SizedBox(height: 6),
          TextFormField(
            key: _fieldKeys.putIfAbsent(
              controller,
              GlobalKey<FormFieldState>.new,
            ),
            focusNode: _fieldFocusNodes.putIfAbsent(controller, FocusNode.new),
            controller: controller,
            inputFormatters: mask != null ? [mask] : null,
            keyboardType: keyboardType,
            validator: validator,
            maxLength: maxLength,
            onChanged: (_) => _markChanged(),
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: icon == null ? null : Icon(icon),
              counterText: '',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String label,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
    GlobalKey<FormFieldState>? formFieldKey,
    FocusNode? focusNode,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(label),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            key: formFieldKey,
            focusNode: focusNode,
            initialValue: value,
            isExpanded: true,
            decoration: const InputDecoration(hintText: 'Selecione'),
            items: items
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (selectedValue) {
              onChanged(selectedValue);
              _markChanged();
            },
            validator: validator,
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF1F2937),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  int _calcularIdade(DateTime dataNasc) {
    final hoje = DateTime.now();
    var idade = hoje.year - dataNasc.year;
    if (hoje.month < dataNasc.month ||
        (hoje.month == dataNasc.month && hoje.day < dataNasc.day)) {
      idade--;
    }
    return idade;
  }

  Future<void> _salvar() async {
    if (_isSaving) return;
    if (!_validarTodasAsAbas()) {
      Get.snackbar(
        'Atenção',
        'Revise os campos obrigatórios destacados.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD97706),
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final cpfLimpo = cpfController.text.replaceAll(RegExp(r'[^\d]'), '');
      if (await controller.cpfJaExiste(cpfLimpo)) {
        Get.snackbar(
          'Erro',
          'CPF já cadastrado no sistema',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFDC2626),
          colorText: Colors.white,
        );
        return;
      }

      final nomesSimilares = controller.buscarNomesSimilares(
        nomeController.text,
      );
      if (nomesSimilares.isNotEmpty) {
        final confirmar = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('Nome similar encontrado'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Já existe(m) cadastro(s) com nome similar:'),
                const SizedBox(height: 8),
                ...nomesSimilares.map((usuario) => Text('• ${usuario.nome}')),
                const SizedBox(height: 16),
                const Text('Deseja continuar mesmo assim?'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                child: const Text('Continuar'),
              ),
            ],
          ),
        );

        if (confirmar != true) return;
      }

      final usuario = Usuario(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nome: nomeController.text.trim(),
        cpf: cpfLimpo,
        dataNascimento: dataNascimento!,
        telefoneCelular: telefoneController.text.replaceAll(
          RegExp(r'[^0-9]'),
          '',
        ),
        email: emailController.text.trim(),
        endereco: enderecoController.text.trim(),
        bairro: bairroController.text.trim(),
        cidade: cidadeController.text.trim(),
        estado: estadoController.text.trim(),
        cep: cepController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        nucleoPertence: nucleoSelecionado ?? '',
        dataBatismo: dataBatismo,
        mediumCelebranteBatismo:
            mediumCelebranteBatismoController.text.isNotEmpty
            ? mediumCelebranteBatismoController.text.trim()
            : null,
        guiaCelebranteBatismo: guiaCelebranteBatismoController.text.isNotEmpty
            ? guiaCelebranteBatismoController.text.trim()
            : null,
        padrinhoBatismo: padrinhoBatismoController.text.isNotEmpty
            ? padrinhoBatismoController.text.trim()
            : null,
        madrinhaBatismo: madrinhaBatismoController.text.isNotEmpty
            ? madrinhaBatismoController.text.trim()
            : null,
        apelido1: apelido1Controller.text.isNotEmpty
            ? apelido1Controller.text.trim()
            : null,
        apelido2: apelido2Controller.text.isNotEmpty
            ? apelido2Controller.text.trim()
            : null,
        estadoCivil: estadoCivilSelecionado,
        sexo: sexoSelecionado,
        tipoSanguineo: tipoSanguineoSelecionado,
        nomeResponsavel: nomeResponsavelController.text.isNotEmpty
            ? nomeResponsavelController.text.trim()
            : null,
        telefoneResponsavel: telefoneResponsavelController.text.isNotEmpty
            ? telefoneResponsavelController.text.replaceAll(
                RegExp(r'[^0-9]'),
                '',
              )
            : null,
        emailResponsavel: emailResponsavelController.text.isNotEmpty
            ? emailResponsavelController.text.trim()
            : null,
      );

      final sucesso = await controller.cadastrar(usuario);
      if (!sucesso) {
        final message = controller.errorMessage.value;
        if (message.isNotEmpty) {
          Get.snackbar(
            'Erro ao salvar',
            message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFDC2626),
            colorText: Colors.white,
          );
        }
        return;
      }

      _limparFormulario();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _limparFormulario() {
    for (final formKey in _sectionFormKeys) {
      formKey.currentState?.reset();
    }
    for (final fieldController in [
      nomeController,
      cpfController,
      dataNascimentoController,
      telefoneController,
      emailController,
      enderecoController,
      bairroController,
      cidadeController,
      estadoController,
      cepController,
      apelido1Controller,
      apelido2Controller,
      nomeResponsavelController,
      telefoneResponsavelController,
      emailResponsavelController,
      dataBatismoController,
      mediumCelebranteBatismoController,
      guiaCelebranteBatismoController,
      padrinhoBatismoController,
      madrinhaBatismoController,
    ]) {
      fieldController.clear();
    }

    setState(() {
      nucleoSelecionado = null;
      estadoCivilSelecionado = null;
      sexoSelecionado = null;
      tipoSanguineoSelecionado = null;
      dataNascimento = null;
      dataBatismo = null;
      _activeTab = 0;
      _tabsWithErrors.fillRange(0, _tabsWithErrors.length, false);
      _hasUnsavedChanges = false;
    });
  }

  Future<void> _selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (data == null) return;
    setState(() {
      dataNascimento = data;
      dataNascimentoController.text =
          '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
      _hasUnsavedChanges = true;
    });
  }

  Future<void> _selecionarDataBatismo() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataBatismo ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (data == null) return;
    setState(() {
      dataBatismo = data;
      dataBatismoController.text =
          '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
      _hasUnsavedChanges = true;
    });
  }
}
