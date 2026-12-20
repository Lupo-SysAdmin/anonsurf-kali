#!/usr/bin/env python3
"""Copy an explicit local artifact into the disposable QA guest."""
import base64
import sys
from pathlib import Path
from qa_guest import call

handle = call('guest-file-open', {'path': sys.argv[2], 'mode': 'wb'})
try:
    with Path(sys.argv[1]).open('rb') as source:
        while chunk := source.read(49152):
            result = call('guest-file-write', {'handle': handle, 'buf-b64': base64.b64encode(chunk).decode()})
            if result['count'] != len(chunk):
                raise IOError('Short guest write')
finally:
    call('guest-file-close', {'handle': handle})
