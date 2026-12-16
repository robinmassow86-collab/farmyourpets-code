#!/usr/bin/env python3
"""Ersetzt das Godot-Icon im exportierten Windows-Exe durch icon.png (ohne rcedit/wine).
Die RT_ICON-Einträge werden direkt überschrieben (PNG passt immer in den alten Platz).
usage: patch_icon.py <exe> <icon.png>"""
import sys, io, struct
import pefile
from PIL import Image

exe, png = sys.argv[1], sys.argv[2]
pe = pefile.PE(exe, fast_load=False)
data = bytearray(open(exe, "rb").read())
src = Image.open(png).convert("RGBA")

res = {e.id: e for e in pe.DIRECTORY_ENTRY_RESOURCE.entries if e.id is not None}
icons = {}
for e2 in res[3].directory.entries:
    e3 = e2.directory.entries[0]
    icons[e2.id] = e3.data.struct
grp = res[14].directory.entries[0].directory.entries[0].data.struct
goff = pe.get_offset_from_rva(grp.OffsetToData)
count = struct.unpack_from("<H", data, goff + 4)[0]
for k in range(count):
    p = goff + 6 + k * 14
    w, h = data[p], data[p + 1]
    w = w or 256
    h = h or 256
    iid = struct.unpack_from("<H", data, p + 12)[0]
    buf = io.BytesIO()
    src.resize((w, h), Image.NEAREST).save(buf, "PNG", optimize=True)
    b = buf.getvalue()
    st = icons[iid]
    if len(b) > st.Size:
        raise SystemExit("Icon %dx%d zu gross (%d > %d)" % (w, h, len(b), st.Size))
    off = pe.get_offset_from_rva(st.OffsetToData)
    data[off:off + st.Size] = b + b"\0" * (st.Size - len(b))
    # Größe im Daten-Eintrag und in der Gruppe nachziehen
    struct.pack_into("<I", data, st.get_file_offset() + 4, len(b))
    struct.pack_into("<I", data, p + 8, len(b))
    data[p + 4:p + 8] = struct.pack("<HH", 1, 32)
open(exe, "wb").write(data)
print("Icon ersetzt:", count, "Groessen")
