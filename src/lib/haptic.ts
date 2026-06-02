/**
 * Tiny haptic helper for key actions. Safe on desktop (no-op).
 * Usage: haptic('light') on togglePick / complete stop / build.
 */
type Strength = 'light' | 'medium' | 'heavy' | 'success';

const PATTERNS: Record<Strength, number | number[]> = {
  light: 8,
  medium: 16,
  heavy: 32,
  success: [10, 40, 12],
};

export function haptic(strength: Strength = 'light') {
  if (typeof navigator === 'undefined' || !('vibrate' in navigator)) return;
  try {
    navigator.vibrate(PATTERNS[strength]);
  } catch {
    /* noop */
  }
}
