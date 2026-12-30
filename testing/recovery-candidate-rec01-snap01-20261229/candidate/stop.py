from prepare import *
import sys
d=Path(sys.argv[1]).resolve(strict=True)
check((d/'.running').is_file() and (d/'trial.json').is_file(),'No managed trial')
with (d/'.stop').open('x') as f:f.write('save and stop')
print('Stop requested. Wait for the launcher to report a clean flush before backups.')
