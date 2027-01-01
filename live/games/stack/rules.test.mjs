import assert from 'node:assert/strict';
import test from 'node:test';
import { crossingTime, drop, movingX, newTower, score, top } from './rules.mjs';

const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} is not ${b}`);

test('a near-perfect drop snaps and keeps its width', () => {
  const { result, tower } = drop(newTower(), 0.02);
  assert.equal(result, 'perfect');
  assert.deepEqual(top(tower), { x: 0, width: 1 });
});

test('the overhang is trimmed off on either side', () => {
  const right = drop(newTower(), 0.25);
  near(top(right.tower).width, 0.75);
  near(top(right.tower).x, 0.125);
  near(right.cut.x - right.cut.width / 2, 0.5);
  const left = drop(newTower(), -0.4);
  near(left.cut.x + left.cut.width / 2, -0.5);
});

test('missing the tower does not score', () => {
  const { result, tower } = drop(newTower(), 1.1);
  assert.equal(result, 'missed');
  assert.equal(score(tower), 0);
});

test('five perfect drops widen the slab, up to its first width', () => {
  let { tower } = drop(newTower(), 0.5);
  for (let i = 0; i < 5; i++) tower = drop(tower, top(tower).x).tower;
  near(top(tower).width, 0.58);
  for (let i = 0; i < 60; i++) tower = drop(tower, top(tower).x).tower;
  near(top(tower).width, 1);
  near(crossingTime(score(tower)), 0.75);
});

test('slabs come from alternating sides', () => {
  near(movingX(0, 0), -1.25);
  near(movingX(0, crossingTime(0)), 1.25);
  near(movingX(1, 0), 1.25);
});
