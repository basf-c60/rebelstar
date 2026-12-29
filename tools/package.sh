#!/bin/sh
# Build the Rebelstar disassembly release from the tape image.
# Usage: sh tools/package.sh [TAPE [TAPE2]]   (defaults: tape/rebelstar.tzx and tape/rebelstar2.tzx, the 2 Players tape;
# without the second tape the 2 Players snapshot work/two/r2.z80 must already exist)
set -e
cd "$(dirname "$0")/.."
TAPE=${1:-tape/rebelstar.tzx}
TAPE2=${2:-tape/rebelstar2.tzx}
OUT=out/rebelstar-disassembly
mkdir -p work
if [ ! -f work/loaded.z80 ]; then
  tap2sna.py -c finish-tape=1 "$TAPE" work/loaded.z80
fi
mkdir -p work/two
if [ ! -f work/two/r2.z80 ] && [ -f "$TAPE2" ]; then
  tap2sna.py -c finish-tape=1 "$TAPE2" work/two/r2.z80
fi
python3 -I -c "
from skoolkit.snapshot import Snapshot
s = Snapshot.get('work/loaded.z80')
open('work/mem.bin', 'wb').write(bytes(s.memory[0:65536]))
"
rm -rf "$OUT" "$OUT.zip"
mkdir -p "$OUT"
python3 -I tools/gen_text_notes.py
python3 -I tools/gen_data_notes.py
python3 -I tools/build.py
python3 -I tools/render.py
python3 -I tools/pages.py
python3 -I tools/counts.py
skool2html.py -q -d "$OUT/html" sources/rebelstar.skool > work/html.log 2>&1 || { cat work/html.log; exit 1; }
skool2asm.py -H sources/rebelstar.skool > "$OUT/rebelstar.asm" 2> work/asm.log
skool2asm.py sources/rebelstar.skool > work/rebelstar-dec.asm 2>> work/asm.log
skool2ctl.py sources/rebelstar.skool > "$OUT/rebelstar.ctl"
cp sources/rebelstar.skool sources/*.ref sources/rebelstar.css sources/rebelstar.js "$OUT/"
skool2bin.py sources/rebelstar.skool work/rebuilt.bin > work/bin.log 2>&1
python3 -I -c "
a = open('work/rebuilt.bin','rb').read(); m = open('work/mem.bin','rb').read()
print('byte-identical rebuild:', a == m[24700:24700+len(a)] and len(a) == 40835, len(a))
" | tee work/check.txt
python3 -I tools/asmcheck.py | tee -a work/check.txt
echo "HTML errors: $(grep -ci 'error' work/html.log)" | tee -a work/check.txt
mkdir -p "$OUT/work/obs" "$OUT/tools" "$OUT/sources"
cp work/obs/*.txt "$OUT/work/obs/"
cp work/aireach.json work/airoutes.json work/costgrids.pkl "$OUT/work/"
cp -r sources/images "$OUT/sources/"
cp sources/rebelstar.skool sources/*.ref sources/rebelstar.css sources/rebelstar.js "$OUT/sources/"
cp tools/*.py tools/package.sh "$OUT/tools/"
mkdir -p "$OUT/tools/strategies" "$OUT/notes"
cp tools/strategies/*.py "$OUT/tools/strategies/"
cp notes/*.ctl "$OUT/notes/"
cp README.md "$OUT/" 2>/dev/null || true
md5sum work/rebuilt.bin | tee -a work/check.txt
(cd out && zip -qr rebelstar-disassembly.zip rebelstar-disassembly)
echo "Packaged $OUT.zip"
