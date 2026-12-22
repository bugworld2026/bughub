// DBUG IPO Installer — plain-words frontend, v2.2 fork + hierarchy.
// Root .bughub = top/most senior dominant; otherwise the top project
// folder's Orchestrator is dominant and flat sibling pairs are subsidiaries
// deferring up. Seniority declared at install is a proposal, not yet
// confirmed by Dbug — flagged wherever shown. No paid prompts, ever.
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

function options() {
  return {
    fork: document.querySelector('input[name="fork"]:checked').value,
    userName: document.getElementById('user-name').value,
    envValue: document.getElementById('env-value').value,
    location: document.getElementById('location').value,
    projectName: document.getElementById('project-name').value,
    instances: Math.max(2, Math.min(10, parseInt(document.getElementById('instances').value, 10) || 2)), // scenario two minimum two embedded (2-10)
    projectPath: '',
  };
}

function deletePhrase() {
  return options().fork === 'root' ? 'DELETE IPO REGIME' : 'DELETE BUGWORLD PROJECT';
}

function refreshDeleteWording() {
  const phrase = deletePhrase();
  document.getElementById('delete-confirm').placeholder = phrase;
  document.getElementById('delete-explain').textContent = options().fork === 'root'
    ? 'This deletes the root pair (dbug and .bughub at the root) — nothing else. Type the exact words to go ahead:'
    : 'This deletes the whole project tree at the location and name above — nothing else. Type the exact words to go ahead:';
}
document.querySelectorAll('input[name="fork"]').forEach((r) =>
  r.addEventListener('change', refreshDeleteWording));
refreshDeleteWording();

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
  const phrase = deletePhrase();
  if (confirmation.trim() !== phrase) {
    alert('Type exactly: ' + phrase);
    return;
  }
  setBusy(true); log('— Running delete script… —');
  try {
    const r = await invoke('run_script', { script: 'delete', confirmation, options: options() });
    log(`— Delete finished, exit ${r.exit_code}, success: ${r.success} —`);
  } catch (e) { log('Error: ' + e); }
  setBusy(false);
});

document.getElementById('btn-install').addEventListener('click', async () => {
  const confirmation = document.getElementById('install-confirm').value;
  if (!document.getElementById('yes-tick').checked) {
    alert('Tick the YES box first.');
    return;
  }
  if (confirmation.trim() !== 'INITIALIZE IPO REGIME') {
    alert('Type exactly: INITIALIZE IPO REGIME');
    return;
  }
  setBusy(true); log('— Running installer… —');
  try {
    const r = await invoke('run_script', { script: 'install', confirmation, options: options() });
    log(`— Installer finished, exit ${r.exit_code}, success: ${r.success} —`);
    const g = document.getElementById('guid-results');
    if (r.guid_ba || r.guid_ca) {
      // Node type follows the GUID_BA characters (Dbug, 2026-12-16):
      // uppercase present => superid node; all digits (very unlikely)
      // => id node; every other mix is undefined yet (OPEN, flagged
      // for a ruling before the 2026-12-22 hard-lock).
      let nodeType = '';
      if (r.guid_ba) {
        if (/[A-Z]/.test(r.guid_ba)) nodeType = 'superid node (uppercase present)';
        else if (/^[0-9]+$/.test(r.guid_ba)) nodeType = 'id node (all digits)';
        else nodeType = 'node type undefined for this character mix (open — flagged)';
      }
      g.innerHTML = `<div class="ok">Public codes from the log:\n  GUID_BA: ${r.guid_ba || '(not found in log)'}${nodeType ? ' — ' + nodeType : ''}\n  GUID_CA: ${r.guid_ca || '(not found in log)'}</div>`;
    }
  } catch (e) { log('Error: ' + e); }
  setBusy(false);
});

document.getElementById('btn-hierarchy').addEventListener('click', async () => {
  const box = document.getElementById('hierarchy-results');
  box.textContent = 'Checking (read-only)…';
  try {
    const h = await invoke('hierarchy_check', { options: options() });
    const declared = h.declared.map((d) => `  ${d.pair_folder}\n    ${d.declared}`).join('\n');
    box.textContent =
      `Hierarchy check for ${h.target}` +
      (h.exit_code === null ? '' : ` (exit ${h.exit_code})`) +
      `\n${h.report.trim()}\nDeclared at install (proposal, not yet confirmed by Dbug):\n${declared}`;
  } catch (e) { box.textContent = 'Error: ' + e; }
});

document.getElementById('btn-machine-scan').addEventListener('click', async () => {
  const box = document.getElementById('machine-scan-results');
  box.textContent = 'Scanning (read-only, bounded)…';
  try {
    const r = await invoke('machine_scan');
    box.textContent = r.report.trim() +
      (r.exit_code === null ? '' : `\n(exit ${r.exit_code})`);
  } catch (e) { box.textContent = 'Error: ' + e; }
});

document.getElementById('btn-health').addEventListener('click', async () => {
  const box = document.getElementById('health-results');
  box.textContent = 'Checking…';
  try {
    const h = await invoke('check_health', { instances: options().instances });
    box.innerHTML =
      `<div>Bugworld ${h.bugworld_year} (Orchestrator ports end ${String(h.bugworld_year).slice(-2)})</div>` +
      h.entries.map((e) =>
        `<div class="${e.ok ? 'ok' : 'bad'}">${e.label} on ${e.port}: ${e.ok ? 'OK' : 'not answering'} — ${e.role}</div>`
      ).join('');
  } catch (e) { box.textContent = 'Error: ' + e; }
});

document.getElementById('btn-clear-log').addEventListener('click', () => {
  logText = ''; logBox.textContent = 'Nothing run yet.';
});
