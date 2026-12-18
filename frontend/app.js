const $ = (id) => document.getElementById(id);
async function request(path, options) {
  const response = await fetch(path, options);
  const data = await response.json().catch(() => null);
  if (!response.ok || !data) throw new Error(data?.detail || `Request failed (${response.status})`);
  return data;
}
async function refresh() {
  $('activity-message').textContent = 'Loading…';
  try {
    const data = await request('/summary');
    $('total-urls').textContent = data.total_urls;
    $('total-clicks').textContent = data.total_clicks;
    $('clicks-today').textContent = data.clicks_today;
    $('activity-message').textContent = '';
  } catch (error) { $('activity-message').textContent = `Could not load activity: ${error.message}`; }
}
$('create-form').addEventListener('submit', async (event) => {
  event.preventDefault();
  const button = event.currentTarget.querySelector('button');
  button.disabled = true;
  $('result').hidden = true;
  $('create-message').textContent = 'Creating link…';
  try {
    const data = await request('/shorten', {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify({url:$('url').value.trim()})});
    $('short-url').value = `${location.origin}/${encodeURIComponent(data.short)}`;
    $('result').hidden = false;
    $('create-message').textContent = 'Link created.';
    refresh();
  } catch (error) { $('create-message').textContent = error.message; }
  finally { button.disabled = false; }
});
$('copy').addEventListener('click', async () => {
  try { await navigator.clipboard.writeText($('short-url').value); $('create-message').textContent = 'Copied to clipboard.'; }
  catch { $('short-url').select(); $('create-message').textContent = 'Select and copy the link.'; }
});
$('stats-form').addEventListener('submit', async (event) => {
  event.preventDefault();
  $('stats-message').textContent = 'Loading…';
  try {
    const data = await request(`/stats/${encodeURIComponent($('code').value.trim())}`);
    $('stats-message').textContent = `${data.url} · ${data.clicks} clicks`;
  } catch (error) { $('stats-message').textContent = error.message; }
});
$('refresh').addEventListener('click', refresh);
refresh();
