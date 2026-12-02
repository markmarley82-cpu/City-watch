#!/usr/bin/env python3
"""Copies the Watch oath, word for word, from the browser game's file into
godot/data/oath.txt so exported builds (Windows, web) carry it. Run by the
build scripts; never edit oath.txt by hand."""
import os, re, json
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
src = open(os.path.join(root, 'dist/watch-oath/watch-oath.js'), encoding='utf-8').read()
m = re.search(r'const oath = ("(?:[^"\\]|\\.)*");', src)
text = json.loads(m.group(1).replace("\\'", "'"))
open(os.path.join(root, 'godot/data/oath.txt'), 'w', encoding='utf-8').write(text + '\n')
print('oath.txt:', len(text), 'characters')
