import { createTideglassServer } from './lib/server.mjs';

const server = createTideglassServer();
const host = '127.0.0.1';
server.once('error', error => {
  if (error.code !== 'EADDRINUSE' || process.env.PORT !== undefined) throw error;
  server.listen(43871, host);
});
server.once('listening', () => {
  console.log(`Tideglass API http://${host}:${server.address().port}/api/link`);
});
server.listen(Number(process.env.PORT ?? 8787), host);
