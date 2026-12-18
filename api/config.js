// GET /api/config — Vercel Serverless Function
// Exposes ONLY the public Supabase connection info needed by the browser client
// (Supabase URL + anon/publishable key). Never put the service_role key here.
module.exports = (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method && req.method !== 'GET') {
    res.status(405).json({ error: 'method_not_allowed' });
    return;
  }
  const url = (process.env.SUPABASE_URL || process.env.NEXT_PUBLIC_SUPABASE_URL || '').trim();
  const key = (process.env.SUPABASE_ANON_KEY || process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || process.env.SUPABASE_PUBLISHABLE_KEY || '').trim();
  const configured = Boolean(url && key);
  res.status(200).json({
    configured,
    supabaseUrl: configured ? url : null,
    supabaseAnonKey: configured ? key : null,
    googleEnabled: (process.env.GOOGLE_LOGIN || 'on') !== 'off'
  });
};
