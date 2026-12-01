"""Run archived directed stimuli and the new exhaustive RTL regression using Icarus Verilog."""
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / 'build' / 'simulation'
SOURCES = sorted((ROOT / 'rtl').glob('*.v')) + sorted((ROOT / 'baseline').glob('*.v'))
TOPS = {
    'tb_ALU_8bit': 'tb/directed/tb_ALU_8bit.v',
    'tb_CLA_8bit_Optimized': 'tb/directed/tb_CLA.v',
    'tb_LogicUnit_8bit': 'tb/directed/tb_logic_unit.v',
    'tb_WallaceTreeMultiplier_8bit': 'tb/directed/tb_WallaceTreeMultiplier_8bit.v',
    'tb_regression': 'tb/tb_regression.sv',
}

def main():
    if not shutil.which('iverilog') or not shutil.which('vvp'):
        sys.exit('Install Icarus Verilog and add iverilog and vvp to PATH.')
    BUILD.mkdir(parents=True, exist_ok=True)
    for top, tb in TOPS.items():
        output = BUILD / (top + '.vvp')
        print(f'Running {top}', flush=True)
        subprocess.run(['iverilog', '-g2012', '-Wall', '-s', top, '-o', str(output),
                        *map(str, SOURCES), str(ROOT / tb)], check=True, cwd=ROOT)
        subprocess.run(['vvp', '-n', str(output)], check=True, cwd=ROOT)
    print('Completed: directed stimulus runs and self-checking regression.')

if __name__ == '__main__':
    main()
