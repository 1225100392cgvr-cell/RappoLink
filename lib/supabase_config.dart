/// Datos de conexión del proyecto de Supabase.
///
/// Se obtienen en Supabase → Project Settings → API (o "Connect"):
///   * url:     Project URL  (https://xxxxx.supabase.co)
///   * anonKey: anon / publishable key
/// Mientras queden en 'PENDIENTE', la app funciona en modo sin conexión con
/// los datos de demostración.
class SupabaseConfig {
  static const url = 'https://uwsnhrihhohrqsaygdpb.supabase.co';
  static const anonKey = 'sb_publishable_TV1-tmRVMhioBrK7oAiIKA_hi-9Qqeq';

  static bool get configurado =>
      !url.contains('PENDIENTE') && !anonKey.contains('PENDIENTE');
}
