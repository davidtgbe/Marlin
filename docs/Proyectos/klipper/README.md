# Klipper en Anet ET4 (WSL2 + Mainsail)

Configuración de Klipper para **Anet ET4 (`STM32F407`)** con:
- Extrusor **BMG** (`rotation_distance: 7.71`)
- **BLTouch** (`PC3` control / `PE11` sensor) con Z-Home abajo (`probe:z_virtual_endstop`)
- **Sensor de filamento** (`PA2`)
- **Input Shaper** (`X: 31 Hz`, `Y: 29 Hz`, `mzv`)

## Archivos
- [printer.cfg](printer.cfg) → Copiar en `~/printer_data/config/printer.cfg` dentro de WSL2 (`Ubuntu-24.04`).

## Pasos rápidos
1. Pasar el USB de Windows a WSL2 con `usbipd-win`:
   ```powershell
   usbipd list
   usbipd bind --busid <BUSID>
   usbipd attach --wsl Ubuntu-24.04 --busid <BUSID>
   ```
2. Instalar Klipper, Moonraker y Mainsail en `Ubuntu-24.04` con `~/kiauh/kiauh.sh`.
3. Abrir Mainsail en `http://localhost` y calibrar `z_offset` (`PROBE_CALIBRATE`) y PID (`PID_CALIBRATE`).
