import { describe, expect, it } from 'vitest';
import { TIME_GROUPS, clockChoiceFrom, timeControlCommand, type ClockChoice } from './components/GamePanel';
import type { GameState } from './protocol';

const clocks = (over: Partial<GameState['clocks']>): GameState['clocks'] => ({
  enabled: true,
  whiteMs: 0,
  blackMs: 0,
  incrementMs: 0,
  method: 'increment',
  whiteBaseMs: 300_000,
  blackBaseMs: 300_000,
  delayLeftMs: null,
  running: null,
  ...over,
});
const choice = (over: Partial<ClockChoice>): ClockChoice => ({ choice: 'none', method: 'increment', minutes: 5, seconds: 0, blackMinutes: null, ...over });

describe('the clock picker', () => {
  it('offers bullet, blitz, rapid and classical', () => {
    expect(TIME_GROUPS.map((g) => g.kind)).toEqual(['Bullet', 'Blitz', 'Rapid', 'Classical']);
    expect(TIME_GROUPS.flatMap((g) => g.presets.map((p) => p.label))).toContain('3 | 2');
  });

  it('asks for no clock, a preset, or a clock of your own', () => {
    expect(timeControlCommand(choice({}))).toEqual({ type: 'set_time_control', baseMs: null });
    expect(timeControlCommand(choice({ choice: '180000:2000', method: 'delay' }))).toEqual({
      type: 'set_time_control', baseMs: 180_000, incrementMs: 2000, method: 'delay',
    });
    expect(timeControlCommand(choice({ choice: 'custom', minutes: 7, seconds: 3, method: 'bronstein', blackMinutes: 4 }))).toEqual({
      type: 'set_time_control', baseMs: 420_000, incrementMs: 3000, method: 'bronstein', blackBaseMs: 240_000,
    });
  });

  it('does not name a method when there are no seconds for it to apply to', () => {
    expect(timeControlCommand(choice({ choice: '300000:0', method: 'delay' })).method).toBe('increment');
    expect(timeControlCommand(choice({ choice: 'custom', seconds: 0, method: 'bronstein' })).method).toBe('increment');
  });

  it('leaves out Black\'s time when it is the same as White\'s', () => {
    expect(timeControlCommand(choice({ choice: 'custom', minutes: 5, blackMinutes: 5 }))).not.toHaveProperty('blackBaseMs');
  });

  it('starts from the clock the engine reports', () => {
    expect(clockChoiceFrom(clocks({ enabled: false, whiteBaseMs: null, blackBaseMs: null })).choice).toBe('none');
    expect(clockChoiceFrom(clocks({ whiteBaseMs: 180_000, blackBaseMs: 180_000, incrementMs: 2000, method: 'delay' }))).toMatchObject({
      choice: '180000:2000', method: 'delay',
    });
    // A clock that is not one of the presets, or is uneven, is shown as the user's own.
    expect(clockChoiceFrom(clocks({ whiteBaseMs: 420_000, blackBaseMs: 420_000 }))).toMatchObject({ choice: 'custom', minutes: 7 });
    expect(clockChoiceFrom(clocks({ whiteBaseMs: 300_000, blackBaseMs: 120_000 }))).toMatchObject({ choice: 'custom', blackMinutes: 2 });
  });
});

import { newGameCommand } from './components/GamePanel';
import { activateSquare, resolveMove, targetsFrom } from './moveInput';
import type { LegalMove } from './protocol';

describe('starting a game', () => {
  it('asks for the standard game by saying nothing about the variant', () => {
    expect(newGameCommand('black', 'play', 'standard', '12')).toEqual({ type: 'new_game', humanColor: 'black', mode: 'play' });
  });
  it('asks for a numbered Chess960 position, or any when the number is blank or out of range', () => {
    expect(newGameCommand('white', 'local', 'chess960', '518')).toEqual({
      type: 'new_game', humanColor: 'white', mode: 'local', variant: 'chess960', startPosition: 518,
    });
    expect(newGameCommand('white', 'play', 'chess960', '0')).toMatchObject({ startPosition: 0 });
    for (const text of ['', '  ', '960', '-1', '3.5', 'abc']) {
      expect(newGameCommand('white', 'play', 'chess960', text)).toEqual({ type: 'new_game', humanColor: 'white', mode: 'play', variant: 'chess960' });
    }
  });
});

describe('castling in Chess960', () => {
  // King on f1, rook on h1: the engine offers the castle as king-then-rook, and g1 as an ordinary king step.
  const move = (uci: string, from: string, to: string, castle: LegalMove['castle'] = null): LegalMove => ({
    uci, san: uci, from, to, promotion: null, capture: false, castle,
  });
  const legal = [
    move('f1g1', 'f1', 'g1'),
    move('f1h1', 'f1', 'h1', { kingFrom: 'f1', kingTo: 'g1', rookFrom: 'h1', rookTo: 'f1' }),
    move('h1h2', 'h1', 'h2'),
  ];
  it('is made by choosing the king and then its rook', () => {
    expect(resolveMove(legal, 'f1', 'h1')).toEqual({ kind: 'move', uci: 'f1h1' });
    expect(activateSquare(legal, 'f1', 'h1')).toEqual({ kind: 'move', uci: 'f1h1' });
  });
  it('is not confused with the king stepping to the square it would land on', () => {
    expect(resolveMove(legal, 'f1', 'g1')).toEqual({ kind: 'move', uci: 'f1g1' });
  });
  it('shows the rook as one of the king\'s targets, and still lets the rook be chosen on its own', () => {
    expect(targetsFrom(legal, 'f1').map((m) => m.to)).toEqual(['g1', 'h1']);
    expect(activateSquare(legal, null, 'h1')).toEqual({ kind: 'select', square: 'h1' });
  });
});
