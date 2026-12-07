// Adds the done-sound hook to a Claude Code, Cursor or Gemini CLI JSON settings file (macOS).
// Run with the JavaScript that ships with macOS:
//   osascript -l JavaScript merge-json.js <claude|cursor|gemini> <settings file> <command>
// Prints: added | exists | plugin | invalid. Keeps everything else; writes <file>.bak first.

function merge(kind, obj, cmd) {
  if (kind === 'claude' && obj.enabledPlugins && typeof obj.enabledPlugins === 'object' &&
      Object.keys(obj.enabledPlugins).some(k => k.indexOf('done-sound@') === 0 && obj.enabledPlugins[k] === true)) {
    return 'plugin'; // the Claude Code plugin already plays the sound
  }
  if (kind === 'cursor' && obj.version === undefined) obj.version = 1;
  if (typeof obj.hooks !== 'object' || obj.hooks === null) obj.hooks = {};
  const event = { claude: 'Stop', cursor: 'stop', gemini: 'AfterAgent' }[kind];
  const list = Array.isArray(obj.hooks[event]) ? obj.hooks[event] : [];
  const text = JSON.stringify(list);
  if (text.includes('.done-sound') || text.includes('play-done.ps1')) return 'exists';
  if (kind === 'claude') list.push({ hooks: [{ type: 'command', command: cmd, async: true, timeout: 30 }] });
  else if (kind === 'cursor') list.push({ command: cmd });
  else list.push({ matcher: '*', hooks: [{ name: 'done-sound', type: 'command', command: cmd }] });
  obj.hooks[event] = list;
  return 'added';
}

function run(argv) {
  ObjC.import('Foundation');
  const kind = argv[0], path = argv[1], cmd = argv[2];
  const s = $.NSString.stringWithContentsOfFileEncodingError(path, $.NSUTF8StringEncoding, null);
  const raw = s.isNil() ? null : s.js;
  let obj = {};
  if (raw !== null && raw.trim() !== '') {
    try { obj = JSON.parse(raw); } catch (e) { return 'invalid'; }
  }
  const result = merge(kind, obj, cmd);
  if (result === 'added') {
    if (raw !== null) $(raw).writeToFileAtomicallyEncodingError(path + '.bak', true, $.NSUTF8StringEncoding, null);
    $(JSON.stringify(obj, null, 2) + '\n').writeToFileAtomicallyEncodingError(path, true, $.NSUTF8StringEncoding, null);
  }
  return result;
}
