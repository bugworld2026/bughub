// DBUG IPO Installer — plain-words frontend. No paid prompts, ever.
const { invoke } = window.__TAURI__.core;
const { listen } = window.__TAURI__.event;

const logBox = document.getElementById('log-box');
let logText = '';
function log(line) {
  if (logText === 'Nothing run yet.') logText = '';
  logText += line + '\n';
  logBox.textContent = logText;
  logBox.scrollTop = logBox.scrollHeight;
}
listen('log-line', (e) => log(e.payload));

function setBusy(b) {
  document.querySelectorAll('button').forEach((btn) => { btn.disabled = b; });
}

document.getElementById('btn-hashes').addEventListener('click', async () => {
  const box = document.getElementById('hash-results');
  box.textContent = 'Checking…';
  try {
    const rows = await invoke('verify_hashes');
    box.innerHTML = rows.map((r) =>
      `<div class="${r.ok ? 'ok' : 'bad'}">${r.ok ? 'OK' : 'MISMATCH — DO NOT RUN'} ${r.file}\n  expected ${r.expected}\n  actual   ${r.actual}</div>`
    ).join('');
  } catch (e) { box.textContent = 'Error: ' + e; }
});

document.getElementById('btn-delete').addEventListener('click', async () => {
  const confirmation = document.getElementById('delete-confirm').value;
  if (confirmation.trim() !== 'DELETE IPO REGIME') {
    alert('Type exactly: DELETE IPO REGIME');
    return;
  }
  setBusy(true); log('— Running delete script… —');
  try {
    const r = await invoke('run_script', { script: 'delete', confirmation, userName: '' });
    log(`— Delete finished, exit ${r.exit_code}, success: ${r.success} —`);
  } catch (e) { log('Error: ' + e); }
  setBusy(false);
});

document.getElementById('btn-install').addEventListener('click', async () => {
  const confirmation = document.getElementById('install-confirm').value;
  const userName = document.getElementById('user-name').value;
  if (!document.getElementById('yes-tick').checked) {
    alert('Tick the YES box first — that is the Step 1 answer.');
    return;
  }
  if (confirmation.trim() !== 'INITIALIZE IPO REGIME') {
    alert('Type exactly: INITIALIZE IPO REGIME');
    return;
  }
  setBusy(true); log('— Running installer (six steps)… —');
  try {
    const r = await invoke('run_script', { script: 'install', confirmation, userName });
    log(`— Installer finished, exit ${r.exit_code}, success: ${r.success} —`);
    const g = document.getElementById('guid-results');
    if (r.guid_ba || r.guid_ca) {
      g.innerHTML = `<div class="ok">Your new public codes:\n  GUID_BA: ${r.guid_ba || '(not found in log)'}\n  GUID_CA: ${r.guid_ca || '(not found in log)'}</div>`;
    }
  } catch (e) { log('Error: ' + e); }
  setBusy(false);
});

document.getElementById('btn-health').addEventListener('click', async () => {
  const box = document.getElementById('health-results');
  box.textContent = 'Checking…';
  try {
    const h = await invoke('check_health');
    box.innerHTML =
      `<div class="${h.orchestrator_2026 ? 'ok' : 'bad'}">Control service on 2026: ${h.orchestrator_2026 ? 'OK — answering' : 'NOT answering'}</div>` +
      `<div class="${h.server_5005 ? 'ok' : 'bad'}">Server on 5005: ${h.server_5005 ? 'OK — something listening' : 'NOT listening'}</div>` +
      (h.orchestrator_body ? `<div>Health reply: ${h.orchestrator_body.slice(0, 300)}</div>` : '');
  } catch (e) { box.textContent = 'Error: ' + e; }
});

document.getElementById('btn-clear-log').addEventListener('click', () => {
  logText = ''; logBox.textContent = 'Nothing run yet.';
});
