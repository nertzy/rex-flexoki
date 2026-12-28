#!/usr/bin/env node
import { execFileSync } from 'node:child_process';
import { copyFileSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const usage = `Usage: node script/previews.mjs
Render preview/light.png and preview/dark.png from the checked-in themes.
Requires Pi, Rex, and pango-view. Set PI_PACKAGE_DIR for a non-npm Pi install.
Exits 0 on success, 1 on render failure, or 2 for invalid arguments.`;
if (process.argv.length > 2) {
  const help = process.argv.length === 3 && ['-h', '--help'].includes(process.argv[2]);
  (help ? console.log : console.error)(usage);
  process.exit(help ? 0 : 2);
}

const root = fileURLToPath(new URL('../', import.meta.url));
const modes = ['light', 'dark'];
const width = 64;
const sgr = (style, text) => `\x1b[${style}m${text}\x1b[0m`;
const rgb = hex => hex.slice(1).match(/../g).map(pair => parseInt(pair, 16)).join(';');

function readPalette(mode) {
  const source = readFileSync(join(root, 'rex', `rex-flexoki-${mode}`), 'utf8');
  const palette = [];
  const settings = {};
  for (const line of source.trimEnd().split(/\r?\n/)) {
    const [key, value] = line.split(' = ');
    if (key === 'palette') {
      const [index, color] = value.split('=');
      palette[Number(index)] = color;
    } else settings[key] = value;
  }
  return { palette, ...settings };
}

function terminalRows(mode, colors) {
  const label = mode === 'light' ? 97 : 30;
  const inkRow = start => ['red', 'green', 'yellow', 'blue', 'magenta', 'cyan']
    .map((hue, i) => sgr(start + i, hue.padEnd(8))).join('');
  const selected = `38;2;${rgb(colors['selection-foreground'])};48;2;${rgb(colors['selection-background'])}`;
  return [
    `Rex Flexoki / ${mode}`, '',
    sgr(90, '# Review a change'), '$ diff -u old.txt new.txt',
    sgr(36, '@@ service status @@'), sgr(31, '- disconnected'), sgr(32, '+ connected'), '',
    `Normal  ${inkRow(31)}`, `Bright  ${inkRow(91)}`, '',
    [sgr(`${label};41`, ' FAIL '), sgr(`${label};42`, ' PASS '), sgr(`${label};43`, ' WARN ')].join('  '),
    `Drag selection: copy ${sgr(selected, 'this range')} only.`, '',
  ];
}

function conversationRows(pi, themeModule, colors) {
  const user = new pi.UserMessageComponent('Show the `localLinks` filter and check the guide links.');
  const text = ['See the [link guide](https://example.org/links).', '', '```typescript',
    'function localLinks(paths: string[], limit = 12) {',
    '  const local = paths.filter(path => !path.includes("://"));', '  return local.slice(0, limit);', '}', '```'].join('\n');
  const assistant = new pi.AssistantMessageComponent({ role: 'assistant', content: [{ type: 'text', text }], stopReason: 'stop' });
  const bash = pi.createBashToolDefinition(root);
  const edit = pi.createEditToolDefinition(root);
  const tui = { requestRender() {}, terminal: { rows: 40, columns: width } };
  function tool(command, output, partial, isError = false) {
    const card = new pi.ToolExecutionComponent('bash', 'sample', {command}, {}, bash, tui, root);
    card.setArgsComplete();
    card.updateResult({ content: [{ type: 'text', text: output }], isError, durationMs: 300 }, partial);
    return card.render(width);
  }
  const editCard = new pi.ToolExecutionComponent('edit', 'sample-edit', {path: 'links.ts'}, {}, edit, tui, root);
  editCard.setArgsComplete();
  const diff = [
    ' 1 function localLinks(paths: string[], limit = 12) {',
    '     ...',
    '-3   return local.slice(0, 8);',
    '+3   return local.slice(0, limit);',
    ' 4 }',
  ].join('\n');
  editCard.updateResult({ content: [{ type: 'text', text: 'Successfully replaced 1 block(s) in links.ts.' }], details: { diff, firstChangedLine: 3 }, isError: false, durationMs: 300 }, false);
  const editor = new pi.CustomEditor(tui, themeModule.getEditorTheme(), {}, { paddingX: 1 });
  editor.borderColor = themeModule.theme.getThinkingBorderColor('medium');
  editor.focused = true;
  editor.setText('Add a test for the missing appendix link.');
  const sampleHome = process.env.HOME || process.env.USERPROFILE || '/home/user';
  const session = {
    model: { id: 'model', provider: 'provider', reasoning: true, contextWindow: 200000 },
    state: { model: { id: 'model', provider: 'provider', reasoning: true, contextWindow: 200000 }, thinkingLevel: 'medium' },
    sessionManager: {
      getCwd: () => join(sampleHome, 'docs', 'guide'),
      getSessionName: () => undefined,
      getEntryCount: () => 1,
      getSessionId: () => 'preview',
      getLeafId: () => 'leaf',
      getEntries: () => [{ type: 'usage', usage: { input: 1800, output: 420, cacheRead: 0, cacheWrite: 0, cost: { total: 0 } } }],
    },
    modelRuntime: { isUsingSubscription: () => false },
    getContextUsage: () => ({ percent: 14.2, contextWindow: 200000 }),
  };
  const footerData = {
    getGitBranch: () => 'main',
    getAvailableProviderCount: () => 1,
    getExtensionStatuses: () => new Map(),
  };
  const footer = new pi.FooterComponent(session, footerData);
  footer.setAutoCompactEnabled(false);
  const cursor = `38;2;${rgb(colors['cursor-text'])};48;2;${rgb(colors['cursor-color'])}`;
  const promptRows = editor.render(width).map(line => line
    .replaceAll('\x1b_pi:c\x07', '')
    .replace(/\x1b_pi:fc\x07(.*?)\x1b_pi:\/fc\x07/g, (_, cell) => sgr(cursor, cell)));
  return [...user.render(width), ...assistant.render(width),
    ...editCard.render(width),
    ...tool('./check-links guide.md', 'Checking quick-start.md…', true),
    ...tool('./check-links guide.md', 'All local links passed.', false),
    ...tool('./check-links draft.md', 'Missing target: appendix.md', false, true),
    '', ...promptRows, ...footer.render(width)];
}

// Rex serializes terminal cells as styled inline divs. Preserve only the styles
// this sample uses; fail rather than silently painting a new style incorrectly.
function pangoMarkup(capture, colors) {
  const color = value => {
    const index = /^var\(--vt-palette-(\d+)\)$/.exec(value);
    if (index && colors.palette[index[1]]) return colors.palette[index[1]];
    const rgb = /^rgb\((\d+), (\d+), (\d+)\)$/.exec(value);
    if (rgb) return '#' + rgb.slice(1).map(n => (+n).toString(16).padStart(2, '0')).join('');
    throw new Error(`Unknown Rex color: ${value}`);
  };
  return capture.trimEnd().replace(/<a href="[^"]*">|<\/a>/g, '').replaceAll('</div>', '</span>').replace(/<div style="([^"]*)">/g, (_, styles) => {
    let fg, bg, inverted = false;
    const attrs = [];
    for (const style of styles.split(';').filter(Boolean)) {
      const [key, value] = style.trim().split(': ');
      if (key === 'color') fg = color(value);
      else if (key === 'background-color') bg = color(value);
      else if (style.trim() === 'filter: invert(100%)') inverted = true;
      else if (style.trim() === 'font-weight: bold') attrs.push('weight="bold"');
      else if (style.trim() === 'text-decoration-line: underline') attrs.push('underline="single"');
      else if (!['display', 'font-family', 'white-space', 'text-decoration-style'].includes(key)) throw new Error(`Unknown Rex style: ${style}`);
    }
    if (inverted) [fg, bg] = [bg ?? colors.background, fg ?? colors.foreground];
    if (fg) attrs.push(`foreground="${fg}"`);
    if (bg) attrs.push(`background="${bg}"`);
    return `<span ${attrs.join(' ')}>`;
  });
}

function captureRows(rows, work) {
  const frame = join(work, 'sample.ansi');
  writeFileSync(frame, rows.join('\n'));
  const rex = (...args) => execFileSync('rex', args, {encoding: 'utf8'});
  const session = JSON.parse(rex('new', 'flexoki-preview', '--keep-open', '--shell=none', '--json', '--', '/bin/cat', frame));
  const id = session.session_id;
  try {
    const block = session.initial_windows[0].block_ids[0];
    rex('wait', '-s', id, '--for', '10s', block);
    return rex('capture', '-s', id, '-b', block, '--format=html', '--trim');
  } finally {
    rex('kill', id);
  }
}

const work = mkdtempSync(join(tmpdir(), 'rex-flexoki-previews-'));
try {
  // Use Pi's real components with an isolated theme directory. No model or shell tool runs.
  process.env.PI_CODING_AGENT_DIR = work;
  process.env.PI_HYPERLINKS = '1'; // Match Rex even when launched from another terminal.
  process.env.COLORTERM = 'truecolor';
  process.env.FORCE_COLOR = '3';
  delete process.env.NO_COLOR;
  const pkg = process.env.PI_PACKAGE_DIR ?? join(execFileSync('npm', ['root', '-g'], {encoding: 'utf8'}).trim(), '@earendil-works/pi-coding-agent');
  const load = path => import(pathToFileURL(resolve(pkg, 'dist', path)));
  const pi = await load('index.js');
  // initTheme silently falls back to Pi's system theme. Render the exact file or fail.
  const themeModule = await load('modes/interactive/theme/theme.js');
  for (const mode of modes) {
    const colors = readPalette(mode);
    themeModule.setThemeInstance(themeModule.loadThemeFromPath(join(root, 'pi', `rex-flexoki-${mode}.json`), 'truecolor'));
    const rows = [...terminalRows(mode, colors), ...conversationRows(pi, themeModule, colors)];
    const capture = captureRows(rows, work);
    if (!capture.includes(`Rex Flexoki / ${mode}`) || !capture.includes('Missing target: appendix.md') || !capture.includes('Add a test for the missing appendix link.')) {
      throw new Error(`Incomplete ${mode} terminal capture`);
    }
    const markup = join(work, `${mode}.pango`);
    writeFileSync(markup, pangoMarkup(capture, colors));
    // Overlap fractional line boxes by a pixel so adjacent cell fills meet cleanly.
    execFileSync('pango-view', ['--no-display', '--pixels', '--spacing=-1', '--font=Lilex, monospace 18', '--margin=16',
      `--foreground=${colors.foreground}`, `--background=${colors.background}`, '--markup', '-o', join(work, `${mode}.png`), markup], {stdio: 'inherit'});
  }
  for (const mode of modes) copyFileSync(join(work, `${mode}.png`), join(root, 'preview', `${mode}.png`));
} finally {
  rmSync(work, {recursive: true, force: true});
}
