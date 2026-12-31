const fs = require('fs');
const out = process.argv[2];
const env = (k, d) => {
  const v = process.env[k] || d;
  if (!v) { console.error(`Preencha ${k} no arquivo .env`); process.exit(1); }
  return v;
};
const vars = {
  __CHAT_ID__: env('TELEGRAM_CHAT_ID'),
  __CHAT_MODEL__: env('GEMINI_CHAT_MODEL', 'models/gemini-3.8-flash'),
  __EMBED_MODEL__: env('GEMINI_EMBED_MODEL', 'models/gemini-embedding-001'),
};
const cred = (id, name, type, data) => ({ id, name, type, data });
fs.mkdirSync(`${out}/workflows`, { recursive: true });
fs.writeFileSync(`${out}/credentials.json`, JSON.stringify([
  cred('rgnCredPostgres1', 'ResgateNet Postgres', 'postgres', { host: 'db', port: 5432, database: 'resgatenet', user: 'resgatenet', password: env('POSTGRES_PASSWORD'), ssl: 'disable' }),
  cred('rgnCredGemini001', 'ResgateNet Gemini', 'googlePalmApi', { apiKey: env('GEMINI_API_KEY'), host: env('GEMINI_HOST', 'https://generativelanguage.googleapis.com') }),
  cred('rgnCredTelegram1', 'ResgateNet Telegram', 'telegramApi', { accessToken: env('TELEGRAM_BOT_TOKEN'), baseUrl: env('TELEGRAM_BASE_URL', 'https://api.telegram.org') }),
  cred('rgnCredMcp000001', 'ResgateNet MCP Token', 'httpBearerAuth', { token: env('MCP_TOKEN') }),
]), { mode: 0o600 });
const dir = process.env.WORKFLOWS_DIR || '/workflows';
for (const f of fs.readdirSync(dir).filter((f) => f.endsWith('.json'))) {
  let s = fs.readFileSync(`${dir}/${f}`, 'utf8');
  for (const [k, v] of Object.entries(vars)) s = s.split(k).join(v);
  fs.writeFileSync(`${out}/workflows/${f}`, s);
}
