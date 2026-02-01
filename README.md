# verilog-sim-py

Simulador de SystemVerilog simple usando Python + Icarus Verilog + GTKWave.

## Requisitos

### Opcion 1: OSS CAD Suite (Recomendado - Portable)

1. Descargar [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build/releases)
2. Extraer en la carpeta del proyecto como `oss-cad-suite/`

### Opcion 2: Instalacion Manual

**Windows:**
1. Descargar Icarus Verilog desde: http://bleyer.org/icarus/
2. Durante instalacion, marcar "Add executables to PATH"
3. El instalador incluye GTKWave

**Linux (Ubuntu/Debian):**
```bash
sudo apt install iverilog gtkwave
```

**macOS:**
```bash
brew install icarus-verilog gtkwave
```

## Uso Rapido

```bash
# Simular un ejemplo y abrir waveform
python sim.py examples/counter

# Simular sin abrir GTKWave
python sim.py examples/counter --no-wave

# Simular tus propios archivos
python sim.py src/mi_modulo

# Uso avanzado
python sv_simulator.py archivo1.sv archivo2.sv --top mi_testbench
```

## Ejemplos Incluidos

| Ejemplo | Descripcion |
|---------|-------------|
| `counter` | Contador de 8 bits |
| `flipflop` | Flip-Flop tipo D |
| `alu` | ALU basica (ADD, SUB, AND, OR, XOR) |
| `fsm` | Maquina de estados finitos |
| `shift_reg` | Registro de desplazamiento |

```bash
python sim.py examples/counter
python sim.py examples/alu
python sim.py examples/fsm
```

## Crear tu Propio Modulo

1. Copia la plantilla:
```bash
cp src/template.sv src/mi_modulo.sv
```

2. Edita tu modulo en `src/mi_modulo.sv`

3. Crea un testbench `src/mi_modulo_tb.sv` (importante incluir `$dumpfile` y `$dumpvars`):
```systemverilog
`timescale 1ns/1ps

module mi_modulo_tb;
    // ... senales ...

    // IMPORTANTE: Genera el archivo VCD
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, mi_modulo_tb);
    end

    // Tu test aqui...
endmodule
```

4. Simula:
```bash
python sim.py src/mi_modulo
```

## Estructura del Proyecto

```
verilog-sim-py/
├── sim.py              # Script principal de simulacion
├── sv_simulator.py     # Motor de simulacion
├── open_wave.bat       # Abrir GTKWave (Windows)
├── src/
│   └── template.sv     # Plantilla para nuevos modulos
├── examples/
│   ├── counter.sv      # Ejemplos de disenos
│   ├── counter_tb.sv   # y sus testbenches
│   └── ...
└── oss-cad-suite/      # (Opcional) Herramientas portables
```

## Abrir GTKWave Manualmente

Si el visor no se abre automaticamente:

**Windows:**
```bash
open_wave.bat
```

**Linux/macOS:**
```bash
gtkwave waveform.vcd
```

## Licencia

MIT
