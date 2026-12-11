// Horizon GitHub Pages Console — Connects directly to Supabase RPC + Edge Functions.
const STORAGE_URL = 'horizon_admin_supabase_url';
const STORAGE_KEY = 'horizon_admin_supabase_key';
const STORAGE_THEME = 'horizon_portal_theme';

let client = null;

const el = (id) => document.getElementById(id);

function applyTheme(theme) {
  document.documentElement.setAttribute('data-theme', theme);
  localStorage.setItem(STORAGE_THEME, theme);
  el('themeToggle').textContent = theme === 'dark' ? 'Light Portal' : 'Dark Portal';
}

el('themeToggle').addEventListener('click', () => {
  const next = document.documentElement.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
  applyTheme(next);
});

applyTheme(localStorage.getItem(STORAGE_THEME) || 'dark');
if (localStorage.getItem(STORAGE_URL)) el('supabaseUrl').value = localStorage.getItem(STORAGE_URL);
if (localStorage.getItem(STORAGE_KEY)) el('supabaseKey').value = localStorage.getItem(STORAGE_KEY);

async function loadInsights() {
  if (!client) return;
  const { data, error } = await client.rpc('get_admin_research_insights');
  if (error) {
    el('authStatus').textContent = `Insights RPC error: ${error.message}`;
    return;
  }
  el('mTotalUsers').textContent = data.total_users ?? 0;
  el('mResearchUsers').textContent = data.research_opt_in_users ?? 0;
  el('mTotalSessions').textContent = data.total_sessions ?? 0;
  el('mAdherence').textContent = `${data.adherence_rate_pct ?? 0}%`;
  el('mAvgExhale').textContent = `${data.avg_exhale_seconds ?? 0}s`;
  el('mStressDrop').textContent = `${data.avg_stress_reduction ?? 0}`;
  el('mWearableCount').textContent = data.wearable_samples_count ?? 0;

  const list = el('notificationsList');
  const items = data.recent_notifications || [];
  list.innerHTML = '';
  if (items.length === 0) {
    const empty = document.createElement('p');
    empty.className = 'hint-text';
    empty.textContent = 'No custom notifications sent yet.';
    list.appendChild(empty);
    return;
  }
  for (const n of items) {
    const card = document.createElement('div');
    card.className = 'notif-item';

    const title = document.createElement('strong');
    title.textContent = n.title;
    const body = document.createElement('div');
    body.style.fontSize = '13px';
    body.style.marginTop = '4px';
    body.textContent = n.body;

    const meta = document.createElement('div');
    meta.className = 'notif-meta';
    meta.textContent = `${n.channel} · ${n.segment} · ${new Date(n.created_at).toLocaleString()}`;

    card.appendChild(title);
    card.appendChild(body);
    card.appendChild(meta);
    list.appendChild(card);
  }
}

el('connectForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const url = el('supabaseUrl').value.trim();
  const key = el('supabaseKey').value.trim();
  const email = el('adminEmail').value.trim();
  const password = el('adminPassword').value;

  localStorage.setItem(STORAGE_URL, url);
  localStorage.setItem(STORAGE_KEY, key);

  client = window.supabase.createClient(url, key);
  if (email && password) {
    const { error } = await client.auth.signInWithPassword({ email, password });
    if (error) {
      el('authStatus').textContent = `Sign-in failed: ${error.message}`;
      return;
    }
  }
  const { data: sessionData } = await client.auth.getSession();
  if (sessionData.session) {
    el('connectionBadge').textContent = `Connected (${sessionData.session.user.email})`;
    el('connectionBadge').classList.add('ok');
    el('authStatus').textContent = 'Authenticated admin session active.';
    await loadInsights();
  } else {
    el('authStatus').textContent = 'Client initialized, sign in with an admin account to view insights.';
  }
});

el('signOutBtn').addEventListener('click', async () => {
  if (client) await client.auth.signOut();
  el('connectionBadge').textContent = 'Signed Out';
  el('connectionBadge').classList.remove('ok');
});

el('refreshBtn').addEventListener('click', loadInsights);

el('notifyForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  if (!client) {
    el('notifResult').textContent = 'Connect Supabase first.';
    return;
  }
  const userIdRaw = el('notifUserId').value.trim();
  const { data, error } = await client.functions.invoke('send-custom-notification', {
    body: {
      title: el('notifTitle').value.trim(),
      body: el('notifBody').value.trim(),
      channel: el('notifChannel').value,
      segment: el('notifSegment').value,
      userId: userIdRaw || null,
    },
  });
  if (error) {
    el('notifResult').textContent = `Dispatch error: ${error.message}`;
  } else {
    el('notifResult').textContent = `Dispatched notification ${data?.notification?.id ?? ''}`;
    el('notifyForm').reset();
    await loadInsights();
  }
});
