#!/usr/bin/env python
"""
Script rapido para simular.
Uso: python sim.py [testbench]

Ejemplos:
    python sim.py                    # Simula todos los .sv en src/
    python sim.py alu                # Simula src/alu.sv + src/alu_tb.sv
    python sim.py examples/counter   # Simula examples/counter*.sv
"""
import sys
import glob
from sv_simulator import simulate

def main():
    if len(sys.argv) > 1:
        name = sys.argv[1]

        # Buscar archivos que coincidan
        patterns = [
            f"{name}.sv",
            f"{name}_tb.sv",
            f"{name}*.sv",
            f"src/{name}.sv",
            f"src/{name}_tb.sv",
            f"examples/{name}.sv",
            f"examples/{name}_tb.sv",
        ]

        files = []
        for p in patterns:
            files.extend(glob.glob(p))

        # Normalizar paths y eliminar duplicados
        import os
        files = list(set(os.path.normpath(f) for f in files))

        if not files:
            print(f"No se encontraron archivos para: {name}")
            print("Busque en: src/, examples/, o directorio actual")
            sys.exit(1)
    else:
        # Por defecto, buscar en src/
        files = glob.glob("src/*.sv")
        if not files:
            files = glob.glob("examples/*.sv")

    print(f"Archivos a simular: {files}")
    simulate(files, open_wave=True)

if __name__ == "__main__":
    main()
