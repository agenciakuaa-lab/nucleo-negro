// Convite de pessoa nova para a área da equipe, sem abrir o Supabase.
// Qualquer pessoa ativa da equipe pode convidar. A pessoa nova entra como Colaborador;
// só a administração troca perfil e eixos depois.
// Variável na Vercel (Sensitive): SUPABASE_SERVICE_ROLE_KEY (Supabase → Settings → API Keys → secret).
const SB_URL = process.env.SUPABASE_URL || 'https://cbqgmzjnrzhkyqrheopp.supabase.co';
const SB_KEY = process.env.SUPABASE_ANON_KEY || 'sb_publishable_HLLhHzHm_8ZYaMrhys4zWQ_xamHWoSm';
const VOLTA = 'https://nucleonegrojeruse.com.br/equipe';

const ler = req => new Promise(ok => {
  if (req.body && typeof req.body === 'object') return ok(req.body);
  let s = ''; req.on('data', c => { s += c; }); req.on('end', () => { try { ok(JSON.parse(s || '{}')); } catch { ok({}); } });
});

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method !== 'POST') { res.status(405).json({ erro: 'Use POST.' }); return; }
  const SR = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!SR) { res.status(503).json({ erro: 'Convites ainda não ligados: falta a chave secreta do Supabase na Vercel.' }); return; }

  const auth = String(req.headers.authorization || '');
  if (!/^Bearer .{20,}/.test(auth)) { res.status(401).json({ erro: 'Entre na área da equipe.' }); return; }
  const u = await fetch(`${SB_URL}/auth/v1/user`, { headers: { apikey: SB_KEY, Authorization: auth } }).catch(() => null);
  if (!u || !u.ok) { res.status(401).json({ erro: 'Sessão inválida. Entre de novo.' }); return; }
  const eu = await u.json();

  const adm = { apikey: SR, Authorization: `Bearer ${SR}`, 'Content-Type': 'application/json' };
  const pf = await fetch(`${SB_URL}/rest/v1/perfis?id=eq.${encodeURIComponent(eu.id)}&select=perfil,ativo,nome`, { headers: adm }).then(r => r.json()).catch(() => []);
  if (!pf[0] || !pf[0].ativo) { res.status(403).json({ erro: 'Seu acesso não permite convidar.' }); return; }

  const b = await ler(req);
  const email = String(b.email || '').trim().toLowerCase(), nome = String(b.nome || '').trim().slice(0, 120);
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { res.status(400).json({ erro: 'E-mail inválido.' }); return; }
  if (!nome) { res.status(400).json({ erro: 'Informe o nome.' }); return; }

  const r = await fetch(`${SB_URL}/auth/v1/invite?redirect_to=${encodeURIComponent(VOLTA)}`, {
    method: 'POST', headers: adm, body: JSON.stringify({ email, data: { nome, convidado_por: pf[0].nome || eu.email } })
  });
  const j = await r.json().catch(() => ({}));
  if (!r.ok) {
    const m = String(j.msg || j.message || j.error_description || '');
    if (/already|registered|exists/i.test(m)) { res.status(409).json({ erro: 'Esse e-mail já tem acesso ou já foi convidado.' }); return; }
    if (/rate|limit/i.test(m)) { res.status(429).json({ erro: 'Limite de e-mails do Supabase atingido. Tente de novo em uma hora.' }); return; }
    res.status(502).json({ erro: 'Não foi possível enviar o convite: ' + (m || r.status) }); return;
  }
  // Garante nome e e-mail no perfil (o gatilho do banco já cria como Colaborador).
  await fetch(`${SB_URL}/rest/v1/perfis?id=eq.${j.id}`, { method: 'PATCH', headers: { ...adm, Prefer: 'return=minimal' }, body: JSON.stringify({ nome, email }) }).catch(() => {});
  res.status(200).json({ ok: true, id: j.id });
};
