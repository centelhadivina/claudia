import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/domain/entities/usuario_sistema.dart';
import '../../../organizacao/domain/entities/grupo.dart';
import '../../data/datasources/gestao_grupo_datasource.dart';
import '../../data/models/gestao_grupo_membro_model.dart';
import '../controllers/gestao_grupo_controller.dart';
import '../../domain/tipo_grupo.dart';

class GerenciarGruposPage extends StatelessWidget {
  final TipoGrupo tipo;
  const GerenciarGruposPage(this.tipo, {super.key});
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
      return PainelGrupos(
        tipo: tipo,
        key: ValueKey(state.usuario.id),
        admin: state.usuario.nivelAcesso == NivelAcesso.nivel4,
      );
    },
  );
}

class PainelGrupos extends StatefulWidget {
  final TipoGrupo tipo;
  final bool admin;
  const PainelGrupos({super.key, required this.tipo, required this.admin});
  @override
  State<PainelGrupos> createState() => _PainelGruposState();
}

class _PainelGruposState extends State<PainelGrupos> {
  late final c = Get.find<GestaoGrupoController>(tag: widget.tipo.codigo);
  GestaoGrupoDatasource get dados => c.repository.dados;
  bool carregando = true, erro = false;
  String busca = '';
  final abertos = <String>{};

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() {
      carregando = true;
      erro = false;
    });
    try {
      await c.carregarTodos();
    } catch (_) {
      erro = true;
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> executar(Future<void> Function() acao) async {
    if (!mounted || carregando) return;
    setState(() => carregando = true);
    try {
      await acao();
    } catch (e) {
      if (!mounted) return;
      setState(() => carregando = false);
      final duplicado = e is PostgrestException && e.code == '23505';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            duplicado
                ? 'Grupo ou vínculo já cadastrado.'
                : 'Não foi possível salvar. Confira suas permissões e atualize a lista.',
          ),
        ),
      );
      return;
    }
    if (mounted) await carregar();
  }

  Future<void> grupo([Grupo? atual]) async {
    var nome = atual?.nome ?? '';
    var descricao = atual?.descricao ?? '';
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(atual == null ? 'Criar grupo' : 'Editar grupo'),
        scrollable: true,
        content: SizedBox(
          width: 420,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: nome,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Nome do grupo'),
                  maxLength: 100,
                  onChanged: (v) => nome = v,
                  validator: (v) {
                    if (nome.trim().isEmpty) return 'Informe o nome do grupo';
                    if (c.grupos.any(
                      (g) =>
                          g.id != atual?.id &&
                          g.nome.trim().toLowerCase() ==
                              nome.trim().toLowerCase(),
                    )) {
                      return 'Este nome já está em uso';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  initialValue: descricao,
                  decoration: const InputDecoration(labelText: 'Descrição'),
                  maxLines: 3,
                  onChanged: (v) => descricao = v,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await executar(() => dados.salvarGrupo(atual?.id, nome, descricao));
    }
  }

  Future<void> excluir(Grupo g, [Participacao? m]) async {
    if (m == null && !widget.admin) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(m == null ? 'Excluir grupo?' : 'Remover membro?'),
        content: Text(
          m == null
              ? 'Excluir “${g.nome}” e todos os seus vínculos? Os cadastros dos membros serão mantidos.'
              : 'Remover ${m.nome} de “${g.nome}”? O cadastro e os demais grupos serão mantidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(m == null ? 'Excluir' : 'Remover'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await executar(
        () =>
            m == null ? dados.excluirGrupo(g.id!) : dados.remover(g.id!, m.id),
      );
    }
  }

  Future<void> membro(Grupo g, [Participacao? atual]) async {
    final opcoes = c.disponiveis(g.id!);
    String rotulo(Registro p) => "${p['cadastro']} · ${p['nome']}";
    Registro? pessoa;
    String funcao = atual?.funcao ?? widget.tipo.funcaoPadrao;
    String? atividade = atual?.atividadeEspiritual;
    if (atividade == '') atividade = null;
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(atual == null ? 'Adicionar membro' : 'Editar membro'),
        scrollable: true,
        content: SizedBox(
          width: 420,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.nome, style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 16),
                if (atual == null)
                  Autocomplete<Registro>(
                    displayStringForOption: rotulo,
                    optionsBuilder: (texto) => opcoes.where(
                      (p) => rotulo(
                        p,
                      ).toLowerCase().contains(texto.text.trim().toLowerCase()),
                    ),
                    onSelected: (p) => pessoa = p,
                    fieldViewBuilder: (context, controller, focus, submit) =>
                        TextFormField(
                          controller: controller,
                          focusNode: focus,
                          onFieldSubmitted: (_) => submit(),
                          decoration: InputDecoration(
                            labelText: 'Nome ou cadastro',
                            helperText: opcoes.isEmpty
                                ? 'Nenhum membro ativo disponível'
                                : 'Selecione um resultado',
                          ),
                          validator: (v) =>
                              pessoa == null || v != rotulo(pessoa!)
                              ? 'Selecione um membro da lista'
                              : null,
                        ),
                  )
                else
                  Text('${atual.numeroCadastro} · ${atual.nome}'),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: funcao,
                  decoration: const InputDecoration(labelText: 'Função'),
                  items: [
                    for (final f in widget.tipo.funcoes)
                      DropdownMenuItem(value: f, child: Text(f)),
                  ],
                  onChanged: (f) => funcao = f!,
                ),
                if (widget.tipo.temAtividade)
                  DropdownButtonFormField<String>(
                    initialValue: atividade,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Atividade espiritual',
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Não informada'),
                      ),
                      for (final a in {...c.atividades, ?atividade})
                        DropdownMenuItem(
                          value: a,
                          child: Text(a, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (a) => atividade = a,
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await executar(
        () => dados.salvarVinculo(
          g.id!,
          atual?.id,
          pessoa ?? {},
          funcao,
          atividade,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = c.grupos
        .where((g) => g.nome.toLowerCase().contains(busca))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tipo.titulo),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: carregando ? null : carregar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : erro
          ? Center(
              child: TextButton(
                onPressed: carregar,
                child: const Text('Falha ao carregar. Tentar novamente'),
              ),
            )
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Text(
                          'Grupos (${lista.length})',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        FilledButton.icon(
                          onPressed: () => grupo(),
                          icon: const Icon(Icons.add),
                          label: const Text('Criar grupo'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: busca,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        labelText: 'Buscar grupo',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) =>
                          setState(() => busca = v.trim().toLowerCase()),
                    ),
                    const SizedBox(height: 12),
                    if (lista.isEmpty)
                      const Center(child: Text('Nenhum grupo encontrado.')),
                    for (final g in lista) cartao(g),
                  ],
                ),
              ),
            ),
    );
  }

  Widget cartao(Grupo g) {
    final membros = c.filtrar(grupoId: g.id);
    return Card(
      key: ValueKey(g.id),
      child: ExpansionTile(
        initiallyExpanded: abertos.contains(g.id),
        onExpansionChanged: (v) {
          if (v) {
            abertos.add(g.id!);
          } else {
            abertos.remove(g.id);
          }
        },
        title: Text(g.nome),
        subtitle: Text('${membros.length} membro(s)'),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (g.descricao?.isNotEmpty == true) Text(g.descricao!),
          Wrap(
            children: [
              TextButton.icon(
                onPressed: () => membro(g),
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Adicionar membro'),
              ),
              TextButton.icon(
                onPressed: () => grupo(g),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar grupo'),
              ),
              if (widget.admin)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () => excluir(g),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir grupo'),
                ),
            ],
          ),
          const Divider(),
          if (membros.isEmpty) const Text('Nenhum membro neste grupo.'),
          for (final m in membros)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(m.nome),
              subtitle: Text(
                [
                  m.numeroCadastro,
                  m.funcao,
                  m.atividadeEspiritual,
                ].where((s) => s.isNotEmpty).join(' · '),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Editar membro',
                    onPressed: () => membro(g, m),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Remover membro',
                    onPressed: () => excluir(g, m),
                    icon: const Icon(Icons.person_remove_outlined),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
