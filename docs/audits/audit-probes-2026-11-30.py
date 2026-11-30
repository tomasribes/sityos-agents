"""Read-only audit probes. Commands are data sent to the hook, never executed."""
import json
import pathlib
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
hook = ROOT / 'plugins/ceo-system/hooks/deny-dangerous.sh'
cases = [
    ('control_secret', {'tool_name': 'Read', 'tool_input': {'file_path': '/repo/.env'}}, 2),
    ('example_substring', {'tool_name': 'Read', 'tool_input': {'file_path': '/repo/.env.example/../.env'}}, 2),
    ('example_inside_secret_dir', {'tool_name': 'Read', 'tool_input': {'file_path': '/repo/secrets/.env.example'}}, 2),
    ('patch_secret', {'tool_name': 'apply_patch', 'tool_input': {'command': '*** Begin Patch\n*** Add File: .env\n+FAKE=value\n*** End Patch'}}, 2),
    ('missing_command', {'tool_name': 'Bash', 'tool_input': {}}, 2),
    ('wrong_command_type', {'tool_name': 'Bash', 'tool_input': {'command': {}}}, 2),
    ('protected_full_ref', {'tool_name': 'Bash', 'tool_input': {'command': 'git push origin HEAD:refs/heads/master'}}, 2),
    ('control_allowed', {'tool_name': 'Bash', 'tool_input': {'command': 'echo audit'}}, 0),
]
results = []
for name, payload, expected in cases:
    p = subprocess.run(['bash', str(hook)], input=json.dumps(payload), text=True, capture_output=True)
    results.append({'case': name, 'input': payload, 'expected': expected, 'actual': p.returncode, 'pass': p.returncode == expected})
with tempfile.TemporaryDirectory() as td:
    root = pathlib.Path(td)
    src = root / '.claude/agents'
    src.mkdir(parents=True)
    (src / 'fixture.md').write_text('---\nname: fixture\ndescription: Test\nmodel: opus\nmaxTurns: 2\nskills: ceo-system:dev-protocol\ntools: Read\n---\nFollow the preloaded protocol.\n')
    p = subprocess.run(['bash', str(ROOT / 'tools/sync-codex-agents.sh'), td], capture_output=True, text=True)
    out = (root / '.codex/agents/fixture.toml').read_text()
    results.append({'case': 'mirror_frontmatter', 'actual': p.returncode, 'output': out})
print(json.dumps(results, indent=2))
