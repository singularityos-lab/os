import json
import os
import re
import sys

vendor = sys.argv[1]
names = {}
with open(sys.argv[2], encoding='utf-8') as table:
    for line in table:
        parts = line.rstrip('\n').split('\t')
        if len(parts) == 2:
            names[parts[0]] = parts[1]

links = {'gtk-4': 'sit-1'}
system_deps = {'gtk4': 'sit-1', 'gtk4-wayland': 'sit-1-wayland', 'gtk4-x11': 'sit-1-x11',
               'gtk4-unix-print': 'sit-1-unix-print'}
extern_fn = re.compile(r'^(\s*)pub fn (_?g[dst]k_\w+)\(', re.M)
link_attr = re.compile(r'#\[link\(name = "([^"]+)"\)\]')
dep_name = re.compile(r'^(name\s*=\s*)"(gtk4[\w-]*)"', re.M)

for crate in sorted(os.listdir(vendor)):
    if not re.match(r'(gtk4|gdk4|gsk4)(-\w+)?-sys', crate):
        continue
    root = os.path.join(vendor, crate)
    touched = False

    manifest = os.path.join(root, 'Cargo.toml')
    text = open(manifest, encoding='utf-8').read()
    moved = dep_name.sub(lambda m: m.group(1) + '"' + system_deps.get(m.group(2), m.group(2)) + '"', text)
    if moved != text:
        open(manifest, 'w', encoding='utf-8').write(moved)
        touched = True

    source = os.path.join(root, 'src', 'lib.rs')
    text = open(source, encoding='utf-8').read()
    moved = link_attr.sub(lambda m: '#[link(name = "' + links.get(m.group(1), m.group(1)) + '")]', text)
    moved = extern_fn.sub(lambda m: '{0}#[link_name = "{1}"]\n{0}pub fn {2}('.format(
        m.group(1), names.get(m.group(2), m.group(2).replace(m.group(2).lstrip('_')[:4], 'sit_', 1)), m.group(2)), moved)
    if moved != text:
        open(source, 'w', encoding='utf-8').write(moved)
        touched = True

    checksum = os.path.join(root, '.cargo-checksum.json')
    if touched and os.path.exists(checksum):
        data = json.load(open(checksum, encoding='utf-8'))
        data['files'] = {}
        json.dump(data, open(checksum, 'w', encoding='utf-8'))
        print('moved {} to SIT'.format(crate))
