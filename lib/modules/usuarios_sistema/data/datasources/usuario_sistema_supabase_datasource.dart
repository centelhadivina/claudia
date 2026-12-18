import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/usuario_sistema_model.dart';
import 'usuario_sistema_datasource.dart';

/// Datasource de usuários do sistema conectado ao Supabase
class UsuarioSistemaSupabaseDatasource implements UsuarioSistemaDatasource {
  final SupabaseService _supabaseService;
  static const Duration _timeoutDuration = Duration(seconds: 30);

  UsuarioSistemaSupabaseDatasource(this._supabaseService);

  @override
  Future<void> adicionar(UsuarioSistemaModel usuario) async {
    try {
      final accessToken =
          _supabaseService.client.auth.currentSession?.accessToken;
      if (accessToken == null) {
        throw ServerException(
          'É necessário estar autenticado para criar um usuário.',
        );
      }

      final response = await _supabaseService.client.functions
          .invoke(
            'create-system-user',
            body: usuario.toCreateUserPayload(),
            headers: {'Authorization': 'Bearer $accessToken'},
          )
          .timeout(_timeoutDuration);

      if (response.status < 200 || response.status >= 300) {
        throw ServerException(
          'A criação do usuário e da conta de autenticação falhou.',
        );
      }
    } on TimeoutException {
      throw ServerException('Timeout ao adicionar usuário. Tente novamente.');
    } catch (error) {
      if (error is ServerException) rethrow;
      throw ServerException(
        'Erro ao criar usuário e conta de autenticação: $error',
      );
    }
  }

  @override
  Future<void> atualizar(UsuarioSistemaModel usuario) async {
    try {
      final data = usuario.toJson();
      data.remove('id');
      data.remove('created_at'); // Não atualizar data de criação
      data.remove('updated_at'); // Atualiza via trigger do banco

      if (data['numero_cadastro'] == null || data['numero_cadastro'] == '') {
        data.remove('numero_cadastro');
      }

      if (data['senha_hash'] == null || data['senha_hash'] == '') {
        data.remove('senha_hash');
      }

      data.removeWhere(
        (key, value) => key.contains(RegExp(r'[A-Z]')) || value == null,
      );

      await _supabaseService.client
          .from('usuarios_sistema')
          .update(data)
          .eq('id', usuario.id)
          .timeout(_timeoutDuration);
    } on TimeoutException {
      throw ServerException('Timeout ao atualizar usuário. Tente novamente.');
    } on PostgrestException catch (error) {
      if (error.code == '23505') {
        throw ServerException('Email já cadastrado');
      }
      throw ServerException('Erro ao atualizar usuário: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }

  @override
  Future<UsuarioSistemaModel?> getPorCadastro(String numeroCadastro) async {
    try {
      final response = await _supabaseService.client
          .from('usuarios_sistema')
          .select()
          .eq('numero_cadastro', numeroCadastro)
          .maybeSingle()
          .timeout(_timeoutDuration);

      if (response == null) return null;
      return UsuarioSistemaModel.fromJson(response);
    } on TimeoutException {
      throw ServerException('Timeout ao buscar usuário. Tente novamente.');
    } on PostgrestException catch (error) {
      throw ServerException('Erro ao buscar usuário: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }

  @override
  Future<UsuarioSistemaModel?> getPorEmail(String email) async {
    try {
      final response = await _supabaseService.client
          .from('usuarios_sistema')
          .select()
          .eq('email', email)
          .maybeSingle()
          .timeout(_timeoutDuration);

      if (response == null) return null;
      return UsuarioSistemaModel.fromJson(response);
    } on TimeoutException {
      throw ServerException('Timeout ao buscar usuário. Tente novamente.');
    } on PostgrestException catch (error) {
      throw ServerException('Erro ao buscar usuário: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }

  @override
  Future<UsuarioSistemaModel?> getPorEmailOuUsername(
    String emailOuUsername,
  ) async {
    try {
      final response = await _supabaseService.client
          .from('usuarios_sistema')
          .select()
          .or('email.eq.$emailOuUsername,username.eq.$emailOuUsername')
          .maybeSingle()
          .timeout(_timeoutDuration);

      if (response == null) return null;
      return UsuarioSistemaModel.fromJson(response);
    } on TimeoutException {
      throw ServerException('Timeout ao buscar usuário. Tente novamente.');
    } on PostgrestException catch (error) {
      throw ServerException('Erro ao buscar usuário: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }

  @override
  Future<UsuarioSistemaModel?> getPorId(String id) async {
    try {
      final response = await _supabaseService.client
          .from('usuarios_sistema')
          .select()
          .eq('id', id)
          .maybeSingle()
          .timeout(_timeoutDuration);

      if (response == null) return null;
      return UsuarioSistemaModel.fromJson(response);
    } on TimeoutException {
      throw ServerException('Timeout ao buscar usuário. Tente novamente.');
    } on PostgrestException catch (error) {
      throw ServerException('Erro ao buscar usuário: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }

  @override
  Future<UsuarioSistemaModel?> getPorUsername(String username) async {
    try {
      final response = await _supabaseService.client
          .from('usuarios_sistema')
          .select()
          .eq('username', username)
          .maybeSingle()
          .timeout(_timeoutDuration);

      if (response == null) return null;
      return UsuarioSistemaModel.fromJson(response);
    } on TimeoutException {
      throw ServerException('Timeout ao buscar usuário. Tente novamente.');
    } on PostgrestException catch (error) {
      throw ServerException('Erro ao buscar usuário: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }

  @override
  Future<List<UsuarioSistemaModel>> getTodos() async {
    try {
      final response = await _supabaseService.client
          .from('usuarios_sistema')
          .select()
          .order('nome', ascending: true)
          .timeout(_timeoutDuration);

      return (response as List)
          .map((json) => UsuarioSistemaModel.fromJson(json))
          .toList();
    } on TimeoutException {
      throw ServerException('Timeout ao buscar usuários. Tente novamente.');
    } on PostgrestException catch (error) {
      throw ServerException('Erro ao buscar usuários: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }

  @override
  Future<void> remover(String id) async {
    try {
      await _supabaseService.client
          .from('usuarios_sistema')
          .delete()
          .eq('id', id)
          .timeout(_timeoutDuration);
    } on TimeoutException {
      throw ServerException('Timeout ao remover usuário. Tente novamente.');
    } on PostgrestException catch (error) {
      throw ServerException('Erro ao remover usuário: ${error.message}');
    } catch (error) {
      throw ServerException('Erro inesperado: $error');
    }
  }
}
