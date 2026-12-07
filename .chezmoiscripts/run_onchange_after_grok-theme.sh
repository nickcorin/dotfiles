#!/bin/sh
set -eu

config="${HOME}/.grok/config.toml"
[ -f "$config" ] || exit 0

python3 - "$config" << 'PY'
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()
lines = text.splitlines(keepends=True)
out = []
section = None
saw_ui = False
saw_features = False

def key_is(line, name):
    body = line.split("#", 1)[0].strip()
    return body.startswith(name) and "=" in body

for line in lines:
    header = line.strip()
    if header.startswith("[") and header.endswith("]"):
        section = header
        out.append(line)
        if section == "[ui]":
            out.append('theme = "terminal"\n')
            saw_ui = True
        elif section == "[features]":
            out.append("terminal_theme = true\n")
            saw_features = True
        continue
    if section == "[ui]" and key_is(line, "theme"):
        continue
    if section == "[features]" and key_is(line, "terminal_theme"):
        continue
    out.append(line)

if not saw_ui or not saw_features:
    if out and not out[-1].endswith("\n"):
        out[-1] += "\n"
if not saw_ui:
    out.append('\n[ui]\ntheme = "terminal"\n')
if not saw_features:
    out.append("\n[features]\nterminal_theme = true\n")

updated = "".join(out)
if updated != text:
    path.write_text(updated)
PY
