// Chamado todo dia pela Vercel (cron) para o Supabase gratuito não pausar por falta de uso.
const SB_URL = process.env.SUPABASE_URL || 'https://cbqgmzjnrzhkyqrheopp.supabase.co';
const SB_KEY = process.env.SUPABASE_ANON_KEY || 'sb_publishable_HLLhHzHm_8ZYaMrhys4zWQ_xamHWoSm';
module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  try {
    const r = await fetch(`${SB_URL}/rest/v1/eixos?select=id&limit=1`, { headers: { apikey: SB_KEY, Authorization: `Bearer ${SB_KEY}` } });
    res.status(r.ok ? 200 : 502).json({ ok: r.ok, status: r.status, em: new Date().toISOString() });
  } catch (e) { res.status(502).json({ ok: false }); }
};
