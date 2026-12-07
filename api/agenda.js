// Feed iCal das agendas do Núcleo. Rota pública: /agenda/<token>.ics
// Sem Google Cloud: o Google Agenda (ou Outlook, iPhone) assina este link.
const SB_URL = process.env.SUPABASE_URL || 'https://cbqgmzjnrzhkyqrheopp.supabase.co';
const SB_KEY = process.env.SUPABASE_ANON_KEY || 'sb_publishable_HLLhHzHm_8ZYaMrhys4zWQ_xamHWoSm';
const SITE = 'https://nucleonegrojeruse.com.br';

const esc = s => String(s ?? '').replace(/\\/g, '\\\\').replace(/;/g, '\\;').replace(/,/g, '\\,').replace(/\r?\n/g, '\\n');
const dobra = l => { const o = []; let s = l; while (Buffer.byteLength(s) > 74) { let i = 74; while (Buffer.byteLength(s.slice(0, i)) > 74) i--; o.push(s.slice(0, i)); s = ' ' + s.slice(i); } o.push(s); return o.join('\r\n'); };
const ymd = d => d.replace(/-/g, '');
const pad = n => String(n).padStart(2, '0');
// Brasília é UTC-3 o ano todo (sem horário de verão desde 2019).
const utc = (d, h) => { const [Y, M, D] = d.split('-').map(Number); const [hh, mm] = h.split(':').map(Number); const t = new Date(Date.UTC(Y, M - 1, D, hh + 3, mm)); return t.getUTCFullYear() + pad(t.getUTCMonth() + 1) + pad(t.getUTCDate()) + 'T' + pad(t.getUTCHours()) + pad(t.getUTCMinutes()) + '00Z'; };
const agora = () => new Date().toISOString().replace(/[-:]/g, '').replace(/\.\d+/, '');
const diaSeguinte = d => { const t = new Date(d + 'T12:00:00Z'); t.setUTCDate(t.getUTCDate() + 1); return t.toISOString().slice(0, 10).replace(/-/g, ''); };

module.exports = async (req, res) => {
  const token = String((req.query && req.query.t) || '').replace(/\.ics$/, '');
  if (!/^[a-f0-9]{32,128}$/.test(token)) { res.status(404).send('Calendário não encontrado'); return; }
  let rows;
  try {
    const r = await fetch(`${SB_URL}/rest/v1/rpc/agenda_ical`, {
      method: 'POST',
      headers: { apikey: SB_KEY, Authorization: `Bearer ${SB_KEY}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ p_token: token })
    });
    if (!r.ok) throw new Error('supabase ' + r.status);
    rows = await r.json();
  } catch (e) { res.status(502).send('Agenda indisponível no momento'); return; }

  const nome = (rows[0] && rows[0].calendario) || 'Núcleo Negro Professora Jeruse Romão';
  const stamp = agora();
  const L = ['BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//Nucleo Negro Professora Jeruse Romao//Agenda//PT-BR', 'CALSCALE:GREGORIAN', 'METHOD:PUBLISH',
    'X-WR-CALNAME:' + esc(nome), 'X-WR-TIMEZONE:America/Sao_Paulo', 'REFRESH-INTERVAL;VALUE=DURATION:PT1H', 'X-PUBLISHED-TTL:PT1H'];
  for (const a of rows) {
    L.push('BEGIN:VEVENT', 'UID:' + a.id + '@nucleonegrojeruse.com.br', 'DTSTAMP:' + stamp);
    if (a.hora) {
      const h = a.hora.slice(0, 5), [hh, mm] = h.split(':').map(Number), fim = pad(Math.min(hh + 1, 23)) + ':' + pad(hh >= 23 ? 59 : mm);
      L.push('DTSTART:' + utc(a.data, h), 'DTEND:' + utc(a.data, fim));
    } else {
      L.push('DTSTART;VALUE=DATE:' + ymd(a.data), 'DTEND;VALUE=DATE:' + diaSeguinte(a.data));
    }
    L.push('SUMMARY:' + esc(a.titulo));
    if (a.local) L.push('LOCATION:' + esc(a.local));
    L.push('DESCRIPTION:' + esc([a.tipo, a.eixo && 'Eixo: ' + a.eixo, 'Situação: ' + a.situacao, a.publica ? 'Agenda pública' : 'Agenda interna'].filter(Boolean).join('\n')));
    L.push('STATUS:' + (a.situacao === 'Solicitada' ? 'TENTATIVE' : 'CONFIRMED'));
    if (a.publica) L.push('URL:' + SITE + '/#agenda');
    L.push('END:VEVENT');
  }
  L.push('END:VCALENDAR');
  res.setHeader('Content-Type', 'text/calendar; charset=utf-8');
  res.setHeader('Content-Disposition', 'inline; filename="agenda.ics"');
  res.setHeader('Cache-Control', 'public, s-maxage=600, stale-while-revalidate=3600');
  res.setHeader('X-Robots-Tag', 'noindex');
  res.status(200).send(L.map(dobra).join('\r\n') + '\r\n');
};
