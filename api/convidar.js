// Cadastro de pessoa nova direto pelo painel, sem e-mail de convite e sem abrir o Supabase.
// Qualquer pessoa ativa da equipe pode cadastrar. Só a administração escolhe o perfil;
// quem não é administrador cadastra sempre como Colaborador.
// Variável na Vercel (Sensitive): SUPABASE_SERVICE_ROLE_KEY.
const SB_URL = process.env.SUPABASE_URL || 'https://cbqgmzjnrzhkyqrheopp.supabase.co';
const SB_KEY = process.env.SUPABASE_ANON_KEY || 'sb_publishable_HLLhHzHm_8ZYaMrhys4zWQ_xamHWoSm';
const PERFIS = ['Administrador', 'Responsável de eixo', 'Colaborador'];

const ler = req => new Promise(ok => {
  if (req.body && typeof req.body === 'object') return ok(req.body);
  let s = ''; req.on('data', c => { s += c; }); req.on('end', () => { try { ok(JSON.parse(s || '{}')); } catch { ok({}); } });
});

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method !== 'POST') { res.status(405).json({ erro: 'Use POST.' }); return; }
  const SR = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!SR) { res.status(503).json({ erro: 'Cadastro ainda não ligado: falta a chave secreta do Supabase na Vercel.' }); return; }

  const auth = String(req.headers.authorization || '');
  if (!/^Bearer .{20,}/.test(auth)) { res.status(401).json({ erro: 'Entre na área da equipe.' }); return; }
  const u = await fetch(`${SB_URL}/auth/v1/user`, { headers: { apikey: SB_KEY, Authorization: auth } }).catch(() => null);
  if (!u || !u.ok) { res.status(401).json({ erro: 'Sessão inválida. Entre de novo.' }); return; }
  const eu = await u.json();

  const adm = { apikey: SR, Authorization: `Bearer ${SR}`, 'Content-Type': 'application/json' };
  const pf = await fetch(`${SB_URL}/rest/v1/perfis?id=eq.${encodeURIComponent(eu.id)}&select=perfil,ativo,nome`, { headers: adm }).then(r => r.json()).catch(() => []);
  if (!pf[0] || !pf[0].ativo) { res.status(403).json({ erro: 'Seu acesso não permite cadastrar pessoas.' }); return; }
  const souAdm = pf[0].perfil === 'Administrador';

  const b = await ler(req);
  const email = String(b.email || '').trim().toLowerCase();
  const nome = String(b.nome || '').trim().slice(0, 120);
  const telefone = String(b.telefone || '').trim().slice(0, 40) || null;
  const senha = String(b.senha || '');
  const perfil = souAdm && PERFIS.includes(b.perfil) ? b.perfil : 'Colaborador';
  const eixos = Array.isArray(b.eixos) ? b.eixos.map(String).filter(x => /^[a-z0-9-]{1,40}$/.test(x) && x !== 'geral').slice(0, 20) : [];
  if (!nome) { res.status(400).json({ erro: 'Informe o nome.' }); return; }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { res.status(400).json({ erro: 'E-mail inválido.' }); return; }
  if (senha.length < 8) { res.status(400).json({ erro: 'A senha precisa ter pelo menos 8 caracteres.' }); return; }

  const r = await fetch(`${SB_URL}/auth/v1/admin/users`, {
    method: 'POST', headers: adm,
    body: JSON.stringify({ email, password: senha, email_confirm: true, user_metadata: { nome, criado_por: pf[0].nome || eu.email } })
  });
  const j = await r.json().catch(() => ({}));
  if (!r.ok) {
    const m = String(j.msg || j.message || j.error_description || '');
    if (/already|registered|exists/i.test(m)) { res.status(409).json({ erro: 'Esse e-mail já tem acesso.' }); return; }
    if (/password/i.test(m)) { res.status(400).json({ erro: 'Senha fraca. Use pelo menos 8 caracteres, misturando letras e números.' }); return; }
    res.status(502).json({ erro: 'Não foi possível criar o acesso: ' + (m || r.status) }); return;
  }
  const id = j.id || (j.user && j.user.id);

  // O gatilho do banco cria o perfil como Colaborador; aqui completamos os dados.
  await fetch(`${SB_URL}/rest/v1/perfis?id=eq.${id}`, {
    method: 'PATCH', headers: { ...adm, Prefer: 'return=minimal' },
    body: JSON.stringify({ nome, email, telefone, perfil, ativo: true })
  }).catch(() => {});
  if (eixos.length) {
    await fetch(`${SB_URL}/rest/v1/eixo_responsaveis`, {
      method: 'POST', headers: { ...adm, Prefer: 'resolution=ignore-duplicates,return=minimal' },
      body: JSON.stringify(eixos.map((e, i) => ({ eixo_id: e, usuario_id: id, ordem: 50 + i })))
    }).catch(() => {});
  }
  res.status(200).json({ ok: true, id, perfil });
};
