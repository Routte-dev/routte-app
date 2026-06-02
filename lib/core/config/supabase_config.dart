class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hykhcatdsydtdhtgwrrb.supabase.co',
  );
  static const anonKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_BQ8-Q8MtMbZuQjTcwgKsaA_m9augZ5-',
  );
  static const redirectUrl = 'routte://login-callback';
}
