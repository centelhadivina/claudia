import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../membros/domain/entities/membro.dart';
import '../../domain/entities/escala.dart';
import '../../domain/services/escala_gerador.dart';
import '../widgets/escala_page_scope.dart';

class ConfigurarEscalaPage extends StatefulWidget {
  const ConfigurarEscalaPage({super.key});

  @override
  State<ConfigurarEscalaPage> createState() => _ConfigurarEscalaPageState();
}

class _ConfigurarEscalaPageState extends State<ConfigurarEscalaPage> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _horario = TextEditingController(text: '19:00');
  final _vermelhos = TextEditingController(text: '1');
  final _ojus = TextEditingController(text: '0');
  final _laranjas = TextEditingController(text: '1');
  final _cambonos = TextEditingController(text: '1');
  final _horaVermelhos = TextEditingController(text: '19:00');
  final _horaOjus = TextEditingController(text: '19:00');
  final _horaLaranjas = TextEditingController(text: '19:00');
  final _horaCambonos = TextEditingController(text: '19:00');
  final _desarrumacaoQuantidade = TextEditingController(text: '1');
  final _desarrumacaoHorario = TextEditingController(text: '22:00');

  final _gruposArrumacao = <_GrupoArrumacao>[
    _GrupoArrumacao(
      nome: 'Arrumação - grupo 1',
      horario: '17:00',
      quantidade: '2',
    ),
  ];

  TipoEscala _tipo = TipoEscala.atendimento;
  DateTime? _data;
  bool _bebidaVermelhos = false;
  bool _bebidaLaranjas = false;
  bool _bebidaCambonos = false;
  bool _bebidaDesarrumacao = false;
  bool _gerando = false;
  String? _nucleo;
  late final _service = EscalaPageScope.criarService();
  late Future<List<Membro>> _membros;

  @override
  void initState() {
    super.initState();
    _membros = _service.carregarMembros();
  }

  @override
  void dispose() {
    _titulo.dispose();
    _horario.dispose();
    _vermelhos.dispose();
    _ojus.dispose();
    _laranjas.dispose();
    _cambonos.dispose();
    _horaVermelhos.dispose();
    _horaOjus.dispose();
    _horaLaranjas.dispose();
    _horaCambonos.dispose();
    _desarrumacaoQuantidade.dispose();
    _desarrumacaoHorario.dispose();
    for (final grupo in _gruposArrumacao) {
      grupo.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EscalaPageScope(
    breadcrumb: 'Escalas > Configurar e gerar',
    child: LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 720;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: ListView(
              padding: EdgeInsets.all(narrow ? 16 : 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Configurar e gerar escala',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Get.toNamed('/escalas/historico'),
                      icon: const Icon(Icons.history),
                      label: const Text('Histórico'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('Evento informado manualmente'),
                    subtitle: Text(
                      'O calendário de 2027 ainda não foi adicionado. '
                      'Informe a data e os dados do evento abaixo; a integração '
                      'com o arquivo do calendário poderá ser conectada depois.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildEventoForm(narrow),
                          const Divider(height: 32),
                          if (_tipo == TipoEscala.atendimento)
                            _buildAtendimentoForm(narrow)
                          else
                            _buildFestaForm(narrow),
                          const SizedBox(height: 24),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: _gerando ? null : _gerar,
                              icon: _gerando
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.auto_awesome),
                              label: Text(
                                _gerando ? 'Gerando...' : 'Gerar escala',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _buildEventoForm(bool narrow) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Evento', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      Wrap(
        spacing: 16,
        runSpacing: 12,
        children: [
          SizedBox(
            width: narrow ? double.infinity : 300,
            child: DropdownButtonFormField<TipoEscala>(
              initialValue: _tipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de escala',
                border: OutlineInputBorder(),
              ),
              items: TipoEscala.values
                  .map(
                    (tipo) =>
                        DropdownMenuItem(value: tipo, child: Text(tipo.rotulo)),
                  )
                  .toList(),
              onChanged: (tipo) {
                if (tipo != null) setState(() => _tipo = tipo);
              },
            ),
          ),
          SizedBox(
            width: narrow ? double.infinity : 300,
            child: TextFormField(
              controller: _titulo,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Nome do evento',
                border: OutlineInputBorder(),
              ),
              validator: _obrigatorio,
            ),
          ),
          SizedBox(
            width: narrow ? double.infinity : 190,
            child: TextFormField(
              controller: _horario,
              decoration: const InputDecoration(
                labelText: 'Horário principal',
                hintText: '19:00',
                border: OutlineInputBorder(),
              ),
              validator: _obrigatorio,
            ),
          ),
          SizedBox(
            width: narrow ? double.infinity : 220,
            child: OutlinedButton.icon(
              onPressed: _selecionarData,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                _data == null
                    ? 'Selecionar data'
                    : DateFormat('dd/MM/yyyy').format(_data!),
              ),
            ),
          ),
          _buildNucleoDropdown(narrow),
        ],
      ),
      if (_data == null)
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'A data do evento é obrigatória.',
            style: TextStyle(color: Colors.red),
          ),
        ),
    ],
  );

  Widget _buildNucleoDropdown(bool narrow) => FutureBuilder<List<Membro>>(
    future: _membros,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return SizedBox(
          width: narrow ? double.infinity : 300,
          child: Text(
            'Não foi possível carregar os núcleos: ${snapshot.error}',
            style: const TextStyle(color: Colors.red),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const SizedBox(width: 220, child: LinearProgressIndicator());
      }

      final nucleos =
          snapshot.data!
              .map((membro) => membro.nucleo.trim())
              .where((nucleo) => nucleo.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
      return SizedBox(
        width: narrow ? double.infinity : 300,
        child: DropdownButtonFormField<String>(
          initialValue: _nucleo ?? '',
          decoration: const InputDecoration(
            labelText: 'Núcleo',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('Todos os núcleos')),
            ...nucleos.map(
              (nucleo) => DropdownMenuItem(value: nucleo, child: Text(nucleo)),
            ),
          ],
          onChanged: (value) => setState(
            () => _nucleo = value == null || value.isEmpty ? null : value,
          ),
        ),
      );
    },
  );

  Widget _buildAtendimentoForm(bool narrow) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Vagas para atendimento / consultas',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      const Text(
        'A quantidade de Oju pode ser de 0 a 3. A cambona indica quais '
        'grupos terão tarefas com bebida; Oju nunca será designado a essas vagas.',
      ),
      const SizedBox(height: 16),
      _buildVagaAtendimento(
        label: 'Grau vermelho',
        quantidade: _vermelhos,
        horario: _horaVermelhos,
        bebida: _bebidaVermelhos,
        onBebidaChanged: (value) =>
            setState(() => _bebidaVermelhos = value ?? false),
        narrow: narrow,
      ),
      _buildVagaAtendimento(
        label: 'Oju',
        perfil: 'Oju',
        quantidade: _ojus,
        horario: _horaOjus,
        bebida: false,
        habilitarBebida: false,
        narrow: narrow,
      ),
      _buildVagaAtendimento(
        label: 'Grau laranja',
        quantidade: _laranjas,
        horario: _horaLaranjas,
        bebida: _bebidaLaranjas,
        onBebidaChanged: (value) =>
            setState(() => _bebidaLaranjas = value ?? false),
        narrow: narrow,
      ),
      _buildVagaAtendimento(
        label: 'Cambonos',
        perfil: 'Cambono',
        quantidade: _cambonos,
        horario: _horaCambonos,
        bebida: _bebidaCambonos,
        onBebidaChanged: (value) =>
            setState(() => _bebidaCambonos = value ?? false),
        narrow: narrow,
      ),
    ],
  );

  Widget _buildVagaAtendimento({
    required String label,
    String? perfil,
    required TextEditingController quantidade,
    required TextEditingController horario,
    required bool bebida,
    ValueChanged<bool?>? onBebidaChanged,
    bool habilitarBebida = true,
    required bool narrow,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: narrow ? 150 : 190,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          width: 110,
          child: TextFormField(
            controller: quantidade,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantidade',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final parsed = int.tryParse(value ?? '');
              if (parsed == null || parsed < 0) return 'Inválida';
              if (perfil == 'Oju' && parsed > 3) return 'Máximo 3';
              return null;
            },
          ),
        ),
        SizedBox(
          width: 140,
          child: TextFormField(
            controller: horario,
            decoration: const InputDecoration(
              labelText: 'Horário',
              border: OutlineInputBorder(),
            ),
            validator: _obrigatorio,
          ),
        ),
        if (habilitarBebida)
          SizedBox(
            width: 230,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tarefas com bebida'),
              value: bebida,
              onChanged: onBebidaChanged,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          )
        else
          const Chip(label: Text('Não manipula bebida')),
      ],
    ),
  );

  Widget _buildFestaForm(bool narrow) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Arrumação',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          OutlinedButton.icon(
            onPressed: _adicionarGrupoArrumacao,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar grupo'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      const Text(
        'Cada grupo pode ter seu horário e quantidade. O sistema escala '
        'médiuns ativos, exceto dirigentes e flutuantes.',
      ),
      const SizedBox(height: 12),
      for (var index = 0; index < _gruposArrumacao.length; index++)
        _buildGrupoArrumacao(index, narrow),
      const Divider(height: 32),
      Text('Desarrumação', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 16,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 150,
            child: TextFormField(
              controller: _desarrumacaoQuantidade,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantidade',
                border: OutlineInputBorder(),
              ),
              validator: _validarQuantidade,
            ),
          ),
          SizedBox(
            width: 180,
            child: TextFormField(
              controller: _desarrumacaoHorario,
              decoration: const InputDecoration(
                labelText: 'Horário',
                border: OutlineInputBorder(),
              ),
              validator: _obrigatorio,
            ),
          ),
          SizedBox(
            width: 230,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tarefas com bebida'),
              value: _bebidaDesarrumacao,
              onChanged: (value) =>
                  setState(() => _bebidaDesarrumacao = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildGrupoArrumacao(int index, bool narrow) {
    final grupo = _gruposArrumacao[index];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: narrow ? 180 : 240,
              child: TextFormField(
                controller: grupo.nome,
                decoration: const InputDecoration(
                  labelText: 'Nome do grupo',
                  border: OutlineInputBorder(),
                ),
                validator: _obrigatorio,
              ),
            ),
            SizedBox(
              width: 125,
              child: TextFormField(
                controller: grupo.quantidade,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  border: OutlineInputBorder(),
                ),
                validator: _validarQuantidade,
              ),
            ),
            SizedBox(
              width: 150,
              child: TextFormField(
                controller: grupo.horario,
                decoration: const InputDecoration(
                  labelText: 'Horário',
                  border: OutlineInputBorder(),
                ),
                validator: _obrigatorio,
              ),
            ),
            SizedBox(
              width: 225,
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tarefas com bebida'),
                value: grupo.tarefaComBebida,
                onChanged: (value) =>
                    setState(() => grupo.tarefaComBebida = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            if (_gruposArrumacao.length > 1)
              IconButton(
                tooltip: 'Remover grupo',
                onPressed: () => _removerGrupoArrumacao(index),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _selecionarData() async {
    final hoje = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data ?? hoje,
      firstDate: DateTime(hoje.year - 1),
      lastDate: DateTime(hoje.year + 5),
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  void _adicionarGrupoArrumacao() {
    setState(() {
      _gruposArrumacao.add(
        _GrupoArrumacao(
          nome: 'Arrumação - grupo ${_gruposArrumacao.length + 1}',
          horario: '17:00',
          quantidade: '2',
        ),
      );
    });
  }

  void _removerGrupoArrumacao(int index) {
    setState(() => _gruposArrumacao.removeAt(index).dispose());
  }

  Future<void> _gerar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_data == null) {
      _mostrarMensagem('Selecione a data do evento.');
      return;
    }

    final vagas = _tipo == TipoEscala.atendimento
        ? _vagasAtendimento()
        : _vagasFesta();

    setState(() => _gerando = true);
    try {
      final escala = await _service.gerar(
        EscalaGeracaoRequest(
          tipo: _tipo,
          titulo: _titulo.text.trim(),
          data: _data!,
          horario: _horario.text.trim(),
          nucleo: _nucleo,
          vagas: vagas,
        ),
      );
      if (!mounted) return;
      _mostrarMensagem(
        'Escala gerada com ${escala.designacoes.length} designações.',
      );
      await Get.toNamed('/escalas/historico');
    } catch (error) {
      if (mounted) _mostrarMensagem('Não foi possível gerar a escala: $error');
    } finally {
      if (mounted) setState(() => _gerando = false);
    }
  }

  List<EscalaVagaConfig> _vagasAtendimento() => [
    EscalaVagaConfig(
      grupo: 'Grau vermelho',
      perfil: 'Grau vermelho',
      horario: _horaVermelhos.text.trim(),
      quantidade: int.parse(_vermelhos.text),
      tarefaComBebida: _bebidaVermelhos,
    ),
    EscalaVagaConfig(
      grupo: 'Oju',
      perfil: 'Oju',
      horario: _horaOjus.text.trim(),
      quantidade: int.parse(_ojus.text),
    ),
    EscalaVagaConfig(
      grupo: 'Grau laranja',
      perfil: 'Grau laranja',
      horario: _horaLaranjas.text.trim(),
      quantidade: int.parse(_laranjas.text),
      tarefaComBebida: _bebidaLaranjas,
    ),
    EscalaVagaConfig(
      grupo: 'Cambonos',
      perfil: 'Cambono',
      horario: _horaCambonos.text.trim(),
      quantidade: int.parse(_cambonos.text),
      tarefaComBebida: _bebidaCambonos,
    ),
  ];

  List<EscalaVagaConfig> _vagasFesta() => [
    for (final grupo in _gruposArrumacao)
      EscalaVagaConfig(
        grupo: grupo.nome.text.trim(),
        perfil: 'Médium',
        horario: grupo.horario.text.trim(),
        quantidade: int.parse(grupo.quantidade.text),
        tarefaComBebida: grupo.tarefaComBebida,
      ),
    EscalaVagaConfig(
      grupo: 'Desarrumação',
      perfil: 'Médium',
      horario: _desarrumacaoHorario.text.trim(),
      quantidade: int.parse(_desarrumacaoQuantidade.text),
      tarefaComBebida: _bebidaDesarrumacao,
    ),
  ];

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  String? _obrigatorio(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatório' : null;

  String? _validarQuantidade(String? value) {
    final quantidade = int.tryParse(value ?? '');
    return quantidade == null || quantidade < 0
        ? 'Informe um inteiro >= 0'
        : null;
  }
}

class _GrupoArrumacao {
  _GrupoArrumacao({
    required String nome,
    required String horario,
    required String quantidade,
  }) : nome = TextEditingController(text: nome),
       horario = TextEditingController(text: horario),
       quantidade = TextEditingController(text: quantidade);

  final TextEditingController nome;
  final TextEditingController horario;
  final TextEditingController quantidade;
  bool tarefaComBebida = false;

  void dispose() {
    nome.dispose();
    horario.dispose();
    quantidade.dispose();
  }
}
