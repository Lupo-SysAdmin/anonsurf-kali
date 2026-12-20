#!/usr/bin/env python3
"""Fetch an explicit artifact from the dedicated QA guest."""
import base64
import sys
from pathlib import Path
from qa_guest import call

handle = call('guest-file-open', {'path': sys.argv[1], 'mode': 'rb'})
try:
    with Path(sys.argv[2]).open('wb') as output:
        while True:
            chunk = call('guest-file-read', {'handle': handle, 'count': 49152})
            output.write(base64.b64decode(chunk.get('buf-b64', '')))
            if chunk['eof']:
                break
finally:
    call('guest-file-close', {'handle': handle})
