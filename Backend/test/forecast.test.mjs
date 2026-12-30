import assert from 'node:assert/strict';
import test from 'node:test';
import { calculateForecast } from '../lib/forecast.mjs';

function snapshot(rainfall = 70) {
  return {
    conditions: { temperature: 21, rainfall, fertility: 55, shelter: 30 },
    species: [
      { kind: 'plant', lifespanDays: 5, reproductionRate: 0.3, foodDemand: 0.8, diet: [], cohorts: [20, 20, 20, 20, 20] },
      { kind: 'insect', lifespanDays: 7, reproductionRate: 0.22, foodDemand: 2, diet: [0], cohorts: [15, 15, 15] },
      { kind: 'animal', lifespanDays: 9, reproductionRate: 0.12, foodDemand: 3, diet: [0, 1], cohorts: [20, 10] }
    ]
  };
}

test('matches TideglassSimulation.swift for competing consumers, drought and extinction', () => {
  const request = { days: 8, baseline: snapshot(), trial: snapshot(12) };
  const original = structuredClone(request);
  assert.deepEqual(calculateForecast(request), {
    baseline: [[100, 45, 30], [64, 43, 32], [28, 37, 34], [11, 19, 33], [4, 8, 28],
      [2, 3, 23], [1, 1, 18], [0, 0, 14], [0, 0, 8]],
    trial: [[100, 45, 30], [46, 43, 32], [12, 32, 33], [3, 13, 30], [1, 5, 24],
      [0, 1, 19], [0, 0, 15], [0, 0, 11], [0, 0, 6]]
  });
  assert.deepEqual(request, original);
});

test('includes day zero and ages out cohorts after a lifespan edit', () => {
  const trial = snapshot();
  trial.species[0].cohorts = [0, 0, 0, 0, 2.5, 1];
  trial.species[1].cohorts = [];
  trial.species[2].cohorts = [];
  const result = calculateForecast({ days: 366, baseline: snapshot(), trial });
  assert.equal(result.trial.length, 367);
  assert.deepEqual(result.trial[0], [4, 0, 0]);
  assert.deepEqual(result.trial[1], [0, 0, 0]);
  assert.deepEqual(result.trial.at(-1), [0, 0, 0]);
});

test('separates malformed input from requests exceeding server limits', () => {
  const run = (days, trial = snapshot()) => calculateForecast({ days, baseline: snapshot(), trial });
  assert.throws(() => run(0), TypeError);
  assert.throws(() => run(367), RangeError);
  const trial = snapshot();
  trial.species[2].diet = [0, 0];
  assert.throws(() => run(2, trial), TypeError);
  trial.species[2].diet = [2];
  assert.throws(() => run(2, trial), TypeError);
  trial.species[2].diet = [0];
  trial.species[2].cohorts = [-1];
  assert.throws(() => run(2, trial), TypeError);
  trial.species[2].cohorts = [25_001];
  assert.throws(() => run(2, trial), RangeError);
  trial.species = Array(129).fill(trial.species[0]);
  assert.throws(() => run(2, trial), RangeError);
});
