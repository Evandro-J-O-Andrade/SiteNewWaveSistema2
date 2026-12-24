import { afterEach, describe, expect, it, vi } from 'vitest';

import { getSupabaseEnvironment } from './env';

describe('getSupabaseEnvironment', () => {
  afterEach(() => {
    vi.unstubAllEnvs();
  });

  it('retorna URL e chave quando válidas', () => {
    vi.stubEnv('NEXT_PUBLIC_SUPABASE_URL', 'https://example.supabase.co');
    vi.stubEnv('NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY', 'publishable_key');

    expect(getSupabaseEnvironment()).toEqual({
      url: 'https://example.supabase.co',
      publishableKey: 'publishable_key',
    });
  });

  it('lança erro quando as variáveis são inválidas', () => {
    vi.stubEnv('NEXT_PUBLIC_SUPABASE_URL', '');
    vi.stubEnv('NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY', '');

    expect(() => getSupabaseEnvironment()).toThrow(
      /Variáveis de ambiente inválidas/,
    );
  });
});
