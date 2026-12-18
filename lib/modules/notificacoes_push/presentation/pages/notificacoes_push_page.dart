import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/navigation/claudia_layout.dart';
import '../../../auth/domain/entities/usuario_sistema.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../data/notificacoes_push_supabase.dart';

class NotificacoesPushPage extends StatelessWidget {
  const NotificacoesPushPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (context, state) {
      if (state is! AuthAuthenticated ||
          !_podeGerenciarNotificacoes(state.usuario)) {
        return const Scaffold(
          body: Center(child: Text('Acesso restrito a usuários ativos.')),
        );
      }

      return ClaudiaLayout(
        usuario: state.usuario,
        breadcrumb: 'Notificações Push (App)',
        child: _NotificacoesPushContent(
          key: ValueKey(state.usuario.id),
          datasource: di.sl<NotificacoesPushSupabase>(),
        ),
      );
    },
  );
}

bool _podeGerenciarNotificacoes(UsuarioSistema usuario) =>
    usuario.ativo &&
    usuario.nivelAcesso.index >= NivelAcesso.nivel1.index &&
    usuario.nivelAcesso.index <= NivelAcesso.nivel4.index;

class _NotificacoesPushContent extends StatefulWidget {
  const _NotificacoesPushContent({super.key, required this.datasource});

  final NotificacoesPushSupabase datasource;

  @override
  State<_NotificacoesPushContent> createState() =>
      _NotificacoesPushContentState();
}

class _NotificacoesPushContentState extends State<_NotificacoesPushContent> {
  static const _categorias = {
    'aviso': 'Aviso',
    'festa': 'Festa',
    'curso': 'Curso',
    'advertencia': 'Advertência',
    'geral': 'Geral',
  };
  static const _rotas = {
    '/notifications': 'Notificações',
    '/home': 'Início',
    '/warnings': 'Advertências',
  };

  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _mensagemController = TextEditingController();
  final _cadastroController = TextEditingController();
  late Future<PushNotificationStats> _estatisticas;
  late Future<List<PushNotificationHistory>> _historico;
  String _categoria = 'aviso';
  String _publico = 'all';
  String _nucleo = 'CCU';
  String _rota = '/notifications';
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _atualizarDados();
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _mensagemController.dispose();
    _cadastroController.dispose();
    super.dispose();
  }

  void _atualizarDados() {
    _estatisticas = widget.datasource.carregarEstatisticas();
    _historico = widget.datasource.carregarHistorico();
  }

  void _atualizar() {
    setState(_atualizarDados);
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate() || _enviando) return;
    setState(() => _enviando = true);

    try {
      final resultado = await widget.datasource.enviar(
        title: _tituloController.text.trim(),
        body: _mensagemController.text.trim(),
        category: _categoria,
        targetType: _publico,
        targetValue: switch (_publico) {
          'nucleo' => _nucleo,
          'cadastro' => _cadastroController.text.trim(),
          _ => null,
        },
        route: _rota,
      );
      if (!mounted) return;
      _tituloController.clear();
      _mensagemController.clear();
      setState(_atualizarDados);
      _mostrarMensagem(
        'Enviadas ${resultado.sentCount} de ${resultado.totalTargets} '
        'notificações. Falhas: ${resultado.failedCount}.',
      );
    } catch (error) {
      if (mounted) _mostrarMensagem('Falha ao enviar a notificação: $error');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final narrow = constraints.maxWidth < 720;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: ListView(
            padding: EdgeInsets.all(narrow ? 16 : 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Notificações Push (App)',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Atualizar dados',
                    onPressed: _atualizar,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildEstatisticas(),
              const SizedBox(height: 24),
              _buildFormulario(),
              const SizedBox(height: 28),
              Text(
                'Histórico de envios',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _buildHistorico(),
            ],
          ),
        ),
      );
    },
  );

  Widget _buildEstatisticas() => FutureBuilder<PushNotificationStats>(
    future: _estatisticas,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _erroCarregamento(
          'Não foi possível carregar os dispositivos: ${snapshot.error}',
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: LinearProgressIndicator());
      }
      final stats = snapshot.data!;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _cartaoEstatistica('Aparelhos inscritos', stats.totalDevices),
          _cartaoEstatistica('Android', stats.android),
          _cartaoEstatistica('iOS PWA', stats.iosPwa),
          _cartaoEstatistica('Desktop', stats.desktop),
        ],
      );
    },
  );

  Widget _cartaoEstatistica(String titulo, int quantidade) => SizedBox(
    width: 220,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 8),
            Text(
              '$quantidade',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF105C32),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildFormulario() => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nova notificação',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tituloController,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Informe o título.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _mensagemController,
              maxLength: 500,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Mensagem',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Informe a mensagem.'
                  : null,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _campoSelecao(
                  label: 'Categoria',
                  value: _categoria,
                  options: _categorias,
                  onChanged: (value) {
                    if (value != null) setState(() => _categoria = value);
                  },
                ),
                _campoSelecao(
                  label: 'Público-alvo',
                  value: _publico,
                  options: const {
                    'all': 'Todos os aparelhos',
                    'nucleo': 'Núcleo',
                    'cadastro': 'Cadastro específico',
                  },
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _publico = value;
                      _cadastroController.clear();
                    });
                  },
                ),
                if (_publico == 'nucleo')
                  _campoSelecao(
                    label: 'Núcleo',
                    value: _nucleo,
                    options: const {'CCU': 'CCU', 'CPO': 'CPO'},
                    onChanged: (value) {
                      if (value != null) setState(() => _nucleo = value);
                    },
                  ),
                if (_publico == 'cadastro')
                  SizedBox(
                    width: 260,
                    child: TextFormField(
                      controller: _cadastroController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Número do cadastro',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          _publico == 'cadastro' &&
                              (value == null || value.trim().isEmpty)
                          ? 'Informe o número do cadastro.'
                          : null,
                    ),
                  ),
                _campoSelecao(
                  label: 'Tela ao tocar',
                  value: _rota,
                  options: _rotas,
                  onChanged: (value) {
                    if (value != null) setState(() => _rota = value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _enviando ? null : _enviar,
              icon: _enviando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: Text(_enviando ? 'Enviando...' : 'Enviar notificação'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _campoSelecao({
    required String label,
    required String value,
    required Map<String, String> options,
    required ValueChanged<String?> onChanged,
  }) => SizedBox(
    width: 260,
    child: DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: options.entries
          .map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          )
          .toList(),
      onChanged: onChanged,
    ),
  );

  Widget _buildHistorico() => FutureBuilder<List<PushNotificationHistory>>(
    future: _historico,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _erroCarregamento(
          'Não foi possível carregar o histórico: ${snapshot.error}',
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: LinearProgressIndicator());
      }
      if (snapshot.data!.isEmpty) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text('Ainda não há notificações enviadas.'),
          ),
        );
      }

      return Column(
        children: snapshot.data!
            .map(
              (item) => Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.notifications_outlined,
                    color: Color(0xFF187A43),
                  ),
                  title: Text(item.title),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${item.body}\n'
                      '${_descricaoPublico(item)} · ${_categorias[item.category] ?? item.category} · '
                      '${item.sentCount} enviados · ${item.failedCount} falhas',
                    ),
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    DateFormat('dd/MM/yy HH:mm').format(item.createdAt),
                  ),
                ),
              ),
            )
            .toList(),
      );
    },
  );

  String _descricaoPublico(PushNotificationHistory item) {
    return switch (item.targetType) {
      'all' => 'Todos os aparelhos',
      'nucleo' => 'Núcleo ${item.targetValue ?? ''}'.trim(),
      'cadastro' => 'Cadastro ${item.targetValue ?? ''}'.trim(),
      _ => '${item.targetType} ${item.targetValue ?? ''}'.trim(),
    };
  }

  Widget _erroCarregamento(String mensagem) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(mensagem, style: TextStyle(color: Colors.red.shade700)),
    ),
  );
}
