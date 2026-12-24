import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../membros/domain/entities/membro.dart';
import '../../../notificacoes_push/data/notificacoes_push_supabase.dart';
import '../../domain/entities/escala.dart';
import '../../domain/services/escala_gerador.dart';
import '../widgets/escala_page_scope.dart';

class HistoricoEscalasPage extends StatefulWidget {
  const HistoricoEscalasPage({super.key});

  @override
  State<HistoricoEscalasPage> createState() => _HistoricoEscalasPageState();
}

class _HistoricoEscalasPageState extends State<HistoricoEscalasPage> {
  late final _service = EscalaPageScope.criarService();
  late final NotificacoesPushSupabase _notificacoes = di
      .sl<NotificacoesPushSupabase>();
  late Future<List<Escala>> _escalas;
  final Set<String> _acoesEmAndamento = {};

  @override
  void initState() {
    super.initState();
    _escalas = _service.listar();
  }

  @override
  Widget build(BuildContext context) => EscalaPageScope(
    breadcrumb: 'Escalas > Histórico',
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Histórico de escalas',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Atualizar',
                  onPressed: _atualizar,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Escala>>(
              future: _escalas,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _mensagem(
                    'Não foi possível carregar as escalas: ${snapshot.error}',
                    erro: true,
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.isEmpty) {
                  return _mensagem(
                    'Ainda não há escalas. Use “Configurar e gerar escala” '
                    'para informar um evento manualmente.',
                  );
                }

                return Column(
                  children: snapshot.data!.map(_cartaoEscala).toList(),
                );
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget _cartaoEscala(Escala escala) {
    final id = escala.id!;
    final emAndamento = _acoesEmAndamento.contains(id);
    final designacoesPorGrupo = <String, List<EscalaDesignacao>>{};
    for (final designacao in escala.designacoes) {
      designacoesPorGrupo
          .putIfAbsent(designacao.grupo, () => [])
          .add(designacao);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ExpansionTile(
        leading: Icon(
          escala.tipo == TipoEscala.festa
              ? Icons.celebration_outlined
              : Icons.volunteer_activism_outlined,
        ),
        title: Text(escala.titulo),
        subtitle: Text(
          '${escala.tipo.rotulo} • ${DateFormat('dd/MM/yyyy').format(escala.data)}'
          ' • ${escala.horario}'
          '${escala.nucleo == null ? '' : ' • ${escala.nucleo}'}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final grupo in designacoesPorGrupo.entries) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(
                  grupo.key,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            for (final designacao in grupo.value)
              ListTile(
                dense: true,
                leading: const Icon(Icons.person_outline),
                title: Text(designacao.membroNome),
                subtitle: Text(
                  '${designacao.perfil} • ${designacao.horario}'
                  '${designacao.tarefaComBebida ? ' • tarefa com bebida' : ''}',
                ),
                trailing: Text(designacao.numeroCadastro),
              ),
          ],
          if (escala.designacoes.isEmpty)
            const ListTile(title: Text('A escala não possui designações.')),
          if (escala.notificacaoEnviadaEm != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Notificação enviada em '
                '${DateFormat('dd/MM/yyyy HH:mm').format(escala.notificacaoEnviadaEm!.toLocal())}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: emAndamento ? null : () => _editar(escala),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar escala'),
              ),
              FilledButton.icon(
                onPressed: emAndamento
                    ? null
                    : () => _enviarNotificacao(escala),
                icon: emAndamento
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.notifications_active_outlined),
                label: const Text('Enviar escala por notificação'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editar(Escala escala) async {
    try {
      final dados = await Future.wait([
        _service.carregarMembros(),
        _service.listar(),
      ]);
      final membros = dados[0] as List<Membro>;
      final historico = (dados[1] as List<Escala>)
          .where((item) => item.id != escala.id)
          .toList();
      if (!mounted) return;
      final atualizada = await showDialog<Escala>(
        context: context,
        builder: (_) => _EditarEscalaDialog(
          escala: escala,
          membros: membros,
          historico: historico,
        ),
      );
      if (atualizada == null) return;

      setState(() => _acoesEmAndamento.add(escala.id!));
      await _service.atualizar(atualizada);
      if (!mounted) return;
      _mostrarMensagem('Escala atualizada.');
      _atualizar();
    } catch (error) {
      if (mounted) _mostrarMensagem('Não foi possível editar a escala: $error');
    } finally {
      if (mounted) setState(() => _acoesEmAndamento.remove(escala.id));
    }
  }

  Future<void> _enviarNotificacao(Escala escala) async {
    final id = escala.id!;
    setState(() => _acoesEmAndamento.add(id));
    try {
      final data = DateFormat('dd/MM/yyyy').format(escala.data);
      final linhas = escala.designacoes
          .map(
            (designacao) =>
                '${designacao.grupo} (${designacao.horario}): '
                '${designacao.membroNome}',
          )
          .join('\n');
      final corpo =
          'Escala de ${escala.titulo} - $data, ${escala.horario}.\n$linhas';
      final mensagem = corpo.length > 500
          ? '${corpo.substring(0, 497)}...'
          : corpo;

      final resultado = await _notificacoes.enviar(
        title: 'Escala: ${escala.titulo}',
        body: mensagem,
        category: escala.tipo == TipoEscala.festa ? 'festa' : 'geral',
        targetType: 'all',
        route: '/home',
      );

      try {
        await _service.atualizar(
          escala.copyWith(notificacaoEnviadaEm: DateTime.now()),
        );
      } catch (error) {
        if (mounted) {
          _mostrarMensagem(
            'Push enviado (${resultado.sentCount} dispositivos), mas não foi '
            'possível registrar o envio no histórico: $error',
          );
        }
        return;
      }

      if (!mounted) return;
      _mostrarMensagem(
        'Notificação enviada para ${resultado.sentCount} de '
        '${resultado.totalTargets} dispositivos. Falhas: ${resultado.failedCount}.',
      );
      _atualizar();
    } catch (error) {
      if (mounted) {
        _mostrarMensagem('Falha ao enviar a escala por notificação: $error');
      }
    } finally {
      if (mounted) setState(() => _acoesEmAndamento.remove(id));
    }
  }

  void _atualizar() {
    setState(() => _escalas = _service.listar());
  }

  Widget _mensagem(String texto, {bool erro = false}) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Text(texto, style: TextStyle(color: erro ? Colors.red : null)),
    ),
  );

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }
}

class _EditarEscalaDialog extends StatefulWidget {
  const _EditarEscalaDialog({
    required this.escala,
    required this.membros,
    required this.historico,
  });

  final Escala escala;
  final List<Membro> membros;
  final List<Escala> historico;

  @override
  State<_EditarEscalaDialog> createState() => _EditarEscalaDialogState();
}

class _EditarEscalaDialogState extends State<_EditarEscalaDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.escala.titulo);
  late final _horario = TextEditingController(text: widget.escala.horario);
  late DateTime _data = widget.escala.data;
  late final List<EscalaDesignacao> _designacoes = List.of(
    widget.escala.designacoes,
  );
  late final List<TextEditingController> _horarios = _designacoes
      .map((item) => TextEditingController(text: item.horario))
      .toList();

  @override
  void dispose() {
    _titulo.dispose();
    _horario.dispose();
    for (final horario in _horarios) {
      horario.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Editar escala'),
    content: SizedBox(
      width: 720,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titulo,
                decoration: const InputDecoration(labelText: 'Evento'),
                validator: _obrigatorio,
              ),
              TextFormField(
                controller: _horario,
                decoration: const InputDecoration(labelText: 'Horário'),
                validator: _obrigatorio,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Data'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(_data)),
                trailing: IconButton(
                  tooltip: 'Alterar data',
                  onPressed: _selecionarData,
                  icon: const Icon(Icons.calendar_month),
                ),
              ),
              const Divider(),
              for (var index = 0; index < _designacoes.length; index++)
                _editarDesignacao(index),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _salvar, child: const Text('Salvar alterações')),
    ],
  );

  Widget _editarDesignacao(int index) {
    final designacao = _designacoes[index];
    final candidatos = EscalaGerador.candidatos(
      membros: widget.membros,
      perfil: designacao.perfil,
      tarefaComBebida: designacao.tarefaComBebida,
      nucleo: widget.escala.nucleo,
      data: _data,
      historico: widget.historico,
    );
    final idsEmOutrasVagas = _designacoes
        .where((item) => item.chave != designacao.chave)
        .map((item) => item.membroId)
        .toSet();
    final opcoes = candidatos
        .where(
          (membro) =>
              !idsEmOutrasVagas.contains(membro.id) ||
              membro.id == designacao.membroId,
        )
        .toList();
    final membroAtualExiste = opcoes.any(
      (membro) => membro.id == designacao.membroId,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${designacao.grupo} • ${designacao.horario}'),
          TextFormField(
            controller: _horarios[index],
            decoration: const InputDecoration(labelText: 'Horário da vaga'),
            validator: _obrigatorio,
            onChanged: (value) => setState(() {
              _designacoes[index] = designacao.copyWith(horario: value.trim());
            }),
          ),
          DropdownButtonFormField<String>(
            key: ValueKey('${designacao.chave}:${designacao.membroId}'),
            initialValue: membroAtualExiste ? designacao.membroId : null,
            decoration: InputDecoration(
              labelText: 'Responsável (${designacao.perfil})',
              helperText: designacao.tarefaComBebida
                  ? 'Oju não pode ser selecionado nesta tarefa.'
                  : null,
            ),
            items: opcoes
                .map(
                  (membro) => DropdownMenuItem(
                    value: membro.id,
                    child: Text('${membro.nome} (${membro.numeroCadastro})'),
                  ),
                )
                .toList(),
            validator: (value) => value == null ? 'Selecione um membro' : null,
            onChanged: (id) {
              if (id == null) return;
              final membro = opcoes.firstWhere((item) => item.id == id);
              setState(() {
                _designacoes[index] = designacao.copyWith(
                  membroId: id,
                  membroNome: membro.nome,
                  numeroCadastro: membro.numeroCadastro,
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Future<void> _selecionarData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(_data.year - 1),
      lastDate: DateTime(_data.year + 5),
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      widget.escala.copyWith(
        titulo: _titulo.text.trim(),
        horario: _horario.text.trim(),
        data: _data,
        designacoes: _designacoes,
        limparNotificacaoEnviadaEm: true,
      ),
    );
  }

  String? _obrigatorio(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatório' : null;
}
