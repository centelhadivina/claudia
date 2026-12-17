import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../domain/advertencia.dart';

class OcorrenciaDialog extends StatefulWidget {
  const OcorrenciaDialog({
    super.key,
    required this.repo,
    required this.responsavel,
    this.atual,
  });
  final AdvertenciasRepository repo;
  final String responsavel;
  final Advertencia? atual;
  @override
  State<OcorrenciaDialog> createState() => _OcorrenciaDialogState();
}

class _OcorrenciaDialogState extends State<OcorrenciaDialog> {
  final form = GlobalKey<FormState>();
  final cadastro = TextEditingController();
  final motivo = TextEditingController();
  late final responsavel = TextEditingController(text: widget.responsavel);
  late final pontos = TextEditingController(
    text: widget.atual?.pontos.toString(),
  );
  late String status = widget.atual?.status ?? 'NOTIFICAR';
  TipoOcorrencia tipo = TipoOcorrencia.advertencia;
  Pessoa? pessoa;
  String? erro;
  bool ocupado = false;
  @override
  void dispose() {
    for (final c in [cadastro, motivo, responsavel, pontos]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> buscar() async {
    if (ocupado) return;
    final numero = cadastro.text.trim();
    if (numero.isEmpty) {
      setState(() => erro = 'Informe o cadastro.');
      return;
    }
    setState(() {
      ocupado = true;
      erro = null;
    });
    try {
      pessoa = await widget.repo.buscar(numero);
      if (pessoa == null) erro = 'Cadastro não encontrado.';
    } catch (_) {
      erro = 'Não foi possível consultar o cadastro.';
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> salvar() async {
    if (ocupado) return;
    final atual = widget.atual;
    if (atual == null && pessoa == null) {
      await buscar();
      return;
    }
    if (!form.currentState!.validate()) return;
    setState(() {
      ocupado = true;
      erro = null;
    });
    try {
      final valor = int.parse(pontos.text);
      if (atual == null) {
        await widget.repo.incluir(
          pessoa!,
          tipo,
          valor,
          motivo.text.trim(),
          responsavel.text.trim(),
          status,
        );
      } else if (!atual.podeEditar(DateTime.now()) ||
          !await widget.repo.editar(atual, valor, status)) {
        erro =
            'O prazo terminou ou o registro mudou. Feche e atualize a lista.';
        return;
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      erro = 'Não foi possível salvar. Confira os dados e tente novamente.';
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final atual = widget.atual;
    final novo = atual == null;
    return PopScope(
      canPop: !ocupado,
      child: AlertDialog(
        scrollable: true,
        title: Text(novo ? 'Nova ocorrência' : 'Editar pontos e status'),
        content: SizedBox(
          width: 480,
          child: AbsorbPointer(
            absorbing: ocupado,
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (novo) ...[
                    TextFormField(
                      controller: cadastro,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Cadastro',
                        suffixIcon: IconButton(
                          tooltip: 'Buscar cadastro',
                          onPressed: buscar,
                          icon: const Icon(Icons.search),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onFieldSubmitted: (_) => buscar(),
                      onChanged: (_) => setState(() {
                        pessoa = null;
                        erro = null;
                      }),
                    ),
                    if (pessoa != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          pessoa!.nome,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    DropdownButtonFormField<TipoOcorrencia>(
                      initialValue: tipo,
                      decoration: const InputDecoration(labelText: 'Tipo'),
                      items: [
                        for (final t in TipoOcorrencia.values)
                          DropdownMenuItem(value: t, child: Text(t.titulo)),
                      ],
                      onChanged: (v) => setState(() {
                        tipo = v!;
                        status = tipo == TipoOcorrencia.suspensao
                            ? 'SUSPENSO'
                            : 'NOTIFICAR';
                      }),
                    ),
                    TextFormField(
                      controller: motivo,
                      decoration: const InputDecoration(labelText: 'Motivo'),
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 2000,
                      validator: (v) =>
                          v!.trim().isEmpty ? 'Informe o motivo' : null,
                    ),
                    TextFormField(
                      controller: responsavel,
                      decoration: const InputDecoration(
                        labelText: 'Quem aplicou',
                      ),
                      maxLength: 150,
                      validator: (v) =>
                          v!.trim().isEmpty ? 'Informe quem aplicou' : null,
                    ),
                  ] else ...[
                    Text(
                      '${atual.cadastro} · ${atual.nome}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text('${atual.tipo.titulo} · ${atual.responsavel}'),
                    Text(atual.motivo),
                  ],
                  TextFormField(
                    controller: pontos,
                    decoration: const InputDecoration(labelText: 'Pontos'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) {
                      final n = int.tryParse(v!);
                      return n == null || n < 0 || n > 2147483647
                          ? 'Informe pontos inteiros válidos'
                          : null;
                    },
                  ),
                  DropdownButtonFormField<String>(
                    key: ValueKey(tipo),
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      for (final s in statusAdvertencia)
                        DropdownMenuItem(value: s, child: Text(s)),
                    ],
                    onChanged: (v) => status = v!,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    novo
                        ? 'Data automática. Após salvar, apenas pontos e status poderão ser editados por 30 dias.'
                        : 'A edição mantém o histórico e a data de inclusão.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (erro != null)
                    Text(
                      erro!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  if (ocupado) const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: ocupado ? null : () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: ocupado ? null : salvar,
            child: Text(novo && pessoa == null ? 'Buscar cadastro' : 'Salvar'),
          ),
        ],
      ),
    );
  }
}
