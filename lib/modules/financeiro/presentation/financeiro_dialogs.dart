import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../domain/financeiro.dart';

class ConfiguracaoFinanceira extends StatefulWidget {
  final Competencia periodo;
  final FinanceiroRepository repo;
  const ConfiguracaoFinanceira(this.periodo, this.repo, {super.key});
  @override
  State<ConfiguracaoFinanceira> createState() => _ConfiguracaoFinanceiraState();
}

class _ConfiguracaoFinanceiraState extends State<ConfiguracaoFinanceira> {
  late String valor = widget.periodo.mensalidade == null
      ? ''
      : decimal(widget.periodo.mensalidade!);
  late String dia = widget.periodo.dia.toString();
  bool ocupado = false;
  String? erro;
  Future<void> salvar() async {
    final mensalidade = lerCentavos(valor), d = int.tryParse(dia);
    if (mensalidade == null ||
        mensalidade <= 0 ||
        d == null ||
        d < 1 ||
        d > 31) {
      setState(() => erro = 'Informe um valor positivo e um dia de 1 a 31.');
      return;
    }
    setState(() => ocupado = true);
    try {
      await widget.repo.configurar(widget.periodo.ano, mensalidade, d);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          ocupado = false;
          erro = 'Não foi possível salvar a mensalidade.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !ocupado,
    child: AlertDialog(
      title: Text('Mensalidade de ${widget.periodo.ano}'),
      scrollable: true,
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: valor,
              enabled: !ocupado,
              decoration: const InputDecoration(
                labelText: 'Valor mensal (R\$)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (v) => valor = v,
            ),
            TextFormField(
              initialValue: dia,
              enabled: !ocupado,
              decoration: const InputDecoration(labelText: 'Dia do vencimento'),
              keyboardType: TextInputType.number,
              onChanged: (v) => dia = v,
            ),
            const SizedBox(height: 16),
            const Text(
              'O valor vale para todos os meses em aberto ou em acordo deste ano. A parcela automática fica em aberto no dia seguinte ao vencimento. Em meses mais curtos, vale o último dia.',
            ),
            if (erro != null)
              Text(
                erro!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: ocupado ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: ocupado ? null : salvar,
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

class EditarConta extends StatefulWidget {
  final ContaMembro conta;
  final FinanceiroRepository repo;
  const EditarConta(this.conta, this.repo, {super.key});
  @override
  State<EditarConta> createState() => _EditarContaState();
}

class _EditarContaState extends State<EditarConta> {
  late final ajustes = List.of(widget.conta.ajustes);
  late bool negociando = widget.conta.negociando;
  late String anterior = decimal(widget.conta.anteriores);
  bool ocupado = false;
  String? erro;

  Future<void> salvar(ContaMembro conta) async {
    setState(() => ocupado = true);
    try {
      final ok = await widget.repo.salvar(conta);
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
        return;
      }
      erro = 'Registro alterado. Feche e atualize a lista antes de editar.';
    } catch (_) {
      erro = 'Não foi possível salvar. Tente novamente.';
    }
    if (mounted) setState(() => ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    final valor = lerCentavos(anterior);
    final atual = widget.conta.ajustar(
      valor ?? 0,
      ajustes,
      emNegociacao: negociando,
    );
    final total = atual.total;
    return PopScope(
      canPop: !ocupado,
      child: AlertDialog(
        title: Text('Editar · ${atual.periodo.ano}'),
        scrollable: true,
        content: SizedBox(
          width: 615,
          child: AbsorbPointer(
            absorbing: ocupado,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${atual.matricula} · ${atual.nome}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextFormField(
                  initialValue: anterior,
                  decoration: InputDecoration(
                    labelText: 'Débitos anteriores (R\$)',
                    errorText: valor == null
                        ? 'Informe um valor com até duas casas decimais'
                        : null,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (v) => setState(() => anterior = v),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Automático segue a entrada do membro e o vencimento. Uma escolha manual permanece até ser alterada.',
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 14,
                  children: [
                    for (int i = 0; i < 12; i++)
                      SizedBox(
                        width: 194,
                        child: DropdownButtonFormField<String>(
                          initialValue: ajustes[i]?.rotulo ?? 'auto',
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: meses[i],
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'auto',
                              child: Text(
                                'Auto · ${atual.automatico(i + 1).rotulo}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            for (final s in SituacaoMes.values)
                              DropdownMenuItem(
                                value: s.rotulo,
                                child: Text(
                                  s.rotulo,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(
                            () => ajustes[i] = v == 'auto'
                                ? null
                                : SituacaoMes.values.firstWhere(
                                    (s) => s.rotulo == v,
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (atual.anteriores > 0 ||
                    atual.situacoes.contains(SituacaoMes.aberto))
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Em negociação'),
                    value: negociando,
                    onChanged: (v) => setState(() => negociando = v!),
                  ),
                if (valor != null)
                  Text(
                    "${atual.status.rotulo} · ${total == null ? 'Configure a mensalidade' : 'Total ${reais(total)}'}",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                if (erro != null)
                  Text(
                    erro!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: ocupado ? null : () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: ocupado || valor == null ? null : () => salvar(atual),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

class MensagemFinanceira extends StatefulWidget {
  final ContaMembro conta;
  final FinanceiroRepository repo;
  final bool boleto;
  const MensagemFinanceira(
    this.conta,
    this.repo, {
    required this.boleto,
    super.key,
  });
  @override
  State<MensagemFinanceira> createState() => _MensagemFinanceiraState();
}

class _MensagemFinanceiraState extends State<MensagemFinanceira> {
  final telefone = TextEditingController();
  String boleto = '';
  late String mensagem = widget.boleto
      ? 'Olá! Segue o boleto da Centelha.'
      : 'Olá! Entre em contato com o Financeiro da Centelha.';
  bool buscando = true, ocupado = false;
  String? aviso;
  @override
  void initState() {
    super.initState();
    buscar();
  }

  Future<void> buscar() async {
    try {
      final numero = await widget.repo.celular(widget.conta.id);
      if (mounted) telefone.text = numero ?? '';
    } catch (_) {
      aviso = 'Não foi possível consultar o telefone.';
    }
    if (mounted) setState(() => buscando = false);
  }

  @override
  void dispose() {
    telefone.dispose();
    super.dispose();
  }

  String get texto =>
      [mensagem.trim(), if (widget.boleto) boleto.trim()].join('\n');
  Future<void> enviar(String canal) async {
    final numero = telefone.text.replaceAll(RegExp('[^0-9]'), '');
    if (mensagem.trim().isEmpty || (widget.boleto && boleto.trim().isEmpty)) {
      setState(() => aviso = 'Preencha os campos da mensagem.');
      return;
    }
    if (canal == 'sms' && (numero.length < 10 || numero.length > 15)) {
      setState(() => aviso = 'Confira o celular com DDD.');
      return;
    }
    setState(() => ocupado = true);
    try {
      if (canal == 'sms') {
        final uri = Uri(
          scheme: 'sms',
          path: numero,
          query: 'body=${Uri.encodeComponent(texto)}',
        );
        final abriu = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        aviso = abriu
            ? 'Confirme o envio no aplicativo de SMS.'
            : 'SMS indisponível. Copie a mensagem para enviar manualmente.';
      } else if (canal == 'push') {
        final ok = await widget.repo.enviarPush(widget.conta, texto);
        aviso = ok
            ? 'Envio confirmado pelo provedor.'
            : 'Envio não confirmado.';
      } else {
        await Clipboard.setData(ClipboardData(text: texto));
        aviso = 'Mensagem copiada para envio manual.';
      }
    } catch (_) {
      aviso = 'Não foi possível concluir. Tente copiar a mensagem.';
    }
    if (mounted) setState(() => ocupado = false);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !ocupado,
    child: AlertDialog(
      scrollable: true,
      title: Text(widget.boleto ? 'Enviar boleto' : 'Enviar mensagem'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.conta.matricula} · ${widget.conta.nome}'),
            if (widget.boleto)
              TextFormField(
                enabled: !ocupado,
                decoration: const InputDecoration(
                  labelText: 'Link ou linha digitável do boleto já emitido',
                ),
                onChanged: (v) => boleto = v,
              ),
            TextFormField(
              initialValue: mensagem,
              enabled: !ocupado,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Mensagem'),
              onChanged: (v) => mensagem = v,
            ),
            TextField(
              controller: telefone,
              enabled: !buscando && !ocupado,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Celular para SMS',
                helperText: 'Confirme o número antes de abrir o SMS.',
              ),
            ),
            if (buscando) const LinearProgressIndicator(),
            if (!widget.repo.pushConfigurado)
              const Text('Push ainda não configurado.'),
            if (aviso != null)
              Text(aviso!, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: ocupado ? null : () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        TextButton(
          onPressed: ocupado ? null : () => enviar('copiar'),
          child: const Text('Copiar'),
        ),
        TextButton(
          onPressed: ocupado || !widget.repo.pushConfigurado
              ? null
              : () => enviar('push'),
          child: const Text('Enviar push'),
        ),
        FilledButton(
          onPressed: ocupado || buscando ? null : () => enviar('sms'),
          child: const Text('Abrir SMS'),
        ),
      ],
    ),
  );
}

class DialogoAcordo extends StatefulWidget {
  final ContaMembro conta;
  final FinanceiroRepository repo;
  const DialogoAcordo(this.conta, this.repo, {super.key});
  @override
  State<DialogoAcordo> createState() => _DialogoAcordoState();
}

class _DialogoAcordoState extends State<DialogoAcordo> {
  late final abertos = [
    for (final (i, status) in widget.conta.situacoes.indexed)
      if (status == SituacaoMes.aberto) i + 1,
  ];
  late final selecionados = abertos.toSet();
  int parcelas = 1;
  bool ocupado = false;
  String? erro;
  Future<void> salvar(Acordo acordo) async {
    setState(() => ocupado = true);
    try {
      final ok = await widget.repo.acordar(
        widget.conta,
        acordo.competencias,
        acordo.parcelas,
      );
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
        return;
      }
      erro = 'Meses ou mensalidade alterados. Atualize a lista.';
    } catch (_) {
      erro = 'Não foi possível registrar o acordo.';
    }
    if (mounted) setState(() => ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    final conta = widget.conta;
    final valor = conta.periodo.mensalidade;
    final total = selecionados.length * (valor ?? 0);
    final valido = parcelas >= 1 && parcelas <= 120 && parcelas <= total;
    final proposta = valido
        ? Acordo(selecionados.toList()..sort(), total, parcelas)
        : null;
    return PopScope(
      canPop: !ocupado,
      child: AlertDialog(
        scrollable: true,
        title: Text('Acordo · ${conta.periodo.ano}'),
        content: SizedBox(
          width: 480,
          child: AbsorbPointer(
            absorbing: ocupado,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${conta.matricula} · ${conta.nome}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (abertos.isEmpty)
                  const Text('Nenhum mês em aberto para negociar.')
                else if (valor == null)
                  const Text('Configure a mensalidade antes de criar o acordo.')
                else ...[
                  Text('Meses em aberto · ${reais(valor)} por mês'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final mes in abertos)
                        FilterChip(
                          label: Text(meses[mes - 1]),
                          selected: selecionados.contains(mes),
                          onSelected: (v) => setState(() {
                            if (v) {
                              selecionados.add(mes);
                            } else {
                              selecionados.remove(mes);
                            }
                          }),
                        ),
                    ],
                  ),
                  TextFormField(
                    initialValue: '1',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Número de parcelas',
                      errorText: total > 0 && !valido
                          ? 'Use de 1 a 120 parcelas de pelo menos um centavo.'
                          : null,
                    ),
                    onChanged: (v) =>
                        setState(() => parcelas = int.tryParse(v) ?? 0),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Total do acordo · ${reais(total)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (proposta != null) Text(proposta.descricao),
                  const SizedBox(height: 8),
                  const Text(
                    'Os meses selecionados passam para ACORDO e continuam no total até a baixa manual. Débitos anteriores ficam fora deste parcelamento.',
                  ),
                ],
                if (conta.acordos.isNotEmpty) ...[
                  const Divider(),
                  Text(
                    'Acordos registrados',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  for (final acordo in conta.acordos)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        "${acordo.competencias.map((m) => meses[m - 1]).join(', ')} · ${reais(acordo.total)}",
                      ),
                      subtitle: Text(
                        "${acordo.data!.day}/${acordo.data!.month}/${acordo.data!.year} · ${acordo.descricao}",
                      ),
                    ),
                ],
                if (erro != null)
                  Text(
                    erro!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: ocupado ? null : () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
          FilledButton(
            onPressed: ocupado || proposta == null
                ? null
                : () => salvar(proposta),
            child: const Text('Registrar acordo'),
          ),
        ],
      ),
    );
  }
}
