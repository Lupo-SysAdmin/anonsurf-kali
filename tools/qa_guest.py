#!/usr/bin/env python3
"""Run a script in the disposable AnonSurf QA guest, never a libvirt domain."""
import argparse
import base64
import json
import socket
import sys
import time
from pathlib import Path

SOCKET = '/tmp/anonsurf-kali-qa/agent.sock'

def call(command, arguments=None):
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(30)
        client.connect(SOCKET)
        client.sendall((json.dumps({'execute': command, 'arguments': arguments or {}})+'\n').encode())
        with client.makefile('rb') as stream:
            while line := stream.readline():
                response = json.loads(line)
                if 'error' in response:
                    raise RuntimeError(response['error'])
                if 'return' in response:
                    return response['return']
    raise RuntimeError('Guest disconnected')

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('script', type=Path)
    parser.add_argument('--timeout', type=int, default=1800)
    args = parser.parse_args()
    result = call('guest-exec', {'path': '/bin/bash', 'arg': ['-s'],
        'input-data': base64.b64encode(args.script.read_bytes()).decode(), 'capture-output': True})
    deadline = time.monotonic() + args.timeout
    while time.monotonic() < deadline:
        status = call('guest-exec-status', {'pid': result['pid']})
        if status.get('exited'):
            for field, stream in [('out-data', sys.stdout.buffer), ('err-data', sys.stderr.buffer)]:
                if status.get(field):
                    stream.write(base64.b64decode(status[field]))
            return status.get('exitcode', 1)
        time.sleep(2)
    raise TimeoutError('Guest operation still running; inspect it before retrying')

if __name__ == '__main__':
    sys.exit(main())
