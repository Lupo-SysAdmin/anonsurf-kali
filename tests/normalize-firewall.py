#!/usr/bin/env python3
"""Ignore only an absent versus completely empty default NAT table.

iptables-restore materializes this empty table on stop; its presence alone
changes neither rules nor policies. Preserve every custom chain/rule verbatim.
"""
import sys

def normalize(text):
    empty_nat = {
        ':PREROUTING ACCEPT [0:0]', ':INPUT ACCEPT [0:0]',
        ':OUTPUT ACCEPT [0:0]', ':POSTROUTING ACCEPT [0:0]',
    }
    lines = text.splitlines()
    result = []
    index = 0
    while index < len(lines):
        if lines[index] == '*nat':
            end = lines.index('COMMIT', index)
            if set(lines[index + 1:end]) == empty_nat and end-index == 5:
                index = end + 1
                continue
        result.append(lines[index])
        index += 1
    return '\n'.join(result) + '\n'

if __name__ == '__main__':
    sys.stdout.write(normalize(sys.stdin.read()))
