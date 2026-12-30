import assert from 'node:assert/strict';
import { once } from 'node:events';
import { after, before, test } from 'node:test';
import server from '../netlify/server/index.mjs';

let base;
before(async () => {
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  base = `http://127.0.0.1:${server.address().port}`;
});
after(() => server.close());

test('GET /api/link returns the exact HTTPS link as JSON without redirect or caching', async () => {
  const response = await fetch(base + '/api/link', { redirect: 'error' });
  assert.equal(response.status, 200);
  assert.match(response.headers.get('content-type'), /^application\/json/);
  assert.equal(response.headers.get('cache-control'), 'no-store');
  assert.deepEqual(await response.json(), { url: 'https://trsjsr.com/48347fFy' });
});

test('health identifies the server to the simulator and Forecast Server settings', async () => {
  const response = await fetch(base + '/api/v1/health');
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { service: 'tideglass', version: 1 });
});

test('unknown paths and unsupported methods cannot return a link', async () => {
  const response = await fetch(base + '/api/link', { method: 'POST' });
  assert.equal(response.status, 405);
  assert.equal(response.headers.get('allow'), 'GET');
  assert.equal((await fetch(base + '/other')).status, 404);
});

function forecast(body) {
  return fetch(base + '/api/v1/forecast', {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body
  });
}

test('forecast returns the initial day and one row per simulated day', async () => {
  const baseline = {
    conditions: { temperature: 19, rainfall: 80, fertility: 60, shelter: 30 },
    species: [{ kind: 'plant', lifespanDays: 5, reproductionRate: 0, foodDemand: 1,
      diet: [], cohorts: [10, 10, 10, 10, 10] }]
  };
  const response = await forecast(JSON.stringify({ days: 2, baseline, trial: baseline }));
  assert.equal(response.status, 200);
  const expected = [[50], [40], [30]];
  assert.deepEqual(await response.json(), { baseline: expected, trial: expected });
});

test('forecast rejects malformed and oversized requests', async () => {
  assert.equal((await forecast('{')).status, 400);
  assert.equal((await forecast(' '.repeat(4 * 1024 * 1024 + 1))).status, 413);
});
