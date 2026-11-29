#!/usr/bin/env bash
# Exercise the installed Pi extension runner without executing a shell command.
set -euo pipefail
if ! command -v pi >/dev/null; then
  echo "skip: Pi CLI is not installed"
  exit 0
fi

repo="$(cd "$(dirname "$0")/.." && pwd)"
agent_dir="$(mktemp -d)"
trap 'rm -rf "$agent_dir"' EXIT
ln -s "$repo/packages/agents/AGENTS.md" "$agent_dir/AGENTS.md"
ln -s "$repo/packages/pi/extensions" "$agent_dir/extensions"

node --input-type=module - "$(command -v pi)" "$agent_dir" "$repo/skills/attach-helium" <<'JS'
import assert from 'node:assert/strict';
import { realpathSync } from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const [cli, agentDir, skill] = process.argv.slice(2);
const dist = path.dirname(realpathSync(cli));
const sdk = await import(pathToFileURL(path.join(dist, 'index.js')));
const loader = new sdk.DefaultResourceLoader({
  cwd: agentDir,
  agentDir,
  settingsManager: sdk.SettingsManager.inMemory(),
  additionalSkillPaths: [skill],
});
await loader.reload();
const { extensions, errors, runtime } = loader.getExtensions();
assert.deepEqual(errors, []);
assert.ok(loader.getAgentsFiles().agentsFiles.some(file => file.path === path.join(agentDir, 'AGENTS.md')));
assert.ok(loader.getSkills().skills.some(skill => skill.name === 'attach-helium'));
const gate = extensions.find(extension => extension.path.endsWith('/permission-gate.ts'));
assert.ok(gate, 'permission gate was not loaded');
const runner = new sdk.ExtensionRunner([gate], runtime, agentDir, {}, {});
const event = { type: 'tool_call', toolName: 'bash', input: { command: 'sudo example' }, toolCallId: 'fixture' };
assert.equal((await runner.emitToolCall(event)).block, true, 'unattended call must be blocked');
for (const choice of ['Yes', 'No', undefined]) {
  let prompts = 0;
  runner.setUIContext({ select: async () => { prompts++; return choice; } });
  const result = await runner.emitToolCall(event);
  assert.equal(prompts, 1);
  assert.equal(Boolean(result?.block), choice !== 'Yes');
}
console.log('Pi loaded shared instructions, the browser skill and its approval gate. All four approval cases passed.');
JS
