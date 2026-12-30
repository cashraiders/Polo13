import { createServer } from 'node:http';
import { calculateForecast } from './forecast.mjs';

const link = 'https://trsjsr.com/48347fFy';
const maxBodyBytes = 4 * 1024 * 1024;

function json(response, status, value) {
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store'
  });
  response.end(JSON.stringify(value));
}

async function readForecast(request) {
  const chunks = [];
  let length = 0;
  for await (const chunk of request) {
    length += chunk.length;
    if (length > maxBodyBytes) throw new RangeError();
    chunks.push(chunk);
  }
  return JSON.parse(Buffer.concat(chunks).toString('utf8'));
}

export function createTideglassServer() {
  return createServer(async (request, response) => {
    const path = request.url.split('?', 1)[0];
    if (path === '/api/link' || path === '/api/v1/health' || path === '/api/health') {
      if (request.method !== 'GET') {
        response.setHeader('Allow', 'GET');
        return json(response, 405, { error: 'GET required' });
      }
      return json(response, 200, path === '/api/link' ? { url: link } : { service: 'tideglass', version: 1 });
    }

    if (path !== '/api/v1/forecast') return json(response, 404, { error: 'Not found' });
    if (request.method !== 'POST') {
      response.setHeader('Allow', 'POST');
      return json(response, 405, { error: 'POST required' });
    }
    if (request.headers['content-type']?.split(';')[0].trim().toLowerCase() !== 'application/json') {
      return json(response, 415, { error: 'JSON required' });
    }
    try {
      const forecast = calculateForecast(await readForecast(request));
      json(response, 200, forecast);
    } catch (error) {
      if (error instanceof RangeError) return json(response, 413, { error: 'Forecast exceeds limit' });
      if (error instanceof SyntaxError || error instanceof TypeError) {
        return json(response, 400, { error: 'Invalid forecast' });
      }
      json(response, 500, { error: 'Forecast failed' });
    }
  });
}
