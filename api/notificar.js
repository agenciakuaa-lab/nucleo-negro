// Envia os avisos por e-mail (Resend) quando chega denúncia, participação ou casa pelo site.
// O site só informa o que chegou (tipo + id ou protocolo); os dados são lidos do banco aqui,
// e cada registro só gera e-mail uma vez (controle na tabela fila_envios).
// Variáveis na Vercel: RESEND_API_KEY, SUPABASE_SERVICE_ROLE_KEY; opcional EMAIL_REMETENTE.
const fs = require('fs');
const path = require('path');

const SB_URL = process.env.SUPABASE_URL || 'https://cbqgmzjnrzhkyqrheopp.supabase.co';
const SITE = 'https://nucleonegrojeruse.com.br';
const PAINEL = SITE + '/equipe';
const REMETENTE = process.env.EMAIL_REMETENTE || 'Núcleo Negro Jeruse Romão <avisos@nucleonegrojeruse.com.br>';
const RESERVA = 'Núcleo Negro Jeruse Romão <onboarding@resend.dev>';
const RESPONDER = 'nucleonegrojeruse@gmail.com';
const JANELA_MIN = 30; // só avisa registros recentes

const esc = s => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
const dataHora = t => new Date(t).toLocaleString('pt-BR', { timeZone: 'America/Sao_Paulo', dateStyle: 'short', timeStyle: 'short' });
const ler = req => new Promise(ok => {
  if (req.body && typeof req.body === 'object') return ok(req.body);
  let s = ''; req.on('data', c => { s += c; }); req.on('end', () => { try { ok(JSON.parse(s || '{}')); } catch { ok({}); } });
});

async function modelo(nome) {
  try { return fs.readFileSync(path.join(process.cwd(), 'emails', nome + '.html'), 'utf8'); }
  catch { const r = await fetch(`${SITE}/emails/${nome}.html`); return r.text(); }
}
const preencher = (html, v) => html.replace(/{{(\w+)}}/g, (m, k) => (k in v ? esc(v[k]) : ''));
const assunto = (html, v) => { const m = html.match(/<title>([^<]*)<\/title>/); return m ? preencher(m[1], v).replace(/&amp;/g, '&') : 'Aviso do Núcleo Negro'; };

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method === 'GET' && req.query && req.query.teste === '1' && process.env.RESEND_API_KEY) {
    // Teste: um e-mail por hora, sempre para o e-mail oficial do Núcleo.
    const r = await fetch('https://api.resend.com/emails', { method: 'POST', headers: { Authorization: `Bearer ${process.env.RESEND_API_KEY}`, 'Content-Type': 'application/json', 'Idempotency-Key': 'teste-' + new Date().toISOString().slice(0, 13) },
      body: JSON.stringify({ from: REMETENTE, to: [RESPONDER], subject: 'Teste de envio da plataforma do Núcleo Negro', html: '<p>Este é um teste de envio da plataforma <b>nucleonegrojeruse.com.br</b>.</p><p>Se você recebeu, os avisos por e-mail estão funcionando.</p>' }) });
    const j = await r.json().catch(() => ({}));
    console.log('[notificar] teste', r.status, JSON.stringify(j));
    res.status(r.ok ? 200 : 502).json({ ok: r.ok, status: r.status, resposta: j }); return;
  }
  if (req.method === 'GET') { res.status(200).json({ resend: !!process.env.RESEND_API_KEY, supabase: !!process.env.SUPABASE_SERVICE_ROLE_KEY, remetente: REMETENTE }); return; }
  if (req.method !== 'POST') { res.status(405).json({ erro: 'Use POST.' }); return; }
  const SR = process.env.SUPABASE_SERVICE_ROLE_KEY, RK = process.env.RESEND_API_KEY;
  if (!SR || !RK) { res.status(503).json({ erro: 'E-mail não configurado.' }); return; }
  const H = { apikey: SR, Authorization: `Bearer ${SR}`, 'Content-Type': 'application/json' };
  const get = async u => { const r = await fetch(`${SB_URL}/rest/v1/${u}`, { headers: H }); if (!r.ok) throw new Error('banco ' + r.status); return r.json(); };

  const b = await ler(req);
  const tipo = String(b.tipo || ''), ref = String(b.id || b.protocolo || '').slice(0, 80);
  console.log('[notificar] pedido', tipo, ref);
  if (!['denuncia', 'participacao', 'casa'].includes(tipo) || !/^[\w-]{6,80}$/.test(ref)) { res.status(400).json({ erro: 'Pedido inválido.' }); return; }

  try {
    // 1. Lê o registro (precisa ser recente).
    let reg, eixo;
    if (tipo === 'denuncia') reg = (await get(`denuncias?protocolo=eq.${encodeURIComponent(ref)}&select=*`))[0];
    if (tipo === 'participacao') reg = (await get(`participacoes?id=eq.${encodeURIComponent(ref)}&select=*`))[0];
    if (tipo === 'casa') reg = (await get(`casas?id=eq.${encodeURIComponent(ref)}&select=*`))[0];
    if (!reg) { console.log('[notificar] registro não encontrado'); res.status(404).json({ erro: 'Registro não encontrado.' }); return; }
    const quando = reg.recebida_em || reg.criado_em;
    if (Date.now() - new Date(quando).getTime() > JANELA_MIN * 60e3) { res.status(200).json({ ok: true, ignorado: 'antigo' }); return; }
    eixo = tipo === 'casa' ? 'povos' : (reg.eixo_id || 'geral');

    // 2. Não envia duas vezes o mesmo aviso.
    const chave = `${tipo}:${reg.id}`;
    const ja = await get(`fila_envios?integracao=eq.resend&payload->>ref=eq.${encodeURIComponent(chave)}&select=id`);
    if (ja.length) { res.status(200).json({ ok: true, ignorado: 'já enviado' }); return; }
    await fetch(`${SB_URL}/rest/v1/fila_envios`, { method: 'POST', headers: { ...H, Prefer: 'return=minimal' }, body: JSON.stringify({ integracao: 'resend', payload: { ref: chave }, situacao: 'pendente' }) });

    // 3. Quem recebe: administração + responsáveis do eixo, com "Receber e-mails" ligado.
    const [eixos, pessoas, resp] = await Promise.all([
      get('eixos?select=id,nome'),
      get('perfis?ativo=eq.true&recebe_email=eq.true&email=not.is.null&select=id,nome,email,perfil'),
      get(`eixo_responsaveis?eixo_id=eq.${encodeURIComponent(eixo)}&select=usuario_id`)
    ]);
    const nomeEixo = (eixos.find(e => e.id === eixo) || {}).nome || 'Geral';
    const doEixo = new Set(resp.map(r => r.usuario_id));
    const dest = pessoas.filter(p => p.perfil === 'Administrador' || (p.perfil === 'Responsável de eixo' && doEixo.has(p.id)));

    // 4. Monta os e-mails.
    const base = { eixo: nomeEixo, municipio: reg.municipio, data_hora: dataHora(quando), link_painel: PAINEL };
    let nomeModelo, v = {};
    if (tipo === 'denuncia') { nomeModelo = 'equipe-nova-denuncia'; v = { protocolo: reg.protocolo, tipo: reg.tipo, identificado_ou_anonimo: reg.anonimo ? 'Anônima' : 'Identificada' }; }
    if (tipo === 'participacao') { nomeModelo = 'equipe-participe'; v = { nome_participante: reg.nome, interesses: (reg.interesses || []).join(', ') || '—' }; }
    if (tipo === 'casa') { nomeModelo = 'equipe-nova-casa'; v = { nome_casa: reg.nome, tradicao: reg.tradicao || '—', lideranca: reg.lideranca, whatsapp: reg.whatsapp || '—', email_casa: reg.email || '—', endereco: reg.endereco || '—', visibilidade: reg.visibilidade === 'municipio' ? 'Pode mostrar o município no mapa público' : 'Só a coordenação do Núcleo', relato_ou_sem_relato: reg.relato || 'Sem relato.' }; }
    const html = await modelo(nomeModelo);
    const lote = dest.map(p => {
      const vv = { ...base, ...v, nome: (p.nome || '').split(' ')[0] || 'equipe', papel: p.perfil === 'Administrador' ? 'administração' : `responsável pelo eixo ${nomeEixo}` };
      return { to: [p.email], subject: assunto(html, vv), html: preencher(html, vv), reply_to: RESPONDER };
    });
    // Confirmação para quem denunciou, se deixou e-mail e não é anônima.
    if (tipo === 'denuncia' && !reg.anonimo && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(String(reg.contato || '').trim())) {
      const h2 = await modelo('denunciante-recebida');
      const vv = { nome: (reg.nome || '').split(' ')[0] || 'olá', protocolo: reg.protocolo, link_protocolo: SITE + '/#acompanhar' };
      lote.push({ to: [String(reg.contato).trim()], subject: assunto(h2, vv), html: preencher(h2, vv), reply_to: RESPONDER });
    }
    console.log('[notificar] destinatários', lote.length);
    if (!lote.length) { res.status(200).json({ ok: true, enviados: 0, aviso: 'ninguém com e-mail para receber' }); return; }

    // 5. Envia em lote. Se o domínio ainda não estiver verificado no Resend, tenta o remetente de teste.
    const enviar = from => fetch('https://api.resend.com/emails/batch', { method: 'POST', headers: { Authorization: `Bearer ${RK}`, 'Content-Type': 'application/json' }, body: JSON.stringify(lote.map(m => ({ from, ...m }))) });
    let r = await enviar(REMETENTE), det = await r.json().catch(() => ({})), usado = REMETENTE;
    if (!r.ok && /domain|verify|not verified/i.test(JSON.stringify(det))) { r = await enviar(RESERVA); det = await r.json().catch(() => ({})); usado = RESERVA; }

    const ok = r.ok;
    console.log('[notificar] resend', r.status, usado, ok ? '' : JSON.stringify(det));
    await fetch(`${SB_URL}/rest/v1/fila_envios?integracao=eq.resend&payload->>ref=eq.${encodeURIComponent(chave)}`, { method: 'PATCH', headers: { ...H, Prefer: 'return=minimal' }, body: JSON.stringify({ situacao: ok ? 'enviado' : 'falhou', tentativas: 1, payload: { ref: chave, remetente: usado, resposta: ok ? null : det } }) });
    if (ok) await fetch(`${SB_URL}/rest/v1/emails_enviados`, { method: 'POST', headers: { ...H, Prefer: 'return=minimal' }, body: JSON.stringify(lote.map(m => ({ eixo_id: eixo, para: m.to[0], assunto: m.subject }))) });
    res.status(ok ? 200 : 502).json({ ok, enviados: ok ? lote.length : 0, erro: ok ? undefined : (det.message || det.name || 'falha no Resend') });
  } catch (e) {
    console.error('[notificar] erro', e.message);
    res.status(500).json({ erro: 'Falha ao enviar aviso: ' + e.message });
  }
};
