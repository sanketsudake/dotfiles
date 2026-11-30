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
import { realpathSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const [cli, agentDir, skill] = process.argv.slice(2);
const sdk = await import(new URL('../index.js', pathToFileURL(realpathSync(cli))));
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
const plan = { type: 'tool_call', toolName: 'plannotator_submit_plan', input: { filePath: 'plan.md' }, toolCallId: 'plan' };
runtime.getAllTools = () => [{ name: plan.toolName, sourceInfo: { baseDir: agentDir } }];
assert.equal((await runner.emitToolCall(plan)).block, true, 'headless plan submission must be blocked');
const event = { type: 'tool_call', toolName: 'bash', input: { command: 'sudo example' }, toolCallId: 'fixture' };
assert.equal((await runner.emitToolCall(event)).block, true, 'unattended call must be blocked');
for (const choice of ['Yes', 'No', undefined]) {
  let prompts = 0;
  runner.setUIContext({ select: async () => { prompts++; return choice; } });
  const result = await runner.emitToolCall(event);
  assert.equal(prompts, 1);
  assert.equal(Boolean(result?.block), choice !== 'Yes');
}
assert.equal((await runner.emitToolCall(plan)).block, true, 'plan submission needs the bundled review UI');
writeFileSync(path.join(agentDir, 'plannotator.html'), '<html></html>');
assert.equal((await runner.emitToolCall(plan))?.block, undefined, 'interactive submission must reach Plannotator');
console.log('Pi loaded the shared instructions and browser skill. Shell and plan approval checks passed.');
JS
