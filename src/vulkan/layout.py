# layout.py SPVASM CXX FLAGS... : fails unless renderer.slang's Scene mirror has renderer.h's member offsets
import re, subprocess, sys, tempfile, os
text = open(sys.argv[1]).read()
names = dict(re.findall(r'OpMemberName %fcpt_Scene_natural (\d+) "(\w+)"', text))
offsets = dict(re.findall(r'OpMemberDecorate %fcpt_Scene_natural (\d+) Offset (\d+)', text))
lines = ''.join(f'    std::printf("{names[k]} %zu\\n", offsetof(Scene, {names[k]}));\n' for k in sorted(names, key=int))
with tempfile.TemporaryDirectory() as d:
    source, program = os.path.join(d, 'layout.cpp'), os.path.join(d, 'layout')
    open(source, 'w').write('#include "shaders/renderer.h"\n#include <cstddef>\n#include <cstdio>\nint main() {\n'
                            + lines + '}\n')
    subprocess.run([sys.argv[2], *sys.argv[3:], source, '-o', program], check=True)
    host = dict(line.split() for line in subprocess.run([program], capture_output=True, text=True).stdout.splitlines())
wrong = [f'{names[k]}: renderer.h {host[names[k]]}, renderer.slang {offsets[k]}' for k in names
         if host[names[k]] != offsets[k]]
if wrong or not names: sys.exit('Scene layout differs:\n' + '\n'.join(wrong or ['no Scene in the SPIR-V']))
