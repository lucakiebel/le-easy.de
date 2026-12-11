/**
 * Local state in the browser (localStorage). There are no accounts and no server.
 * Every access is guarded, because localStorage can be missing or throw (private mode, blocked data).
 */

export type Env = 'browser' | 'pi' | 'own';

/** Display names (German UI text) for each environment. */
export const ENV_LABELS: Record<Env, string> = {
  browser: 'Browser-Linux',
  pi: 'Raspberry Pi',
  own: 'Eigenes Linux',
};

export interface QuizResult {
  correct: number;
  total: number;
  date: string; // ISO timestamp
}

export interface UnitProgress {
  visited?: string; // ISO timestamp
  done?: boolean;
  quiz?: QuizResult;
}

export interface State {
  version: 1;
  env: Env;
  units: Record<string, UnitProgress>;
}

const STORAGE_KEY = 'le-easy:v1';

const emptyState = (): State => ({ version: 1, env: 'browser', units: {} });

function read(): State {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return emptyState();
    return normalize(JSON.parse(raw)) ?? emptyState();
  } catch {
    return emptyState();
  }
}

function write(state: State): void {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    /* without storage the site keeps working, just without memory */
  }
}

/** Validates stored or imported data and drops everything that does not fit. */
export function normalize(data: unknown): State | null {
  if (!data || typeof data !== 'object') return null;
  const input = data as Record<string, unknown>;
  const env: Env = input.env === 'pi' || input.env === 'own' || input.env === 'browser' ? input.env : 'browser';
  const out: State = { version: 1, env, units: {} };
  const units = input.units;
  if (units && typeof units === 'object') {
    for (const [id, raw] of Object.entries(units as Record<string, unknown>)) {
      if (!/^[a-z0-9-]{1,60}$/.test(id) || !raw || typeof raw !== 'object') continue;
      const u = raw as Record<string, unknown>;
      const progress: UnitProgress = {};
      if (typeof u.visited === 'string') progress.visited = u.visited.slice(0, 40);
      if (u.done === true) progress.done = true;
      const q = u.quiz as Record<string, unknown> | undefined;
      if (
        q &&
        Number.isInteger(q.correct) &&
        Number.isInteger(q.total) &&
        (q.total as number) > 0 &&
        typeof q.date === 'string'
      ) {
        progress.quiz = { correct: q.correct as number, total: q.total as number, date: q.date.slice(0, 40) };
      }
      out.units[id] = progress;
    }
  }
  return out;
}

export const getState = (): State => read();

/** Applies a change, persists it and notifies listeners via the `le:state` event. */
export function update(change: (state: State) => void): State {
  const state = read();
  change(state);
  write(state);
  window.dispatchEvent(new CustomEvent('le:state'));
  return state;
}

export function getEnv(): Env {
  return read().env;
}

export function applyEnv(env: Env = getEnv()): void {
  document.documentElement.dataset.env = env;
}

export function setEnv(env: Env): void {
  update((s) => {
    s.env = env;
  });
  applyEnv(env);
}

export function markVisited(unitId: string): void {
  update((s) => {
    const unit = (s.units[unitId] ??= {});
    unit.visited ??= new Date().toISOString();
  });
}

export function setDone(unitId: string, done: boolean): void {
  update((s) => {
    const unit = (s.units[unitId] ??= {});
    if (done) unit.done = true;
    else delete unit.done;
  });
}

/** Keeps the best result per unit. */
export function saveQuiz(unitId: string, correct: number, total: number): void {
  update((s) => {
    const unit = (s.units[unitId] ??= {});
    const previous = unit.quiz;
    if (!previous || correct / total >= previous.correct / previous.total) {
      unit.quiz = { correct, total, date: new Date().toISOString() };
    }
  });
}

export function replaceState(next: State): void {
  write(next);
  window.dispatchEvent(new CustomEvent('le:state'));
  applyEnv(next.env);
}

export function resetProgress(): void {
  update((s) => {
    s.units = {};
  });
}
