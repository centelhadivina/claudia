import '../../../core/services/supabase_service.dart';
import '../domain/entities/escala.dart';

class EscalaSupabase {
  EscalaSupabase(this._supabase);

  final SupabaseService _supabase;

  Future<List<Escala>> listar() async {
    final response = await _supabase.client
        .from('escalas_eventos')
        .select()
        .order('data', ascending: false)
        .order('horario');
    return (response as List)
        .map((item) => Escala.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Escala> criar(Escala escala) async {
    final response = await _supabase.client
        .from('escalas_eventos')
        .insert(escala.toJson())
        .select()
        .single();
    return Escala.fromJson(Map<String, dynamic>.from(response));
  }

  Future<Escala> atualizar(Escala escala) async {
    final id = escala.id;
    if (id == null || id.isEmpty) {
      throw ArgumentError('A escala precisa de um ID para ser atualizada.');
    }
    final response = await _supabase.client
        .from('escalas_eventos')
        .update(escala.toJson())
        .eq('id', id)
        .select()
        .single();
    return Escala.fromJson(Map<String, dynamic>.from(response));
  }
}
