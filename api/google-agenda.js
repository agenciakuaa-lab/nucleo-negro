// Lê a agenda do Google (nucleonegrojeruse@gmail.com) pelo "Endereço secreto no formato iCal"
// e devolve os eventos para o painel importar. Sem Google Cloud.
// Variável na Vercel (Sensitive): GOOGLE_ICAL_URL — um ou mais links separados por vírgula.
// Só responde a quem está logado na área da equipe (token do Supabase).
const SB_URL = process.env.SUPABASE_URL || 'https://cbqgmzjnrzhkyqrheopp.supabase.co';
const SB_KEY = process.env.SUPABASE_ANON_KEY || 'sb_publishable_HLLhHzHm_8ZYaMrhys4zWQ_xamHWoSm';
const DIA = 864e5, ANTES = 60, DEPOIS = 365;

const des = s => String(s || '').replace(/\\n/gi, '\n').replace(/\\([,;\\])/g, '$1').trim();
const pad = n => String(n).padStart(2, '0');
const iso = t => t.getUTCFullYear() + '-' + pad(t.getUTCMonth() + 1) + '-' + pad(t.getUTCDate());

// Converte o valor de DTSTART/RECURRENCE-ID/EXDATE em {d:'AAAA-MM-DD', h:'HH:MM'|'', t:ms}, no horário de Brasília (UTC-3).
function quando(v, p) {
  const m = String(v).match(/(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})?(Z)?)?/);
  if (!m) return null;
  const [, Y, M, D, hh, mm, , z] = m;
  if (!hh || /VALUE=DATE(?!-)/.test(p || '')) { const t = Date.UTC(+Y, +M - 1, +D); return { d: `${Y}-${M}-${D}`, h: '', t }; }
  let t = Date.UTC(+Y, +M - 1, +D, +hh, +mm);
  if (z) t -= 3 * 36e5; // UTC → Brasília
  const l = new Date(t);
  return { d: iso(l), h: pad(l.getUTCHours()) + ':' + pad(l.getUTCMinutes()), t };
}

function eventos(ics) {
  const linhas = ics.replace(/\r?\n[ \t]/g, '').split(/\r?\n/);
  const out = []; let e = null;
  for (const ln of linhas) {
    if (ln === 'BEGIN:VEVENT') { e = { ex: [] }; continue; }
    if (ln === 'END:VEVENT') { if (e) out.push(e); e = null; continue; }
    if (!e) continue;
    const i = ln.indexOf(':'); if (i < 0) continue;
    const [k, ...pp] = ln.slice(0, i).split(';'), p = pp.join(';'), v = ln.slice(i + 1);
    if (k === 'UID') e.uid = v;
    else if (k === 'SUMMARY') e.t = des(v);
    else if (k === 'LOCATION') e.l = des(v);
    else if (k === 'STATUS') e.st = v;
    else if (k === 'DTSTART') e.ini = quando(v, p);
    else if (k === 'RRULE') e.rr = Object.fromEntries(v.split(';').map(x => x.split('=')));
    else if (k === 'RECURRENCE-ID') e.rid = quando(v, p);
    else if (k === 'EXDATE') v.split(',').forEach(x => { const q = quando(x, p); if (q) e.ex.push(q.d); });
  }
  return out;
}

const DS = { SU: 0, MO: 1, TU: 2, WE: 3, TH: 4, FR: 5, SA: 6 };
// Expande repetições simples (diária, semanal, mensal, anual) dentro da janela.
function ocorrencias(e, de, ate) {
  const base = e.ini; if (!base) return [];
  if (!e.rr) return base.t >= de && base.t <= ate ? [base.d] : [];
  const r = e.rr, f = r.FREQ, n = +(r.INTERVAL || 1), cnt = r.COUNT ? +r.COUNT : Infinity;
  const fim = r.UNTIL ? Math.min(quando(r.UNTIL).t + DIA, ate) : ate;
  const dias = r.BYDAY ? r.BYDAY.split(',').map(x => DS[x.slice(-2)]).filter(x => x !== undefined) : null;
  const o = []; let k = 0; const d0 = new Date(Date.UTC(...base.d.split('-').map((x, i) => i === 1 ? x - 1 : +x)));
  for (let i = 0; i < 2000 && k < cnt; i++) {
    let cands = [];
    if (f === 'DAILY') cands = [new Date(d0.getTime() + i * n * DIA)];
    else if (f === 'WEEKLY') { const sem = new Date(d0.getTime() + i * n * 7 * DIA - d0.getUTCDay() * DIA); cands = (dias || [d0.getUTCDay()]).sort().map(w => new Date(sem.getTime() + w * DIA)); }
    else if (f === 'MONTHLY') cands = [new Date(Date.UTC(d0.getUTCFullYear(), d0.getUTCMonth() + i * n, d0.getUTCDate()))];
    else if (f === 'YEARLY') cands = [new Date(Date.UTC(d0.getUTCFullYear() + i * n, d0.getUTCMonth(), d0.getUTCDate()))];
    else return base.t >= de && base.t <= ate ? [base.d] : [];
    let passou = false;
    for (const c of cands) {
      if (c < d0) continue;
      if (c.getTime() > fim) { passou = true; break; }
      if (k >= cnt) break;
      k++;
      const d = iso(c);
      if (c.getTime() >= de - DIA && !e.ex.includes(d)) o.push(d);
    }
    if (passou) break;
  }
  return o;
}

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  const auth = String(req.headers.authorization || '');
  if (!/^Bearer .{20,}/.test(auth)) { res.status(401).json({ erro: 'Entre na área da equipe.' }); return; }
  const u = await fetch(`${SB_URL}/auth/v1/user`, { headers: { apikey: SB_KEY, Authorization: auth } }).catch(() => null);
  if (!u || !u.ok) { res.status(401).json({ erro: 'Sessão inválida.' }); return; }
  const urls = String(process.env.GOOGLE_ICAL_URL || '').split(',').map(s => s.trim()).filter(Boolean);
  if (!urls.length) { res.status(200).json({ configurado: false, eventos: [] }); return; }

  const agora = Date.now(), de = agora - ANTES * DIA, ate = agora + DEPOIS * DIA;
  const lista = [];
  for (const url of urls) {
    let txt;
    try { const r = await fetch(url); if (!r.ok) throw 0; txt = await r.text(); }
    catch { res.status(502).json({ erro: 'Não foi possível ler a agenda do Google. Confira o link na Vercel.' }); return; }
    const evs = eventos(txt);
    const trocas = {}; // ocorrências editadas no Google (RECURRENCE-ID)
    evs.filter(e => e.rid && e.uid).forEach(e => { trocas[e.uid + '_' + e.rid.d] = e; });
    for (const e of evs) {
      if (!e.uid || e.rid || !e.ini) continue;
      const rep = !!e.rr;
      for (const d of ocorrencias(e, de, ate)) {
        const id = rep ? e.uid + '_' + d : e.uid, x = trocas[e.uid + '_' + d] || e;
        const ini = x === e ? e.ini : x.ini;
        if (!ini) continue;
        lista.push({ uid: id, t: x.t || '(sem título)', d: x === e ? d : ini.d, h: ini.h, l: x.l || '', cancelado: x.st === 'CANCELLED' });
      }
    }
  }
  res.status(200).json({ configurado: true, eventos: lista });
};
