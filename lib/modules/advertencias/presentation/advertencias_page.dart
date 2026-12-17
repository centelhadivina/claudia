import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/di/injection_container.dart' as di;
import '../../auth/domain/entities/usuario_sistema.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../domain/advertencia.dart';
import 'ocorrencia_dialog.dart';

class AdvertenciasPage extends StatelessWidget {
  const AdvertenciasPage({super.key, this.nova = false});
  final bool nova;
  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (context, state) {
      if (state is! AuthAuthenticated ||
          !state.usuario.ativo ||
          !state.usuario.temPermissao(NivelAcesso.nivel2)) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Acesso restrito')),
        );
      }
      return ListaAdvertencias(
        key: ValueKey(state.usuario.id),
        repo: di.sl<AdvertenciasRepository>(),
        responsavel: state.usuario.nome,
        nova: nova,
      );
    },
  );
}

class ListaAdvertencias extends StatefulWidget {
  const ListaAdvertencias({
    super.key,
    required this.repo,
    required this.responsavel,
    this.nova = false,
  });
  final AdvertenciasRepository repo;
  final String responsavel;
  final bool nova;
  @override
  State<ListaAdvertencias> createState() => _ListaAdvertenciasState();
}

class _ListaAdvertenciasState extends State<ListaAdvertencias> {
  final cadastro = TextEditingController(), nome = TextEditingController();
  final rolagem = ScrollController();
  int pagina = 0;
  String numero = '', parte = '';
  late Future<List<Advertencia>> carga;
  final enviando = <String>{};
  @override
  void initState() {
    super.initState();
    carga = widget.repo.listar('', '', 0);
    if (widget.nova) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) abrir();
      });
    }
  }

  @override
  void dispose() {
    cadastro.dispose();
    nome.dispose();
    rolagem.dispose();
    super.dispose();
  }

  void carregar(int indice) {
    if (rolagem.hasClients) rolagem.jumpTo(0);
    setState(() {
      pagina = indice;
      carga = widget.repo.listar(numero, parte, pagina);
    });
  }

  void filtrar({bool limpar = false}) {
    if (limpar) {
      cadastro.clear();
      nome.clear();
    }
    numero = cadastro.text.trim();
    parte = nome.text.trim();
    carregar(0);
  }

  void avisar(String texto) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(texto)));
  Future<void> abrir([Advertencia? atual]) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => OcorrenciaDialog(
        repo: widget.repo,
        responsavel: widget.responsavel,
        atual: atual,
      ),
    );
    if (!mounted || ok != true) return;
    if (atual == null) {
      filtrar(limpar: true);
    } else {
      carregar(pagina);
    }
    avisar('Ocorrência salva.');
  }

  Future<void> avisos(Advertencia item) async {
    final configurado = widget.repo.notificacoesConfiguradas;
    final canal = await showDialog<Canal>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Enviar SMS ou push'),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text('${item.nome} · ${item.cadastro}'),
          ),
          if (!configurado)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Envio ainda não configurado. Nenhuma mensagem será enviada.',
              ),
            ),
          for (final c in Canal.values)
            ListTile(
              enabled: configurado,
              leading: Icon(
                c == Canal.sms
                    ? Icons.sms_outlined
                    : Icons.notifications_outlined,
              ),
              title: Text(c == Canal.sms ? 'Enviar SMS' : 'Enviar push'),
              onTap: () => Navigator.pop(ctx, c),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
    if (!mounted || canal == null || enviando.contains(item.id)) return;
    setState(() => enviando.add(item.id));
    try {
      final ok = await widget.repo.notificar(item, canal);
      if (mounted) {
        avisar(
          ok ? 'Envio confirmado pelo provedor.' : 'Envio não confirmado.',
        );
      }
    } catch (_) {
      if (mounted) avisar('Não foi possível confirmar o envio.');
    } finally {
      if (mounted) setState(() => enviando.remove(item.id));
    }
  }

  void historico(Advertencia item) {
    final dados = widget.repo.historico(item.id);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Histórico de alterações'),
        content: SizedBox(
          width: 440,
          child: FutureBuilder<List<Revisao>>(
            future: dados,
            builder: (_, snap) {
              if (snap.hasError) {
                return const Text('Não foi possível consultar o histórico.');
              }
              if (!snap.hasData) return const LinearProgressIndicator();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item.nome} · ${item.cadastro}'),
                  for (final r in snap.data!)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${r.pontos} pontos · ${r.status}'),
                      subtitle: Text(
                        "${r.versao == 1 ? 'Inclusão' : 'Edição'} · ${DateFormat('dd/MM/yyyy HH:mm').format(r.data)}",
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Advertências e suspensões'),
      actions: [
        IconButton(
          tooltip: 'Atualizar',
          onPressed: () => carregar(pagina),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: ListView(
          controller: rolagem,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  'Lista geral e histórico',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                FilledButton.icon(
                  onPressed: () => abrir(),
                  icon: const Icon(Icons.add),
                  label: const Text('Nova ocorrência'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Pontos por ano · Amarelo a partir de 7 · Suspensão a partir de 10 · Cancelados não somam pontos.',
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: cadastro,
                    decoration: const InputDecoration(
                      labelText: 'Cadastro',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => filtrar(),
                  ),
                ),
                SizedBox(
                  width: 300,
                  child: TextField(
                    controller: nome,
                    decoration: const InputDecoration(
                      labelText: 'Parte do nome',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => filtrar(),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => filtrar(),
                  icon: const Icon(Icons.search),
                  label: const Text('Filtrar'),
                ),
                TextButton(
                  onPressed: () => filtrar(limpar: true),
                  child: const Text('Limpar'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Advertencia>>(
              future: carga,
              builder: (_, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const LinearProgressIndicator();
                }
                if (snap.hasError) {
                  return Center(
                    child: TextButton(
                      onPressed: () => carregar(pagina),
                      child: const Text('Falha ao carregar. Tentar novamente'),
                    ),
                  );
                }
                const tamanho = AdvertenciasRepository.tamanhoPagina;
                final lista = snap.data!;
                return Column(
                  children: [
                    if (lista.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Nenhuma ocorrência encontrada.'),
                      ),
                    for (final item in lista.take(tamanho)) cartao(item),
                    if (pagina > 0 || lista.length > tamanho)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: 'Anterior',
                            onPressed: pagina > 0
                                ? () => carregar(pagina - 1)
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text('Página ${pagina + 1}'),
                          IconButton(
                            tooltip: 'Próxima',
                            onPressed: lista.length > tamanho
                                ? () => carregar(pagina + 1)
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget cartao(Advertencia item) {
    final cor = switch (item.situacao) {
      'SUSPENSO' => Colors.red.shade100,
      'AMARELO' => Colors.amber.shade200,
      _ => Colors.grey.shade200,
    };
    final editar = item.podeEditar(DateTime.now());
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${item.cadastro} · ${item.nome}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          "${DateFormat('dd/MM/yyyy').format(item.dataLocal)} · ${item.tipo.titulo} · ${item.pontos} pontos · ${item.status}",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(item.motivo),
        Text('Aplicada por ${item.responsavel}'),
      ],
    );
    final acoes = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${item.dataLocal.year} · ${item.pontosAno} pts · ${item.situacao}',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Histórico de alterações',
          onPressed: () => historico(item),
          icon: const Icon(Icons.history),
        ),
        IconButton(
          tooltip: 'Enviar SMS ou push',
          onPressed: item.status == 'CANCELADO' || enviando.contains(item.id)
              ? null
              : () => avisos(item),
          icon: const Icon(Icons.send_outlined),
        ),
        IconButton(
          tooltip: editar
              ? 'Editar pontos e status'
              : 'Prazo de 30 dias encerrado',
          onPressed: editar ? () => abrir(item) : null,
          icon: Icon(editar ? Icons.edit_outlined : Icons.lock_outline),
        ),
      ],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (_, limites) => limites.maxWidth >= 800
              ? Row(
                  children: [
                    Expanded(child: info),
                    acoes,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [info, const SizedBox(height: 8), acoes],
                ),
        ),
      ),
    );
  }
}
