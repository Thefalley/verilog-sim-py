"""
SystemVerilog Simulator Script
Usa Icarus Verilog (iverilog) + GTKWave para compilar, simular y visualizar waveforms.

Instalacion en Windows:
    1. Descargar Icarus Verilog de: http://bleyer.org/icarus/
    2. Durante instalacion, marcar "Add executables to PATH"
    3. El instalador incluye GTKWave

Uso:
    python sv_simulator.py archivo1.sv archivo2.sv testbench.sv
    python sv_simulator.py --top mi_testbench *.sv
    python sv_simulator.py --no-wave archivo.sv  # Sin abrir GTKWave
"""

import subprocess
import sys
import os
import argparse
import glob
from pathlib import Path

# Ruta al OSS CAD Suite: OSS_CAD_PATH (env) > local oss-cad-suite
SCRIPT_DIR = Path(__file__).parent.resolve()
if os.environ.get("OSS_CAD_PATH"):
    OSS_CAD_ROOT = Path(os.environ["OSS_CAD_PATH"])
else:
    OSS_CAD_ROOT = SCRIPT_DIR / "oss-cad-suite" / "oss-cad-suite"
OSS_CAD_BIN = OSS_CAD_ROOT / "bin"
OSS_CAD_LIB = OSS_CAD_ROOT / "lib"

# Diccionario de rutas a herramientas
TOOLS = {}

# Entorno con PATH configurado para OSS CAD Suite
TOOL_ENV = None


def find_tool(name):
    """Busca una herramienta en PATH o en OSS CAD Suite local."""
    exe = f"{name}.exe" if os.name == "nt" else name
    local_path = OSS_CAD_BIN / exe
    if local_path.exists():
        return str(local_path)

    # Buscar en PATH
    try:
        result = subprocess.run(['where', name], capture_output=True, text=True)
        if result.returncode == 0:
            return name  # Usar el del PATH
    except:
        pass

    return None


def setup_environment():
    """Configura las variables de entorno para OSS CAD Suite."""
    global TOOL_ENV

    TOOL_ENV = os.environ.copy()

    if OSS_CAD_ROOT.exists():
        root = str(OSS_CAD_ROOT)
        bin_path = str(OSS_CAD_BIN)
        lib_path = str(OSS_CAD_LIB)

        # Agregar bin y lib al PATH
        TOOL_ENV['PATH'] = f"{bin_path};{lib_path};{TOOL_ENV.get('PATH', '')}"
        TOOL_ENV['YOSYSHQ_ROOT'] = root + "\\"

        # Variables para GTK (necesarias para gtkwave)
        TOOL_ENV['GTK_EXE_PREFIX'] = root
        TOOL_ENV['GTK_DATA_PREFIX'] = root
        TOOL_ENV['GDK_PIXBUF_MODULEDIR'] = str(OSS_CAD_LIB / "gdk-pixbuf-2.0" / "2.10.0" / "loaders")
        TOOL_ENV['GDK_PIXBUF_MODULE_FILE'] = str(OSS_CAD_LIB / "gdk-pixbuf-2.0" / "2.10.0" / "loaders.cache")

        print(f"[ENV] Usando OSS CAD Suite en: {root}")


def check_tools(require_gtkwave=True):
    """Verifica que iverilog y gtkwave esten instalados."""
    global TOOLS

    setup_environment()

    tool_names = {
        'iverilog': 'Icarus Verilog (compilador)',
        'vvp': 'Icarus Verilog (simulador)',
    }
    if require_gtkwave:
        tool_names['gtkwave'] = 'GTKWave (visor de waveforms)'

    missing = []
    for tool, desc in tool_names.items():
        path = find_tool(tool)
        if path:
            TOOLS[tool] = path
            print(f"[OK] {tool}: {path}")
        else:
            missing.append(f"  - {tool}: {desc}")

    # Also try to find gtkwave even if not required (for optional use)
    if not require_gtkwave:
        path = find_tool('gtkwave')
        if path:
            TOOLS['gtkwave'] = path

    if missing:
        print("\nERROR: Faltan herramientas. Instala Icarus Verilog desde:")
        print("       http://bleyer.org/icarus/")
        print("\nHerramientas no encontradas:")
        print('\n'.join(missing))
        sys.exit(1)

    print("[OK] Todas las herramientas encontradas")


def compile_sv(sv_files, output_name="sim_out", top_module=None):
    """
    Compila archivos SystemVerilog con iverilog.

    Args:
        sv_files: Lista de archivos .sv a compilar
        output_name: Nombre del archivo de salida (sin extension)
        top_module: Modulo top opcional

    Returns:
        Path al ejecutable generado
    """
    if not sv_files:
        print("ERROR: No se especificaron archivos .sv")
        sys.exit(1)

    # Expandir globs (*.sv)
    expanded_files = []
    for pattern in sv_files:
        matches = glob.glob(pattern)
        if matches:
            expanded_files.extend(matches)
        elif os.path.exists(pattern):
            expanded_files.append(pattern)
        else:
            print(f"ADVERTENCIA: No se encontro: {pattern}")

    if not expanded_files:
        print("ERROR: No se encontraron archivos .sv")
        sys.exit(1)

    print(f"\n[COMPILANDO] {len(expanded_files)} archivo(s):")
    for f in expanded_files:
        print(f"  - {f}")

    # Comando iverilog
    cmd = [TOOLS['iverilog'], '-g2012', '-o', output_name]

    if top_module:
        cmd.extend(['-s', top_module])

    cmd.extend(expanded_files)

    print(f"\n[CMD] {' '.join(cmd)}")

    result = subprocess.run(cmd, capture_output=True, text=True, env=TOOL_ENV)

    if result.returncode != 0:
        print("\n[ERROR] Compilacion fallida:")
        print(result.stderr if result.stderr else result.stdout)
        sys.exit(1)

    if result.stderr:
        print("\n[WARNINGS]:")
        print(result.stderr)

    print("[OK] Compilacion exitosa")
    return output_name


def run_simulation(executable, vcd_file="waveform.vcd"):
    """
    Ejecuta la simulacion con vvp.

    Args:
        executable: Archivo ejecutable generado por iverilog
        vcd_file: Nombre del archivo VCD de salida

    Returns:
        Path al archivo VCD generado
    """
    print(f"\n[SIMULANDO] {executable}")

    # Usar entorno configurado con variable adicional para VCD
    env = TOOL_ENV.copy() if TOOL_ENV else os.environ.copy()
    env['VCD_FILE'] = vcd_file

    cmd = [TOOLS['vvp'], executable]
    print(f"[CMD] {' '.join(cmd)}")

    result = subprocess.run(cmd, capture_output=True, text=True, env=env)

    print("\n[OUTPUT]:")
    if result.stdout:
        print(result.stdout)

    if result.returncode != 0:
        print("\n[ERROR] Simulacion fallida:")
        print(result.stderr)
        sys.exit(1)

    # Buscar archivo VCD generado
    if os.path.exists(vcd_file):
        print(f"[OK] VCD generado: {vcd_file}")
        return vcd_file

    # Buscar cualquier .vcd en el directorio
    vcd_files = glob.glob("*.vcd")
    if vcd_files:
        vcd_file = vcd_files[0]
        print(f"[OK] VCD encontrado: {vcd_file}")
        return vcd_file

    print("[ADVERTENCIA] No se genero archivo VCD")
    print("Asegurate de incluir $dumpfile y $dumpvars en tu testbench:")
    print("""
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tu_testbench);
    end
    """)
    return None


def open_gtkwave(vcd_file):
    """Abre GTKWave con el archivo VCD."""
    if not vcd_file or not os.path.exists(vcd_file):
        print("[SKIP] No hay archivo VCD para visualizar")
        return

    print(f"\n[ABRIENDO] GTKWave con {vcd_file}")

    # Abrir GTKWave desde su directorio para que encuentre las DLLs
    try:
        vcd_abs = str(Path(vcd_file).resolve())
        subprocess.Popen(
            f'cmd /c "call environment.bat && gtkwave.exe "{vcd_abs}""',
            cwd=str(OSS_CAD_ROOT),
            shell=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL
        )
        print("[OK] GTKWave abierto")
    except Exception as e:
        print(f"[ERROR] No se pudo abrir GTKWave: {e}")


def simulate(sv_files, top_module=None, output_name="sim_out",
             vcd_file="waveform.vcd", open_wave=True):
    """
    Funcion principal: compila, simula y abre GTKWave.

    Args:
        sv_files: Lista de archivos .sv
        top_module: Modulo top (opcional)
        output_name: Nombre del ejecutable
        vcd_file: Nombre del archivo VCD
        open_wave: Si True, abre GTKWave automaticamente

    Returns:
        Path al archivo VCD generado
    """
    check_tools(require_gtkwave=open_wave)

    executable = compile_sv(sv_files, output_name, top_module)
    vcd = run_simulation(executable, vcd_file)

    if open_wave and vcd:
        open_gtkwave(vcd)

    return vcd


def main():
    parser = argparse.ArgumentParser(
        description='Simula archivos SystemVerilog con Icarus Verilog y GTKWave',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Ejemplos:
  python sv_simulator.py counter.sv counter_tb.sv
  python sv_simulator.py --top counter_tb *.sv
  python sv_simulator.py --no-wave --vcd test.vcd design.sv

Nota: Tu testbench debe incluir:
  initial begin
      $dumpfile("waveform.vcd");
      $dumpvars(0, nombre_testbench);
      // ... tu codigo de test ...
      $finish;
  end
        """
    )

    parser.add_argument('files', nargs='+', help='Archivos .sv a compilar')
    parser.add_argument('--top', '-t', help='Modulo top/testbench')
    parser.add_argument('--output', '-o', default='sim_out', help='Nombre ejecutable (default: sim_out)')
    parser.add_argument('--vcd', '-v', default='waveform.vcd', help='Archivo VCD (default: waveform.vcd)')
    parser.add_argument('--no-wave', action='store_true', help='No abrir GTKWave')

    args = parser.parse_args()

    simulate(
        sv_files=args.files,
        top_module=args.top,
        output_name=args.output,
        vcd_file=args.vcd,
        open_wave=not args.no_wave
    )


if __name__ == '__main__':
    main()
