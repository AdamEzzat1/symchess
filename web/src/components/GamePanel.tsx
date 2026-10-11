import { useEffect, useState } from 'react';
import { formatClock } from '../geometry';
import type { ClientCommand, Color, GameState, Level, TimeMethod, Variant } from '../protocol';
import { LAYERS, type LayerId } from '../selectViz';
import { styleSpec } from './Overlays';
import { Icon, type IconName } from './icons';
import { PieceIcon } from './Pieces';

const CAPTURE_ORDER = ['q', 'r', 'b', 'n', 'p'];

/** Re-render on an interval while a clock is running. Display only. */
function useNow(active: boolean): number {
  const [now, setNow] = useState(() => performance.now());
  useEffect(() => {
    if (!active) return;
    const timer = setInterval(() => setNow(performance.now()), 100);
    return () => clearInterval(timer);
  }, [active]);
  return active ? now : performance.now();
}

interface PlayerBarProps {
  game: GameState;
  color: Color;
  receivedAt: number;
}

/** Names for the engine's levels. What a level does is decided by the engine. */
export const LEVELS: { id: Level; label: string; blurb: string }[] = [
  { id: 'novice', label: 'Novice', blurb: 'Looks a short way ahead and does not always find the best move. Never gives a piece away for nothing.' },
  { id: 'casual', label: 'Casual', blurb: 'Judges positions properly but looks only a few moves ahead, and sometimes settles for a move that is nearly as good.' },
  { id: 'club', label: 'Club', blurb: 'A steady opponent: punishes loose pieces, can miss long plans.' },
  { id: 'expert', label: 'Expert', blurb: 'Plays to win: searches as deep as its time allows.' },
];

export function PlayerBar({ game, color, receivedAt }: PlayerBarProps) {
  const { clocks, settings } = game;
  const running = clocks.running === color;
  const now = useNow(running);
  // The engine's snapshot is the truth; between snapshots we only subtract
  // locally elapsed time so the display keeps moving.
  const snapshot = color === 'white' ? clocks.whiteMs : clocks.blackMs;
  const elapsed = running ? now - receivedAt : 0;
  // Under a delay the main time waits until the delay is used up.
  const delayAtSnapshot = running ? (clocks.delayLeftMs ?? 0) : 0;
  const delayShown = Math.max(0, delayAtSnapshot - elapsed);
  const shown = snapshot - Math.max(0, elapsed - delayAtSnapshot);
  const low = shown < 10000;

  const isEngine = settings.mode === 'play' && settings.humanColor !== color;
  const side = color === 'white' ? 'White' : 'Black';
  const level = LEVELS.find((l) => l.id === settings.level);
  const name =
    settings.mode !== 'play' ? side : isEngine ? `SymChess${level ? ` · ${level.label}` : ''}` : 'You';
  const captured = [...game.captured[color]].sort(
    (a, b) => CAPTURE_ORDER.indexOf(a) - CAPTURE_ORDER.indexOf(b),
  );
  // Captured pieces belong to the other side, so draw them in its colour.
  const theirs = color === 'white' ? 'b' : 'w';
  const toMove = game.status === 'active' && game.turn === color;

  return (
    <div className={`player${toMove ? ' player-to-move' : ''}`}>
      <span className={`player-mark player-mark-${color}`} aria-hidden="true" />
      <span className="player-name">{name}</span>
      {settings.mode === 'play' && <span className="player-side">{side}</span>}
      {isEngine && game.engineThinking && <span className="thinking">thinking</span>}
      <span className="captured" aria-label={`Pieces captured by ${color}: ${captured.length}`}>
        {captured.map((p, i) => (
          <PieceIcon key={i} code={`${theirs}${p.toUpperCase()}`} size={17} />
        ))}
      </span>
      {clocks.enabled && delayShown > 0 && (
        <span className="clock-delay" title="The delay: the clock does not run until this is used up">
          wait {(delayShown / 1000).toFixed(1)}
        </span>
      )}
      {clocks.enabled && (
        <span
          className={`clock${running ? ' clock-running' : ''}${low ? ' clock-low' : ''}`}
          aria-label={`${side} has ${formatClock(shown)}${low ? ', low on time' : ''}`}
        >
          {/* Low time is marked with a sign as well as the colour. */}
          {low && <span className="clock-low-mark" aria-hidden="true">!</span>}
          {formatClock(shown)}
        </span>
      )}
    </div>
  );
}

/** Move history as running text: present, but not the centre of attention. */
export function MoveStrip({ game }: { game: GameState }) {
  if (game.history.length === 0) return <p className="moves moves-empty">No moves yet.</p>;
  return (
    <p className="moves" aria-label="Move history">
      {game.history.map((entry, index) => (
        <span key={entry.ply} className={index === game.history.length - 1 ? 'move move-last' : 'move'}>
          {index % 2 === 0 && <span className="move-number">{Math.floor(index / 2) + 1}.</span>}
          {entry.san}{' '}
        </span>
      ))}
    </p>
  );
}

const STATUS_TEXT: Record<string, string> = {
  checkmate: 'Checkmate',
  stalemate: 'Draw by stalemate',
  draw_repetition: 'Draw by threefold repetition',
  draw_50: 'Draw by the fifty-move rule',
  draw_material: 'Draw: insufficient material',
  timeout: 'Out of time',
  draw_timeout: 'Draw: out of time, but the other side could not mate',
  draw_agreement: 'Draw by agreement',
  resigned: 'Resignation',
};

/** Which game this is, when it is not the standard one. The number can be typed back in to play the same position. */
export function VariantNote({ game }: { game: GameState }) {
  if (game.settings.variant !== 'chess960') return null;
  const n = game.settings.startPosition;
  return (
    <p className="variant-note">
      Chess960{n !== null ? <> · position <strong>{n}</strong></> : ' · a position of your own'}
    </p>
  );
}

export function StatusBanner({ game }: { game: GameState }) {
  if (game.status === 'active') return null;
  const winner = game.winner ? `${game.winner === 'white' ? 'White' : 'Black'} wins` : null;
  return (
    <p className="banner" role="status">
      <strong>{STATUS_TEXT[game.status] ?? game.status}</strong>
      {winner && <span> · {winner}</span>}
    </p>
  );
}

const LAYER_ICON: Record<LayerId, IconName> = {
  best: 'arrow',
  pins: 'link',
  threats: 'target',
  defenses: 'shield',
  weak: 'grid',
  plans: 'plan',
  structure: 'files',
};

interface SwitchRowProps {
  icon: IconName;
  color?: string;
  label: string;
  hint?: string;
  count?: number;
  checked: boolean;
  onChange: () => void;
  tile?: boolean;
}

/** One labelled on/off switch. A real checkbox underneath, so it is keyboard- and screen-reader-operable. */
function SwitchRow({ icon, color, label, hint, count, checked, onChange, tile }: SwitchRowProps) {
  return (
    <label className={`switch-row${count === 0 ? ' switch-row-empty' : ''}`} title={hint}>
      <span className={tile ? 'switch-icon switch-icon-tile' : 'switch-icon'} style={color ? { color } : undefined}>
        <Icon name={icon} size={tile ? 19 : 17} />
      </span>
      <span className="switch-label">{label}</span>
      {count !== undefined && count > 0 && <span className="switch-count">{count}</span>}
      <input type="checkbox" className="switch-input" checked={checked} onChange={onChange} />
      <span className="switch" aria-hidden="true" />
    </label>
  );
}

interface LayerRailProps {
  enabled: ReadonlySet<LayerId>;
  counts: Record<LayerId, number>;
  onToggle: (id: LayerId) => void;
}

/** Which engine-supplied evidence is drawn on the board. Selects; never invents. */
export function LayerRail({ enabled, counts, onToggle }: LayerRailProps) {
  return (
    <section className="rail-section" aria-label="Analysis layers">
      <h2 className="rail-title">Analysis layers</h2>
      {LAYERS.map((layer) => (
        <SwitchRow
          key={layer.id}
          tile
          icon={LAYER_ICON[layer.id]}
          color={styleSpec(layer.swatch).color}
          label={layer.label}
          count={counts[layer.id]}
          checked={enabled.has(layer.id)}
          onChange={() => onToggle(layer.id)}
        />
      ))}
    </section>
  );
}

export interface DisplayOptions {
  coordinates: boolean;
  moveHints: boolean;
  attackArrows: boolean;
  subtleArrows: boolean;
}

export const DEFAULT_DISPLAY: DisplayOptions = {
  coordinates: true,
  moveHints: true,
  attackArrows: true,
  subtleArrows: true,
};

const DISPLAY_ROWS: { key: keyof DisplayOptions; label: string; icon: IconName; color?: string; hint: string }[] = [
  { key: 'coordinates', label: 'Coordinates', icon: 'coords', hint: 'File letters and rank numbers around the board' },
  { key: 'moveHints', label: 'Move hints', icon: 'bulb', hint: 'Dots on the squares the selected piece may move to' },
  {
    key: 'attackArrows',
    label: 'Attack arrows',
    icon: 'attack',
    color: '#ff6b5f',
    hint: 'When you click a square: arrows from the pieces attacking and defending it',
  },
  {
    key: 'subtleArrows',
    label: 'Subtle arrows',
    icon: 'subtle',
    color: '#4aa8ff',
    hint: 'Secondary arrows a fact carries: supporting pawns, defenders, plan routes',
  },
];

interface DisplayRailProps {
  options: DisplayOptions;
  onToggle: (key: keyof DisplayOptions) => void;
}

/** How things are drawn. None of these change what the engine reports. */
export function DisplayRail({ options, onToggle }: DisplayRailProps) {
  return (
    <section className="rail-section" aria-label="Display">
      <h2 className="rail-title">Display</h2>
      {DISPLAY_ROWS.map((row) => (
        <SwitchRow
          key={row.key}
          icon={row.icon}
          color={row.color}
          label={row.label}
          hint={row.hint}
          checked={options[row.key]}
          onChange={() => onToggle(row.key)}
        />
      ))}
    </section>
  );
}

interface TimePreset {
  label: string;
  baseMs: number;
  /** Added (or waited) per move. */
  stepMs: number;
}

const preset = (minutes: number, seconds: number): TimePreset => ({
  label: seconds === 0 ? `${minutes} min` : `${minutes} | ${seconds}`,
  baseMs: minutes * 60_000,
  stepMs: seconds * 1000,
});

/** The usual names for how long a game is. "3 | 2" is three minutes each plus two seconds a move. */
export const TIME_GROUPS: { kind: string; presets: TimePreset[] }[] = [
  { kind: 'Bullet', presets: [preset(1, 0), preset(2, 1)] },
  { kind: 'Blitz', presets: [preset(3, 0), preset(3, 2), preset(5, 0), preset(5, 3)] },
  { kind: 'Rapid', presets: [preset(10, 0), preset(10, 5), preset(15, 10)] },
  { kind: 'Classical', presets: [preset(30, 0), preset(30, 20)] },
];

const TIME_METHODS: { id: TimeMethod; label: string; hint: string }[] = [
  { id: 'increment', label: 'Added each move', hint: 'The seconds are added to your clock after every move.' },
  { id: 'delay', label: 'Delay', hint: 'Your clock waits that many seconds before it starts to run. Nothing is added.' },
  { id: 'bronstein', label: 'Bronstein', hint: 'Your clock runs at once; the time you used is given back after the move, up to that many seconds.' },
];

const presetKey = (p: TimePreset) => `${p.baseMs}:${p.stepMs}`;

/** What the clock picker holds: no clock, one of the presets (by key), or a clock of the user's own. */
export interface ClockChoice {
  choice: string;
  method: TimeMethod;
  minutes: number;
  seconds: number;
  /** Black's minutes when they differ from White's; null for the same. */
  blackMinutes: number | null;
}

/** The command that starts a game. A Chess960 number outside 0 to 959, or none, asks for any position. */
export function newGameCommand(
  humanColor: Color,
  mode: GameState['settings']['mode'],
  variant: Variant,
  startText: string,
): Extract<ClientCommand, { type: 'new_game' }> {
  if (variant !== 'chess960') return { type: 'new_game', humanColor, mode };
  const n = startText.trim() === '' ? NaN : Number(startText);
  const numbered = Number.isInteger(n) && n >= 0 && n <= 959;
  return { type: 'new_game', humanColor, mode, variant: 'chess960', ...(numbered ? { startPosition: n } : {}) };
}

/** The picker's starting state, read from the clock the engine reports. */
export function clockChoiceFrom(clocks: GameState['clocks']): ClockChoice {
  const base = clocks.whiteBaseMs ?? 300_000;
  const uneven = clocks.blackBaseMs !== null && clocks.blackBaseMs !== clocks.whiteBaseMs;
  const key = `${base}:${clocks.incrementMs}`;
  const known = TIME_GROUPS.some((g) => g.presets.some((p) => presetKey(p) === key));
  return {
    choice: !clocks.enabled ? 'none' : known && !uneven ? key : 'custom',
    method: clocks.method,
    minutes: Math.max(1, Math.round(base / 60_000)),
    seconds: Math.round(clocks.incrementMs / 1000),
    blackMinutes: uneven ? Math.max(1, Math.round((clocks.blackBaseMs ?? base) / 60_000)) : null,
  };
}

/** The command that asks the engine for the picked clock. The engine clamps what it will not allow. */
export function timeControlCommand(c: ClockChoice): Extract<ClientCommand, { type: 'set_time_control' }> {
  if (c.choice === 'none') return { type: 'set_time_control', baseMs: null };
  if (c.choice !== 'custom') {
    const [baseMs, stepMs] = c.choice.split(':').map(Number) as [number, number];
    return { type: 'set_time_control', baseMs, incrementMs: stepMs, method: stepMs > 0 ? c.method : 'increment' };
  }
  const baseMs = Math.max(1, c.minutes) * 60_000;
  const stepMs = Math.max(0, c.seconds) * 1000;
  return {
    type: 'set_time_control',
    baseMs,
    incrementMs: stepMs,
    method: stepMs > 0 ? c.method : 'increment',
    ...(c.blackMinutes !== null && c.blackMinutes * 60_000 !== baseMs ? { blackBaseMs: Math.max(1, c.blackMinutes) * 60_000 } : {}),
  };
}

/**
 * Presets the server allows, plus the engine's actual value, so the control
 * neither offers something the server will clamp nor misreports the setting.
 */
function withCurrent(presets: number[], current: number, max: number): number[] {
  const allowed = presets.filter((p) => p <= max);
  return allowed.includes(current) ? allowed : [...allowed, current].sort((a, b) => a - b);
}

interface ControlsProps {
  game: GameState;
  disabled: boolean;
  onFlip: () => void;
  send: (command: ClientCommand) => void;
  maxDepth: number;
  maxMoveTimeMs: number;
}

type OpponentProps = Pick<ControlsProps, 'game' | 'disabled' | 'send' | 'maxDepth' | 'maxMoveTimeMs'>;

/** Who you are playing: the engine's level, in plain sight. It takes effect from the engine's next move. */
interface ResetProps {
  game: GameState;
  disabled: boolean;
  send: (command: ClientCommand) => void;
}

/**
 * Start the game again from the first move, with the same side, level and
 * mode. Once moves have been played it asks for a second click, so a stray
 * one does not throw a game away.
 */
export function ResetGame({ game, disabled, send }: ResetProps) {
  const [armed, setArmed] = useState(false);
  useEffect(() => {
    if (!armed) return;
    const timer = window.setTimeout(() => setArmed(false), 3000);
    return () => window.clearTimeout(timer);
  }, [armed]);
  const started = game.history.length > 0;
  const reset = () => {
    if (started && !armed) {
      setArmed(true);
      return;
    }
    setArmed(false);
    // The same game again: in Chess960 that is the same start position, not a fresh deal.
    send({
      type: 'new_game',
      humanColor: game.settings.humanColor,
      mode: game.settings.mode,
      ...(game.settings.variant === 'chess960'
        ? { variant: 'chess960' as const, ...(game.settings.startPosition !== null ? { startPosition: game.settings.startPosition } : {}) }
        : {}),
    });
  };
  return (
    <section className="rail-section" aria-label="Reset the game">
      <button type="button" className={`btn reset-game${armed ? ' reset-game-armed' : ''}`} onClick={reset} disabled={disabled}>
        {armed ? 'Click again to reset' : 'Reset game'}
      </button>
    </section>
  );
}

export function OpponentRail({ game, disabled, send, maxDepth, maxMoveTimeMs }: OpponentProps) {
  const { settings } = game;
  const current = settings.level ?? 'club';
  return (
    <section className="rail-section" aria-label="Opponent">
      <h2 className="rail-title">Opponent</h2>
      <div className="mode-switch mode-switch-4" role="group" aria-label="Opponent level">
        {LEVELS.map((l) => (
          <button
            key={l.id}
            type="button"
            className={`btn-toggle${current === l.id ? ' btn-toggle-on' : ''}`}
            aria-pressed={current === l.id}
            title={l.blurb}
            disabled={disabled}
            onClick={() => send({ type: 'set_level', level: l.id })}
          >
            {l.label}
          </button>
        ))}
      </div>
      <p className="field-hint">{LEVELS.find((l) => l.id === current)?.blurb}</p>
      {/* What the level comes to on this server, in the engine's own numbers. */}
      <p className="field-hint">
        Here it searches to depth {settings.depth} or for {(settings.moveTimeMs / 1000).toFixed(1)} s a move, whichever
        comes first.
        {maxDepth < 30 && ` This server stops every level at depth ${maxDepth} and ${(maxMoveTimeMs / 1000).toFixed(0)} s, so Expert plays much like Club here.`}
      </p>
    </section>
  );
}

export function Controls({ game, disabled, onFlip, send, maxDepth, maxMoveTimeMs }: ControlsProps) {
  const { settings, clocks } = game;
  const [side, setSide] = useState<Color>(settings.humanColor);
  const [clock, setClock] = useState<ClockChoice>(() => clockChoiceFrom(clocks));
  const stepped = clock.choice === 'custom' ? clock.seconds > 0 : clock.choice !== 'none' && !clock.choice.endsWith(':0');
  const number = (text: string, low: number, high: number) => Math.min(high, Math.max(low, Math.round(Number(text) || 0)));
  const local = settings.mode === 'local';

  const [variant, setVariant] = useState<Variant>(settings.variant);
  // Blank means "deal me any of the 960".
  const [startText, setStartText] = useState('');

  const newGame = () => {
    send(timeControlCommand(clock));
    send(newGameCommand(side, settings.mode, variant, startText));
  };

  return (
    <details className="rail-section game-controls" open>
      <summary className="rail-title">Game</summary>
      <div className="controls">
      <button type="button" className="btn btn-primary" onClick={newGame} disabled={disabled}>
        New game
      </button>
      {settings.mode === 'play' && (
        <label className="field">
          <span>Play as</span>
          <select value={side} onChange={(e) => setSide(e.target.value as Color)} disabled={disabled}>
            <option value="white">White</option>
            <option value="black">Black</option>
          </select>
        </label>
      )}
      <label className="field">
        <span>Starting position</span>
        <select value={variant} onChange={(e) => setVariant(e.target.value as Variant)} disabled={disabled}>
          <option value="standard">Standard</option>
          <option value="chess960">Chess960</option>
        </select>
      </label>
      {variant === 'chess960' && (
        <>
          <label className="field">
            <span>Position number</span>
            <input
              type="number"
              min={0}
              max={959}
              placeholder="any"
              value={startText}
              onChange={(e) => setStartText(e.target.value)}
              disabled={disabled}
            />
          </label>
          <p className="field-hint">
            The pieces behind the pawns are shuffled, one of 960 ways (0 to 959; leave blank for any). To castle, click
            your king and then the rook: they finish where they would in the standard game.
          </p>
        </>
      )}
      <label className="field">
        <span>Clock</span>
        <select value={clock.choice} onChange={(e) => setClock({ ...clock, choice: e.target.value })} disabled={disabled}>
          <option value="none">No clock</option>
          {TIME_GROUPS.map((group) => (
            <optgroup key={group.kind} label={group.kind}>
              {group.presets.map((p) => (
                <option key={presetKey(p)} value={presetKey(p)}>
                  {p.label}
                </option>
              ))}
            </optgroup>
          ))}
          <option value="custom">Your own…</option>
        </select>
      </label>
      {clock.choice === 'custom' && (
        <>
          <label className="field">
            <span>Minutes each</span>
            <input
              type="number"
              min={1}
              max={180}
              value={clock.minutes}
              onChange={(e) => setClock({ ...clock, minutes: number(e.target.value, 1, 180) })}
              disabled={disabled}
            />
          </label>
          <label className="field">
            <span>Seconds a move</span>
            <input
              type="number"
              min={0}
              max={180}
              value={clock.seconds}
              onChange={(e) => setClock({ ...clock, seconds: number(e.target.value, 0, 180) })}
              disabled={disabled}
            />
          </label>
          <label className="field">
            <span>Black's minutes</span>
            <input
              type="number"
              min={1}
              max={180}
              placeholder="same"
              value={clock.blackMinutes ?? ''}
              onChange={(e) => setClock({ ...clock, blackMinutes: e.target.value === '' ? null : number(e.target.value, 1, 180) })}
              disabled={disabled}
            />
          </label>
        </>
      )}
      {stepped && (
        <>
          <label className="field">
            <span>Those seconds are</span>
            <select value={clock.method} onChange={(e) => setClock({ ...clock, method: e.target.value as TimeMethod })} disabled={disabled}>
              {TIME_METHODS.map((m) => (
                <option key={m.id} value={m.id}>
                  {m.label}
                </option>
              ))}
            </select>
          </label>
          <p className="field-hint">{TIME_METHODS.find((m) => m.id === clock.method)?.hint}</p>
        </>
      )}
      <p className="field-hint">The clock takes effect when you start a new game.</p>
      <label className="field">
        <span>Depth</span>
        <select
          value={settings.depth}
          onChange={(e) => send({ type: 'set_engine_depth', depth: Number(e.target.value) })}
          disabled={disabled}
        >
          {withCurrent([2, 3, 4, 5, 6, 7, 8, 10, 12], settings.depth, maxDepth).map((d) => (
            <option key={d} value={d}>
              {d} plies
            </option>
          ))}
        </select>
      </label>
      <label className="field">
        <span>Time per move</span>
        <select
          value={settings.moveTimeMs}
          onChange={(e) => send({ type: 'set_engine_depth', moveTimeMs: Number(e.target.value) })}
          disabled={disabled}
        >
          {withCurrent([500, 1000, 3000, 5000, 10000], settings.moveTimeMs, maxMoveTimeMs).map((ms) => (
            <option key={ms} value={ms}>
              {ms / 1000} s
            </option>
          ))}
        </select>
      </label>
      <div className="control-actions">
        <button
          type="button"
          className="btn"
          onClick={() => send({ type: 'undo_move' })}
          disabled={disabled || game.history.length === 0 || (clocks.enabled && settings.mode === 'play')}
          title={clocks.enabled && settings.mode === 'play' ? 'Moves stand in a timed game against the engine' : undefined}
        >
          Take back
        </button>
        <button type="button" className="btn" onClick={onFlip}>
          Flip
        </button>
        <button
          type="button"
          className="btn"
          onClick={() => send(local ? { type: 'resign', side: game.turn } : { type: 'resign' })}
          disabled={disabled || game.status !== 'active' || settings.mode === 'analysis'}
        >
          {local ? `${game.turn === 'white' ? 'White' : 'Black'} resigns` : 'Resign'}
        </button>
        {local && (
          <button type="button" className="btn" onClick={() => send({ type: 'agree_draw' })} disabled={disabled || game.status !== 'active'}>
            Agree a draw
          </button>
        )}
      </div>
      </div>
    </details>
  );
}
