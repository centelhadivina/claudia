import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart' as di;
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../domain/financeiro.dart';
import 'financeiro_dialogs.dart';

class FinanceiroPage extends StatelessWidget {
  const FinanceiroPage({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (_, state) {
      if (state is! AuthAuthenticated || !state.usuario.podeVerFinanceiro) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(
            child: Text('Acesso restrito ao Financeiro e à administração.'),
          ),
        );
      }
      return PainelMensalidades(
        key: ValueKey(state.usuario.id),
        repo: di.sl<FinanceiroRepository>(),
      );
    },
  );
}

class PainelMensalidades extends StatefulWidget {
  final FinanceiroRepository repo;
  const PainelMensalidades({super.key, required this.repo});
  @override
  State<PainelMensalidades> createState() => _PainelMensalidadesState();
}

class _PainelMensalidadesState extends State<PainelMensalidades> {
  final busca = TextEditingController();
  final horizontal = ScrollController();
  final vertical = ScrollController();
  final anoAtual = DateTime.now().year;
  late int ano = anoAtual;
  late Future<PainelFinanceiro> carga = widget.repo.listar(ano);
  SituacaoAnual? filtro;
  int pagina = 0;
  static const tamanho = 15;
  @override
  void dispose() {
    busca.dispose();
    horizontal.dispose();
    vertical.dispose();
    super.dispose();
  }

  void atualizar([int? novo]) {
    setState(() {
      if (novo != null) {
        ano = novo;
        pagina = 0;
      }
      carga = widget.repo.listar(ano);
    });
  }

  Future<void> dialogo(Widget conteudo) async {
    final salvo = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => conteudo,
    );
    if (salvo == true && mounted) atualizar();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Financeiro'),
      actions: [
        DropdownButton<int>(
          value: ano,
          items: [
            for (int a = anoAtual + 1; a >= math.min(2026, anoAtual); a--)
              DropdownMenuItem(value: a, child: Text('$a')),
          ],
          onChanged: (a) => atualizar(a),
        ),
        IconButton(
          tooltip: 'Atualizar',
          onPressed: () => atualizar(),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<PainelFinanceiro>(
      future: carga,
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => atualizar(),
              child: const Text(
                'Falha ao consultar o financeiro. Tentar novamente',
              ),
            ),
          );
        }
        final dados = snap.requireData;
        final config = dados.periodo;
        final contas = dados.contas
            .where((c) => c.corresponde(busca.text, filtro))
            .toList();
        final paginas = math.max(1, (contas.length / tamanho).ceil());
        final atual = math.min(pagina, paginas - 1);
        final linhas = contas.skip(atual * tamanho).take(tamanho).toList();
        final total = contas.any((c) => c.total == null)
            ? null
            : contas.fold<int>(0, (s, c) => s + c.total!);
        return ListView(
          controller: vertical,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                Text(
                  'Mensalidades · $ano',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () =>
                      dialogo(ConfiguracaoFinanceira(config, widget.repo)),
                  label: Text(
                    config.mensalidade == null
                        ? 'Configurar mensalidade'
                        : '${reais(config.mensalidade!)} · Dia ${config.dia}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 290,
                  child: TextField(
                    controller: busca,
                    onChanged: (_) => setState(() => pagina = 0),
                    decoration: const InputDecoration(
                      labelText: 'Nome do membro',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 210,
                  child: DropdownButtonFormField<SituacaoAnual>(
                    isExpanded: true,
                    key: ValueKey(filtro),
                    initialValue: filtro,
                    decoration: const InputDecoration(
                      labelText: 'Status geral',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Todos')),
                      for (final f in SituacaoAnual.values)
                        DropdownMenuItem(value: f, child: Text(f.rotulo)),
                    ],
                    onChanged: (v) => setState(() {
                      pagina = 0;
                      filtro = v;
                    }),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    busca.clear();
                    filtro = null;
                    pagina = 0;
                  }),
                  child: const Text('Limpar filtros'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  '${contas.length} membros',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  total == null
                      ? 'Total pendente · configure a mensalidade'
                      : 'Total em débito · ${reais(total)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const Text(
              'O total inclui débitos anteriores, meses em aberto e acordos. Deslize a tabela para ver todos os meses.',
            ),
            const SizedBox(height: 12),
            if (linhas.isEmpty)
              const Center(child: Text('Nenhum membro encontrado.'))
            else
              tabela(linhas),
            if (paginas > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Página anterior',
                    onPressed: atual == 0 ? null : () => mudarPagina(atual - 1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${atual + 1} de $paginas'),
                  IconButton(
                    tooltip: 'Próxima página',
                    onPressed: atual + 1 >= paginas
                        ? null
                        : () => mudarPagina(atual + 1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
          ],
        );
      },
    ),
  );

  void mudarPagina(int indice) {
    setState(() => pagina = indice);
    if (vertical.hasClients) vertical.jumpTo(0);
  }

  Widget tabela(List<ContaMembro> linhas) => LayoutBuilder(
    builder: (context, limites) {
      final compacto = limites.maxWidth < 780;
      final fixo = compacto
          ? (limites.maxWidth * 0.44).clamp(108.0, 215.0)
          : 450.0;
      final altura = compacto ? 100.0 : 66.0;
      Widget linha(int indice, Widget filho) => Container(
        height: indice < 0 ? 48 : altura,
        alignment: Alignment.centerLeft,
        color: indice < 0
            ? const Color(0xffe2eee9)
            : indice.isEven
            ? Colors.white
            : const Color(0xfff6f8f7),
        child: filho,
      );
      Widget celula(String texto, double largura, {bool destaque = false}) =>
          SizedBox(
            width: largura,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Tooltip(
                message: texto,
                child: Text(
                  texto,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: TextStyle(
                    fontWeight: destaque ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          );
      Widget acoes(ContaMembro c) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final acao in [
            'Editar',
            'Acordo',
            'Enviar mensagem',
            'Enviar boleto',
          ])
            IconButton(
              tooltip: acao,
              iconSize: 19,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 34, height: 38),
              onPressed: () => dialogo(
                acao == 'Acordo'
                    ? DialogoAcordo(c, widget.repo)
                    : acao == 'Editar'
                    ? EditarConta(c, widget.repo)
                    : MensagemFinanceira(
                        c,
                        widget.repo,
                        boleto: acao == 'Enviar boleto',
                      ),
              ),
              icon: Icon(switch (acao) {
                'Editar' => Icons.edit_outlined,
                'Acordo' => Icons.handshake_outlined,
                'Enviar boleto' => Icons.receipt_long_outlined,
                _ => Icons.sms_outlined,
              }),
            ),
        ],
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: fixo,
              child: Column(
                children: [
                  linha(
                    -1,
                    compacto
                        ? celula('Matrícula e nome', fixo, destaque: true)
                        : Row(
                            children: [
                              celula('Matrícula', 80, destaque: true),
                              celula('Nome', 200, destaque: true),
                              celula('Ações', 170, destaque: true),
                            ],
                          ),
                  ),
                  for (final (i, c) in linhas.indexed)
                    linha(
                      i,
                      compacto
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                celula(
                                  '${c.matricula} · ${c.nome}',
                                  fixo,
                                  destaque: true,
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: acoes(c),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                celula(c.matricula, 80),
                                celula(c.nome, 200, destaque: true),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: acoes(c),
                                ),
                              ],
                            ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Scrollbar(
                controller: horizontal,
                thumbVisibility: true,
                trackVisibility: true,
                interactive: true,
                child: SingleChildScrollView(
                  controller: horizontal,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      linha(
                        -1,
                        Row(
                          children: [
                            celula('Débitos anteriores', 132, destaque: true),
                            for (final mes in meses)
                              SizedBox(
                                width: 102,
                                child: Center(
                                  child: Text(
                                    mes,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            celula('Status', 122, destaque: true),
                            celula('Total', 140, destaque: true),
                          ],
                        ),
                      ),
                      for (final (i, c) in linhas.indexed)
                        linha(
                          i,
                          Row(
                            children: [
                              celula(reais(c.anteriores), 132),
                              for (final s in c.situacoes) indicador(s.rotulo),
                              SizedBox(
                                width: 122,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: indicador(c.status.rotulo),
                                ),
                              ),
                              celula(
                                c.total == null ? 'Pendente' : reais(c.total!),
                                140,
                                destaque: true,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget indicador(String status) {
    final cor = switch (status) {
      'PAGO' || 'TUDO PAGO' => Colors.green,
      'EM ABERTO' => Colors.red,
      'ACORDO' => Colors.orange,
      _ => Colors.blueGrey,
    };
    return SizedBox(
      width: 102,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: cor.shade50,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: cor.shade900,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
