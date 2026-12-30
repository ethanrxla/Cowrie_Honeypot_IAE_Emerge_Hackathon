"""Run the external pytest suite with synthetic accounts and a disposable loopback listener."""
import os, subprocess, sys, tempfile
from pathlib import Path
here = Path(__file__).resolve().parent
bridge, engine, config = (Path(x).resolve() for x in sys.argv[1:4])
if any((x.startswith(('--honeypot', '--clean-pi')) for x in sys.argv[4:])):
    raise SystemExit('Loopback target is fixed')
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    key = root / 'key'
    subprocess.run(['ssh-keygen', '-q', '-t', 'ed25519', '-N', '', '-f', str(key)], check=True)
    db = root / 'userdb.txt'
    db.write_text('root:x:fixture\n')
    profile = root / 'site.toml'
    text = config.read_text().replace('0.0.0.0', '127.0.0.1').replace('enabled = false', 'enabled = true', 1).replace('port = 2322', 'port = 0').replace('host_key = ""', f'host_key = "{key.as_posix()}"').replace('etc/userdb.txt', db.as_posix()).replace('backend = "ollama"', 'backend = "disabled"')
    assert 'port = 0' in text and 'address = "127.0.0.1"' in text and ('quarantine_dir = ""' in text)
    import tomllib
    parsed = tomllib.loads(text)
    assert parsed['ssh']['address'] == '127.0.0.1' and parsed['ssh']['port'] == 0
    assert parsed['llm']['backend'] == 'disabled' and (not parsed['discord']['enabled'])
    assert parsed['honeypot']['quarantine_dir'] == '' and parsed['honeypot']['userdb'] == db.as_posix()
    profile.write_text(text)
    env = {k: v for k, v in os.environ.items() if not k.startswith(('AWS_', 'PYTEST_', 'SVCD_', 'COWRIE_'))}
    env['SVCD_METRICS'] = str(root / 'metrics.jsonl')
    env['PYTHONUTF8'] = '1'
    with subprocess.Popen([bridge, engine, profile], cwd=root, stdout=subprocess.PIPE, env=env) as server:
        try:
            port = int(server.stdout.readline())
            assert port > 1024 and port not in (2222, 22022)
            import paramiko
            with paramiko.SSHClient() as client:
                client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
                client.connect('127.0.0.1', port=port, username='root', password='fixture', allow_agent=False, look_for_keys=False, timeout=5)

                def run(command):
                    _, stdout, _ = client.exec_command(command, timeout=5)
                    return stdout.read().strip()
                assert run('cd /tmp; pwd') == b'/tmp'
                assert run('pwd') == b'/root'
                run('export CHANNEL_TEST=leak')
                assert run('echo $CHANNEL_TEST') == b''
            rc = subprocess.run([sys.executable, '-m', 'pytest', '-q', '-p', 'no:cacheprovider', '--tb=short', '--honeypot', '127.0.0.1', '--honeypot-port', str(port), '--honeypot-user', 'root', '--honeypot-pass', 'fixture'] + sys.argv[4:], cwd=here.parent / 'tests/red_team', env=env, timeout=240)
            sys.exit(rc.returncode)
        finally:
            server.kill()
