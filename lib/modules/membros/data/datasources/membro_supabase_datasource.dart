import '../../../../core/error/exceptions.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/utils/string_utils.dart';
import '../models/membro_model.dart';
import 'membro_datasource.dart';

/// Datasource para operações com membros usando Supabase
/// NOTA: Esta implementação é temporária e usa sincronização forçada.
/// Em uma implementação ideal, toda a arquitetura deveria ser async.
class MembroSupabaseDatasource implements MembroDatasource {
  final SupabaseService _supabaseService;

  // Cache local para simular operações síncronas
  final List<MembroModel> _cache = [];
  bool _cacheCarregado = false;
  String? _cacheUsuarioId;

  MembroSupabaseDatasource(this._supabaseService);

  @override
  Future<void> adicionarMembro(MembroModel membro) async {
    // Operação assíncrona
    final data = membro.toJson();
    data.remove('id');
    data.remove('data_criacao');
    data.remove('data_ultima_alteracao');

    try {
      print('📤 [MEMBROS DS] Adicionando membro ${membro.numeroCadastro}...');
      await _garantirCacheCarregado();
      await _supabaseService.client.from('membros_historico').insert(data);
      _cache.add(membro);
      print('✅ [MEMBROS DS] Membro adicionado com sucesso');
    } catch (error) {
      print('❌ [MEMBROS DS] Erro ao adicionar: $error');
      throw ServerException('Erro ao adicionar membro: $error');
    }
  }

  @override
  Future<void> atualizarMembro(MembroModel membro) async {
    if (membro.id == null) {
      throw ServerException('ID é obrigatório para atualização');
    }

    final data = membro.toJson();
    data.remove('data_criacao');

    try {
      print('📤 [MEMBROS DS] Atualizando membro ${membro.numeroCadastro}...');
      await _supabaseService.client
          .from('membros_historico')
          .update(data)
          .eq('id', membro.id!);

      final index = _cache.indexWhere((m) => m.id == membro.id);
      if (index != -1) {
        _cache[index] = membro;
      }
      print('✅ [MEMBROS DS] Membro atualizado com sucesso');
    } catch (error) {
      print('❌ [MEMBROS DS] Erro ao atualizar: $error');
      throw ServerException('Erro ao atualizar membro: $error');
    }
  }

  @override
  Future<void> garantirDadosCarregados() async {
    await _garantirCacheCarregado();
  }

  @override
  MembroModel? getMembroPorCpf(String cpf) {
    final cpfNormalizado = cpf.replaceAll(RegExp(r'[^\d]'), '');
    if (cpfNormalizado.isEmpty) return null;

    return _cache.cast<MembroModel?>().firstWhere(
      (m) => m?.cpf.replaceAll(RegExp(r'[^\d]'), '') == cpfNormalizado,
      orElse: () => null,
    );
  }

  @override
  MembroModel? getMembroPorNumero(String numero) {
    print('🔍 [MEMBROS DATASOURCE] Buscando membro por número: "$numero"');
    print('📊 [MEMBROS DATASOURCE] Cache tem ${_cache.length} membros');

    final numeroNormalizado = normalizarNumeroCadastro(numero);
    if (numeroNormalizado.isEmpty) return null;

    final resultado = _cache.cast<MembroModel?>().firstWhere(
      (m) {
        final match =
            m != null &&
            normalizarNumeroCadastro(m.numeroCadastro) == numeroNormalizado;
        if (match) {
          print(
            '✅ [MEMBROS DATASOURCE] Encontrado: ${m.nome} (${m.numeroCadastro})',
          );
        }
        return match;
      },
      orElse: () {
        print('⚠️ [MEMBROS DATASOURCE] Membro não encontrado no cache');
        print('   Exemplos de números no cache:');
        _cache.take(5).forEach((m) {
          print('   - ${m.numeroCadastro} (${m.nome})');
        });
        return null;
      },
    );

    return resultado;
  }

  @override
  List<MembroModel> getMembros() {
    return List.from(_cache);
  }

  @override
  List<MembroModel> pesquisarPorNome(String nome) {
    final nomeNormalizado = normalizarParaBusca(nome);
    return _cache
        .where((m) => normalizarParaBusca(m.nome).contains(nomeNormalizado))
        .toList();
  }

  @override
  Future<void> removerMembro(String numero) async {
    try {
      print('🗑️  [MEMBROS DS] Removendo membro $numero...');
      await _supabaseService.client
          .from('membros_historico')
          .delete()
          .eq('cadastro', numero);
      _cache.removeWhere((m) => m.numeroCadastro == numero);
      print('✅ [MEMBROS DS] Membro removido com sucesso');
    } catch (error) {
      print('❌ [MEMBROS DS] Erro ao remover: $error');
      throw ServerException('Erro ao remover membro: $error');
    }
  }

  /// Carrega cache inicial
  Future<void> _carregarCache() async {
    final usuarioId = _supabaseService.client.auth.currentUser?.id;
    if (_cacheCarregado && _cacheUsuarioId == usuarioId) return;

    _cache.clear();
    _cacheCarregado = false;

    try {
      print('🔍 [MEMBROS DATASOURCE] Consultando tabela membros_historico...');
      const tamanhoPagina = 100;
      final membros = <MembroModel>[];
      var inicio = 0;

      while (true) {
        final response = await _supabaseService.client
            .from('membros_historico')
            .select()
            .order('nome', ascending: true)
            .order('id')
            .range(inicio, inicio + tamanhoPagina - 1);
        final pagina = (response as List).cast<Map<String, dynamic>>();

        for (final registro in pagina) {
          try {
            membros.add(MembroModel.fromJson(registro));
          } catch (error) {
            print(
              '⚠️ [MEMBROS DATASOURCE] Registro ignorado por dados inválidos '
              '(cadastro: ${registro['cadastro']}, nome: ${registro['nome']}): $error',
            );
          }
        }
        if (pagina.isEmpty) break;
        inicio += pagina.length;
      }

      _cache
        ..clear()
        ..addAll(membros);
      await _carregarCpfDoCadastro();
      _cacheUsuarioId = usuarioId;
      _cacheCarregado = true;
      print(
        '✅ [MEMBROS DATASOURCE] ${_cache.length} membros carregados do Supabase',
      );
    } catch (e) {
      print('❌ [MEMBROS DATASOURCE] Erro ao carregar: $e');
      throw ServerException('Erro ao carregar membros: $e');
    }
  }

  /// Garante que o cache está carregado antes de qualquer operação
  Future<void> _garantirCacheCarregado() async {
    if (_cacheCarregado) return;
    await _carregarCache();
  }

  Future<void> _carregarCpfDoCadastro() async {
    if (_cache.isEmpty) return;

    try {
      final response = await _supabaseService.client.from('cadastro').select();

      for (final registro in (response as List).cast<Map<String, dynamic>>()) {
        final cpf = (registro['CPF'] ?? registro['cpf'])?.toString() ?? '';
        final cpfLimpo = cpf.replaceAll(RegExp(r'[^\d]'), '');
        if (cpfLimpo.isEmpty) continue;

        final numero =
            (registro['numero_cadastro'] ??
                    registro['numeroCadastro'] ??
                    registro['CADASTRO'] ??
                    registro['cadastro'])
                ?.toString();

        if (numero == null || numero.trim().isEmpty) continue;

        final numeroNormalizado = normalizarNumeroCadastro(numero);
        final index = _cache.indexWhere(
          (membro) =>
              normalizarNumeroCadastro(membro.numeroCadastro) ==
              numeroNormalizado,
        );
        if (index == -1) continue;

        final membro = _cache[index];
        _cache[index] = MembroModel.fromEntity(membro.copyWith(cpf: cpfLimpo));
      }
    } catch (error) {
      print(
        '⚠️ [MEMBROS DATASOURCE] CPF não pôde ser associado ao cadastro: $error',
      );
    }
  }
}
