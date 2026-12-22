import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/membro_constants.dart';
import '../../../grupos/data/datasources/gestao_grupo_datasource.dart';
import '../../../grupos/domain/tipo_grupo.dart';
import '../../../grupos/presentation/controllers/gestao_grupo_controller.dart';
import '../../../organizacao/domain/entities/grupo.dart';
import '../../../organizacao/presentation/controllers/nucleo_controller.dart';
import '../../domain/entities/membro.dart';
import '../controllers/membro_controller.dart';

/// Página para editar dados de membro da CLAUDIA
/// Disponível para níveis 2 e 4
class EditarMembroPage extends StatefulWidget {
  const EditarMembroPage({super.key});

  @override
  State<EditarMembroPage> createState() => _EditarMembroPageState();
}

class _EditarMembroPageState extends State<EditarMembroPage> {
  final membroController = Get.find<MembroController>();
  final numeroController = TextEditingController();

  Membro? membroSelecionado;
  bool buscaRealizada = false;

  @override
  void initState() {
    super.initState();

    // Verifica se foi passado um número de cadastro via navegação
    final numeroCadastro = Get.arguments as String?;
    if (numeroCadastro != null && numeroCadastro.isNotEmpty) {
      // Agenda a busca e navegação após o build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        numeroController.text = numeroCadastro;
        _buscarEAbrirFormulario();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Dados de Membro',style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Buscar Membro para Editar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: numeroController,
                            decoration: const InputDecoration(
                              labelText: 'Número de Cadastro',
                              prefixIcon: Icon(Icons.numbers),
                              border: OutlineInputBorder(),
                            ),
                            onFieldSubmitted: (_) => _buscar(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _buscar,
                          icon: const Icon(Icons.search),
                          label: const Text('Buscar'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: _limpar,
                          icon: const Icon(Icons.clear),
                          label: const Text('Limpar'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Resultado da busca
            if (buscaRealizada && membroSelecionado != null) ...[
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text(
                            'Membro Encontrado',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      _buildInfoRow(
                        'Número',
                        membroSelecionado!.numeroCadastro,
                      ),
                      _buildInfoRow('Nome', membroSelecionado!.nome),
                      _buildInfoRow('Núcleo', membroSelecionado!.nucleo),
                      _buildInfoRow('Status', membroSelecionado!.status),
                      _buildInfoRow('Função', membroSelecionado!.funcao),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _editarMembro,
                            icon: const Icon(Icons.edit),
                            label: const Text('Editar Dados'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (buscaRealizada && membroSelecionado == null) ...[
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhum membro encontrado',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    numeroController.dispose();
    super.dispose();
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _buscar() {
    final membro = membroController.buscarPorNumero(numeroController.text);

    setState(() {
      buscaRealizada = true;
      membroSelecionado = membro;
    });

    if (membro == null) {
      Get.snackbar(
        'Não encontrado',
        'Nenhum membro com este número de cadastro',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  void _buscarEAbrirFormulario() {
    final membro = membroController.buscarPorNumero(numeroController.text);

    if (membro == null) {
      Get.snackbar(
        'Não encontrado',
        'Nenhum membro com este número de cadastro',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      buscaRealizada = true;
      membroSelecionado = membro;
    });

    // Abre o formulário automaticamente
    _editarMembro();
  }

  void _editarMembro() {
    if (membroSelecionado == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FormularioEdicaoPage(membro: membroSelecionado!),
      ),
    ).then((_) {
      // Recarrega após editar
      _limpar();
    });
  }

  void _limpar() {
    setState(() {
      numeroController.clear();
      membroSelecionado = null;
      buscaRealizada = false;
    });
  }
}

class _FormularioEdicaoPage extends StatefulWidget {
  final Membro membro;

  const _FormularioEdicaoPage({required this.membro});

  @override
  State<_FormularioEdicaoPage> createState() => _FormularioEdicaoPageState();
}

class _FormularioEdicaoPageState extends State<_FormularioEdicaoPage> {
  static const _tiposGrupo = [
    TipoGrupo.tarefa,
    TipoGrupo.social,
    TipoGrupo.espiritual,
  ];

  final _formKey = GlobalKey<FormState>();
  final membroController = Get.find<MembroController>();
  final nucleoController = Get.find<NucleoController>();

  late final TextEditingController contato1Controller;
  late final TextEditingController contato2Controller;
  late final TextEditingController observacoesOrixaController;
  late final TextEditingController padrinhoBatismoController;
  late final TextEditingController madrinhaBatismoController;
  late final TextEditingController primeiraCamController;
  late final TextEditingController segundaCamController;
  late final TextEditingController terceiraCamController;
  late final TextEditingController coroacaoController;

  late final TextEditingController nomePrController;
  late final TextEditingController nomeBaiController;
  late final TextEditingController nomeCabController;
  late final TextEditingController nomeMarController;
  late final TextEditingController nomeMalController;
  late final TextEditingController nomeCigController;
  late final TextEditingController nomePvController;

  late String nucleoSelecionado;
  late String statusSelecionado;
  late String funcaoSelecionada;
  late String classificacaoSelecionada;
  late String diaSessaoSelecionado;

  final Map<TipoGrupo, List<Grupo>> _gruposPorTipo = {
    for (final tipo in _tiposGrupo) tipo: <Grupo>[],
  };
  final Map<TipoGrupo, Set<String>> _gruposSelecionados = {
    for (final tipo in _tiposGrupo) tipo: <String>{},
  };
  bool _carregandoGrupos = true;
  bool _salvando = false;
  String? _erroCarregandoGrupos;

  // Datas (apenas exemplo, adicionar todas conforme necessário)
  DateTime? primeiraCamarinha;
  DateTime? segundaCamarinha;
  DateTime? terceiraCamarinha;
  DateTime? dataCoroacaoSacerdote;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Editando: ${widget.membro.nome}'),
        backgroundColor: Colors.orange,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSecaoTitulo('INFORMAÇÕES ORGANIZACIONAIS'),
            Obx(() {
              final nucleos = nucleoController.nucleos
                  .where((nucleo) => nucleo.ativo)
                  .map((nucleo) => '${nucleo.cod} - ${nucleo.nome}')
                  .toList();
              final codigoAtual = nucleoSelecionado.split(' - ').first;
              final nucleoAtual = nucleos.firstWhere(
                (nucleo) => nucleo.split(' - ').first == codigoAtual,
                orElse: () => '',
              );
              if (nucleoAtual.isEmpty && nucleoSelecionado.isNotEmpty) {
                nucleos.add(nucleoSelecionado);
              }

              return KeyedSubtree(
                key: ValueKey(nucleos.join('|')),
                child: _buildDropdown(
                  value: nucleoAtual.isEmpty ? nucleoSelecionado : nucleoAtual,
                  label: 'Núcleo *',
                  items: nucleos,
                  onChanged: (v) => setState(() => nucleoSelecionado = v!),
                ),
              );
            }),
            _buildDropdown(
              value: statusSelecionado,
              label: 'Status *',
              items: MembroConstants.statusOpcoes,
              onChanged: (v) => setState(() => statusSelecionado = v!),
            ),
            _buildDropdown(
              value: funcaoSelecionada,
              label: 'Função *',
              items: MembroConstants.funcaoOpcoes,
              onChanged: (v) => setState(() => funcaoSelecionada = v!),
            ),
            _buildDropdown(
              value: classificacaoSelecionada,
              label: 'Última Classificação *',
              items: MembroConstants.classificacaoOpcoes,
              onChanged: (v) => setState(() => classificacaoSelecionada = v!),
            ),
            _buildDropdown(
              value: diaSessaoSelecionado,
              label: 'Dia de Sessão *',
              items: MembroConstants.diaSessaoOpcoes,
              onChanged: (v) => setState(() => diaSessaoSelecionado = v!),
            ),
            _buildCampoTexto(
              controller: contato1Controller,
              label: '1º Contato para Emergência',
              icon: Icons.phone,
            ),
            _buildCampoTexto(
              controller: contato2Controller,
              label: '2º Contato para Emergência',
              icon: Icons.phone,
            ),

            const SizedBox(height: 24),
            _buildSecaoTitulo('GRUPOS E ATIVIDADES'),
            if (_carregandoGrupos)
              const LinearProgressIndicator()
            else if (_erroCarregandoGrupos != null)
              TextButton.icon(
                onPressed: _carregarGrupos,
                icon: const Icon(Icons.refresh),
                label: const Text('Falha ao carregar grupos. Tentar novamente'),
              )
            else
              for (final tipo in _tiposGrupo) _buildSeletorGrupos(tipo),

            const SizedBox(height: 24),
            _buildSecaoTitulo('HISTÓRICO ESPIRITUAL'),
            _buildCampoTexto(
              controller: padrinhoBatismoController,
              label: 'Padrinho de batismo',
            ),
            _buildCampoTexto(
              controller: madrinhaBatismoController,
              label: 'Madrinha de batismo',
            ),
            _buildCampoData(
              '1ª camarinha',
              primeiraCamarinha,
              (d) {
                primeiraCamarinha = d;
                if (d != null) primeiraCamController.text = _formatarData(d);
                else primeiraCamController.clear();
              },
              primeiraCamController,
            ),
            _buildCampoData(
              '2ª camarinha',
              segundaCamarinha,
              (d) {
                segundaCamarinha = d;
                if (d != null) segundaCamController.text = _formatarData(d);
                else segundaCamController.clear();
              },
              segundaCamController,
            ),
            _buildCampoData(
              '3ª camarinha',
              terceiraCamarinha,
              (d) {
                terceiraCamarinha = d;
                if (d != null) terceiraCamController.text = _formatarData(d);
                else terceiraCamController.clear();
              },
              terceiraCamController,
            ),
            _buildCampoData(
              'Data da coroação de sacerdote',
              dataCoroacaoSacerdote,
              (d) {
                dataCoroacaoSacerdote = d;
                if (d != null) coroacaoController.text = _formatarData(d);
                else coroacaoController.clear();
              },
              coroacaoController,
            ),

            const SizedBox(height: 24),
            _buildSecaoTitulo('OBSERVAÇÕES'),
            TextFormField(
              controller: observacoesOrixaController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observações sobre Orixás',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),
            _buildSecaoTitulo('NOMES DOS GUIAS ESPIRITUAIS'),
            _buildCampoTexto(
              controller: nomePrController,
              label: 'Nome do Preto-Velho',
              icon: Icons.elderly,
            ),
            _buildCampoTexto(
              controller: nomeBaiController,
              label: 'Nome do Baiano',
              icon: Icons.person,
            ),
            _buildCampoTexto(
              controller: nomeCabController,
              label: 'Nome do Caboclo',
              icon: Icons.person,
            ),
            _buildCampoTexto(
              controller: nomeMarController,
              label: 'Nome do Marinheiro',
              icon: Icons.sailing,
            ),
            _buildCampoTexto(
              controller: nomeMalController,
              label: 'Nome do Malandro',
              icon: Icons.person,
            ),
            _buildCampoTexto(
              controller: nomeCigController,
              label: 'Nome do Cigano',
              icon: Icons.person,
            ),
            _buildCampoTexto(
              controller: nomePvController,
              label: 'Nome da Pomba-Gira',
              icon: Icons.person,
            ),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _salvando || _carregandoGrupos ? null : _salvar,
                  icon: _salvando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(_salvando ? 'Salvando...' : 'Salvar Alterações'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    contato1Controller.dispose();
    contato2Controller.dispose();
    observacoesOrixaController.dispose();
    padrinhoBatismoController.dispose();
    madrinhaBatismoController.dispose();
    primeiraCamController.dispose();
    segundaCamController.dispose();
    terceiraCamController.dispose();
    coroacaoController.dispose();
    nomePrController.dispose();
    nomeBaiController.dispose();
    nomeCabController.dispose();
    nomeMarController.dispose();
    nomeMalController.dispose();
    nomeCigController.dispose();
    nomePvController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final m = widget.membro;
    nucleoController.carregarNucleos(apenasAtivos: true);

    contato1Controller = TextEditingController(
      text: m.primeiroContatoEmergencia,
    );
    contato2Controller = TextEditingController(
      text: m.segundoContatoEmergencia,
    );
    observacoesOrixaController = TextEditingController(
      text: m.observacoesOrixa,
    );
    padrinhoBatismoController = TextEditingController(
      text: m.padrinhoBatismo,
    );
    madrinhaBatismoController = TextEditingController(
      text: m.madrinhaBatismo,
    );
    primeiraCamController = TextEditingController(text: _formatarData(m.primeiraCamarinha));
    segundaCamController = TextEditingController(text: _formatarData(m.segundaCamarinha));
    terceiraCamController = TextEditingController(text: _formatarData(m.terceiraCamarinha));
    coroacaoController = TextEditingController(text: _formatarData(m.dataCoroacaoSacerdote));
    nomePrController = TextEditingController(text: m.nomePr);
    nomeBaiController = TextEditingController(text: m.nomeBai);
    nomeCabController = TextEditingController(text: m.nomeCab);
    nomeMarController = TextEditingController(text: m.nomeMar);
    nomeMalController = TextEditingController(text: m.nomeMal);
    nomeCigController = TextEditingController(text: m.nomeCig);
    nomePvController = TextEditingController(text: m.nomePv);

    nucleoSelecionado = m.nucleo;
    statusSelecionado = m.status;
    funcaoSelecionada = m.funcao;
    classificacaoSelecionada = m.classificacao;
    diaSessaoSelecionado = m.diaSessao;

    primeiraCamarinha = m.primeiraCamarinha;
    segundaCamarinha = m.segundaCamarinha;
    terceiraCamarinha = m.terceiraCamarinha;
    dataCoroacaoSacerdote = m.dataCoroacaoSacerdote;
    _carregarGrupos();
  }

  GestaoGrupoDatasource _datasourceGrupo(TipoGrupo tipo) =>
      Get.find<GestaoGrupoController>(tag: tipo.codigo).repository.dados;

  String? _valorLegado(Membro membro, TipoGrupo tipo) {
    if (tipo == TipoGrupo.tarefa) return membro.grupoTarefa;
    if (tipo == TipoGrupo.social) return membro.acaoSocial;
    return membro.grupoTrabalhoEspiritual;
  }

  String? _valorGrupoParaCadastro(TipoGrupo tipo, Set<String> selecionados) {
    final gruposSelecionados =
        (_gruposPorTipo[tipo] ?? const <Grupo>[])
            .where(
              (grupo) => grupo.id != null && selecionados.contains(grupo.id),
            )
            .toList()
          ..sort((a, b) => a.nome.compareTo(b.nome));
    if (gruposSelecionados.isNotEmpty) return gruposSelecionados.first.nome;

    final valorLegado = _valorLegado(widget.membro, tipo)?.trim();
    if (valorLegado == null || valorLegado.isEmpty) return null;
    final aindaExiste = (_gruposPorTipo[tipo] ?? const <Grupo>[]).any(
      (grupo) => grupo.nome.trim().toLowerCase() == valorLegado.toLowerCase(),
    );
    return aindaExiste ? null : valorLegado;
  }

  Future<void> _carregarGrupos() async {
    setState(() {
      _carregandoGrupos = true;
      _erroCarregandoGrupos = null;
    });

    try {
      final membroId = widget.membro.id;
      if (membroId == null || membroId.isEmpty) {
        throw StateError('O cadastro do membro não possui um identificador.');
      }

      final resultados = await Future.wait(
        _tiposGrupo.map((tipo) async {
          final registros = await _datasourceGrupo(tipo).grupos();
          return MapEntry(
            tipo,
            registros
                .where((registro) => registro['tipo'] == tipo.codigo)
                .map(Grupo.fromJson)
                .toList(),
          );
        }),
      );
      final gruposPorTipo = Map<TipoGrupo, List<Grupo>>.fromEntries(resultados);
      final gruposSelecionados = {
        for (final tipo in _tiposGrupo) tipo: <String>{},
      };

      final vinculos = await _datasourceGrupo(
        TipoGrupo.tarefa,
      ).vinculosDoMembro(membroId);
      for (final vinculo in vinculos) {
        final registroGrupo = vinculo['grupos'];
        if (registroGrupo is! Map) continue;
        final grupo = Grupo.fromJson(Map<String, dynamic>.from(registroGrupo));
        for (final tipo in _tiposGrupo) {
          if (grupo.tipo != tipo.codigo || grupo.id == null) continue;
          if (!gruposPorTipo[tipo]!.any((item) => item.id == grupo.id)) {
            gruposPorTipo[tipo]!.add(grupo);
          }
          if (vinculo['ativo'] == true) {
            gruposSelecionados[tipo]!.add(grupo.id!);
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _gruposPorTipo
          ..clear()
          ..addAll(gruposPorTipo);
        _gruposSelecionados
          ..clear()
          ..addAll(gruposSelecionados);
      });
    } catch (error) {
      if (mounted) {
        setState(() => _erroCarregandoGrupos = error.toString());
      }
    } finally {
      if (mounted) setState(() => _carregandoGrupos = false);
    }
  }

  Widget _buildSeletorGrupos(TipoGrupo tipo) {
    final grupos = _gruposPorTipo[tipo] ?? const <Grupo>[];
    final selecionados = _gruposSelecionados[tipo] ?? const <String>{};
    final gruposSelecionados = grupos
        .where((grupo) => grupo.id != null && selecionados.contains(grupo.id))
        .toList();
    final valorLegado = _valorLegado(widget.membro, tipo)?.trim();
    final legadoSemGrupoCorrespondente =
        valorLegado != null &&
        valorLegado.isNotEmpty &&
        !grupos.any(
          (grupo) =>
              grupo.nome.trim().toLowerCase() == valorLegado.toLowerCase(),
        );
    final legadoSemVinculoAtivo =
        valorLegado != null &&
        valorLegado.isNotEmpty &&
        grupos.any(
          (grupo) =>
              grupo.nome.trim().toLowerCase() == valorLegado.toLowerCase(),
        ) &&
        gruposSelecionados.every(
          (grupo) =>
              grupo.nome.trim().toLowerCase() != valorLegado.toLowerCase(),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: tipo.titulo,
          helperText: 'Selecione os grupos cadastrados em Gerenciar Grupos.',
          border: const OutlineInputBorder(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (gruposSelecionados.isEmpty)
              const Text('Nenhum grupo selecionado')
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final grupo in gruposSelecionados)
                    Chip(
                      label: Text(grupo.nome),
                      onDeleted: () => setState(
                        () => _gruposSelecionados[tipo]!.remove(grupo.id),
                      ),
                    ),
                ],
              ),
            if (legadoSemGrupoCorrespondente)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'O grupo antigo "$valorLegado" não está no catálogo e será preservado.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (legadoSemVinculoAtivo)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'O cadastro antigo aponta para "$valorLegado", mas não há vínculo ativo. Selecione-o para vinculá-lo novamente.',
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _abrirSeletorGrupos(tipo),
                icon: const Icon(Icons.group_add_outlined),
                label: Text('Selecionar grupos (${gruposSelecionados.length})'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirSeletorGrupos(TipoGrupo tipo) async {
    final grupos = _gruposPorTipo[tipo] ?? const <Grupo>[];
    final selecionados = Set<String>.from(
      _gruposSelecionados[tipo] ?? const <String>{},
    );
    final resultado = await showDialog<Set<String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, atualizarDialogo) => AlertDialog(
          title: Text('Selecionar ${tipo.titulo.toLowerCase()}'),
          content: SizedBox(
            width: 420,
            height: 380,
            child: grupos.isEmpty
                ? const Center(child: Text('Nenhum grupo ativo cadastrado.'))
                : ListView(
                    children: [
                      for (final grupo in grupos)
                        CheckboxListTile(
                          value:
                              grupo.id != null &&
                              selecionados.contains(grupo.id),
                          title: Text(grupo.nome),
                          onChanged: grupo.id == null
                              ? null
                              : (marcado) => atualizarDialogo(() {
                                  if (marcado == true) {
                                    selecionados.add(grupo.id!);
                                  } else {
                                    selecionados.remove(grupo.id);
                                  }
                                }),
                        ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => atualizarDialogo(selecionados.clear),
              child: const Text('Limpar'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, Set<String>.from(selecionados)),
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (resultado != null && mounted) {
      setState(() => _gruposSelecionados[tipo] = resultado);
    }
  }

  Widget _buildCampoData(
    String label,
    DateTime? data,
    Function(DateTime?) onSelected,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        readOnly: true,
        controller: controller,
        onTap: () => _selecionarData(context, onSelected),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today),
          border: const OutlineInputBorder(),
          suffixIcon: data != null
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => onSelected(null)),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildCampoTexto({
    required TextEditingController controller,
    required String label,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required String label,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    // Normaliza o valor para garantir que existe na lista
    // Remove duplicatas e mantém apenas itens únicos
    final uniqueItems = items.toSet().toList();

    // Mapear valores legados para os novos
    String mapearValorLegado(String valor) {
      final mapeamento = {
        '(SEM CLASSIF.)': 'Sem classificação',
        'SEM CLASSIF.': 'Sem classificação',
        'SEM CLASSIFICACAO': 'Sem classificação',
        'DIRIGENTE': 'Dirigente',
        'MIRIM': 'Grau mirim',
      };
      return mapeamento[valor.toUpperCase()] ?? valor;
    }

    // Função para normalizar texto (remove acentos, pontuação, case-insensitive)
    String normalizar(String texto) {
      return texto
          .toLowerCase()
          .replaceAll(RegExp(r'[àáâãäå]'), 'a')
          .replaceAll(RegExp(r'[èéêë]'), 'e')
          .replaceAll(RegExp(r'[ìíîï]'), 'i')
          .replaceAll(RegExp(r'[òóôõö]'), 'o')
          .replaceAll(RegExp(r'[ùúûü]'), 'u')
          .replaceAll(RegExp(r'[ç]'), 'c')
          .replaceAll(RegExp(r'[–—-]'), '') // Remove travessões e hífens
          .replaceAll(RegExp(r'\s+'), ' ') // Normaliza espaços
          .trim();
    }

    // Verifica se o valor existe na lista (comparação normalizada)
    String validValue = mapearValorLegado(value);
    final valorNormalizado = normalizar(validValue);

    final itemEncontrado = uniqueItems.firstWhere(
      (item) => normalizar(item) == valorNormalizado,
      orElse: () => '',
    );

    if (itemEncontrado.isEmpty) {
      // Não encontrou correspondência exata, usar primeiro item
      validValue = uniqueItems.first;

      // Debug: mostra quando há inconsistência
      debugPrint('⚠️ Valor do dropdown não encontrado na lista.');
      debugPrint('   Campo: $label');
      debugPrint('   Valor original: "$value"');
      debugPrint('   Valor normalizado: "$valorNormalizado"');
      debugPrint('   Valor usado: "$validValue"');
      debugPrint('   Lista disponível: $uniqueItems');
    } else {
      validValue = itemEncontrado;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: validValue,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: uniqueItems.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? 'Campo obrigatório' : null,
      ),
    );
  }

  Widget _buildSecaoTitulo(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        titulo,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.purple,
        ),
      ),
    );
  }

  String _formatarData(DateTime? data) {
    if (data == null) return '';
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    if (!_formKey.currentState!.validate()) {
      Get.snackbar('Atenção', 'Preencha todos os campos obrigatórios');
      return;
    }

    if (_carregandoGrupos || _erroCarregandoGrupos != null) {
      Get.snackbar(
        'Grupos indisponíveis',
        'Carregue a lista de grupos antes de salvar.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final membroId = widget.membro.id;
    if (membroId == null || membroId.isEmpty) {
      Get.snackbar(
        'Erro',
        'Não foi possível identificar o membro para sincronizar os grupos.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final gruposParaSalvar = {
      for (final tipo in _tiposGrupo)
        tipo: Set<String>.from(_gruposSelecionados[tipo] ?? const <String>{}),
    };
    if (gruposParaSalvar.values.any((grupos) => grupos.isNotEmpty) &&
        statusSelecionado.trim().toUpperCase() != 'MEMBRO ATIVO') {
      Get.snackbar(
        'Atenção',
        'Somente membros ativos podem participar dos grupos.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final grupoTarefa = _valorGrupoParaCadastro(
      TipoGrupo.tarefa,
      gruposParaSalvar[TipoGrupo.tarefa]!,
    );
    final acaoSocial = _valorGrupoParaCadastro(
      TipoGrupo.social,
      gruposParaSalvar[TipoGrupo.social]!,
    );
    final grupoTrabalhoEspiritual = _valorGrupoParaCadastro(
      TipoGrupo.espiritual,
      gruposParaSalvar[TipoGrupo.espiritual]!,
    );

    final membroAtualizado = widget.membro.copyWith(
      nucleo: nucleoSelecionado,
      status: statusSelecionado,
      funcao: funcaoSelecionada,
      classificacao: classificacaoSelecionada,
      diaSessao: diaSessaoSelecionado,
      primeiroContatoEmergencia: contato1Controller.text.isNotEmpty
          ? contato1Controller.text
          : null,
      segundoContatoEmergencia: contato2Controller.text.isNotEmpty
          ? contato2Controller.text
          : null,
      primeiraCamarinha: primeiraCamarinha,
      segundaCamarinha: segundaCamarinha,
      terceiraCamarinha: terceiraCamarinha,
      dataCoroacaoSacerdote: dataCoroacaoSacerdote,
      observacoesOrixa: observacoesOrixaController.text.isNotEmpty
          ? observacoesOrixaController.text
          : null,
      padrinhoBatismo: padrinhoBatismoController.text.trim().isNotEmpty
          ? padrinhoBatismoController.text.trim()
          : null,
      clearPadrinhoBatismo: padrinhoBatismoController.text.trim().isEmpty,
      madrinhaBatismo: madrinhaBatismoController.text.trim().isNotEmpty
          ? madrinhaBatismoController.text.trim()
          : null,
      clearMadrinhaBatismo: madrinhaBatismoController.text.trim().isEmpty,
      grupoTarefa: grupoTarefa,
      clearGrupoTarefa: grupoTarefa == null,
      acaoSocial: acaoSocial,
      clearAcaoSocial: acaoSocial == null,
      grupoTrabalhoEspiritual: grupoTrabalhoEspiritual,
      clearGrupoTrabalhoEspiritual: grupoTrabalhoEspiritual == null,
      nomePr: nomePrController.text.isNotEmpty ? nomePrController.text : null,
      nomeBai: nomeBaiController.text.isNotEmpty
          ? nomeBaiController.text
          : null,
      nomeCab: nomeCabController.text.isNotEmpty
          ? nomeCabController.text
          : null,
      nomeMar: nomeMarController.text.isNotEmpty
          ? nomeMarController.text
          : null,
      nomeMal: nomeMalController.text.isNotEmpty
          ? nomeMalController.text
          : null,
      nomeCig: nomeCigController.text.isNotEmpty
          ? nomeCigController.text
          : null,
      nomePv: nomePvController.text.isNotEmpty ? nomePvController.text : null,
    );

    setState(() => _salvando = true);
    try {
      try {
        await membroController.atualizarMembro(membroAtualizado);
      } catch (_) {
        return;
      }

      try {
        await _datasourceGrupo(TipoGrupo.tarefa).sincronizarVinculosDoMembro(
          membroId: membroId,
          membroNome: membroAtualizado.nome,
          nucleo: membroAtualizado.nucleo,
          gruposSelecionados: gruposParaSalvar,
        );
        if (mounted) Get.back();
      } catch (error) {
        Get.snackbar(
          'Grupos não sincronizados',
          'O cadastro foi salvo, mas os vínculos dos grupos falharam: $error',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _selecionarData(
    BuildContext context,
    Function(DateTime?) onSelected,
  ) async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: const Locale('pt', 'BR'),
    );
    if (data != null) {
      setState(() => onSelected(data));
    }
  }
}
