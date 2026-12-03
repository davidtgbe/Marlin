; === 1. Reset EEPROM a defaults de Marlin 2.1.3 ===
M502

; === 2. Unidades y filamento ===
G21                  ; Unidades en mm
M149 C               ; Unidades en Celsius
M200 S0 D1.75        ; Extrusión volumétrica desactivada

; === 3. Pasos, velocidades y aceleraciones ===
M92 X80.00 Y80.00 Z400.00 E415.00
M203 X300.00 Y300.00 Z15.00 E40.00
M201 X1500.00 Y1200.00 Z100.00 E2500.00
M204 P700.00 R1500.00 T1500.00
M205 B20000.00 S0.00 T0.00 J0.02

; === 4. Offsets (Home y 3D Touch) ===
M206 X0.00 Y0.00 Z0.00
M851 X-36.00 Y-8.00 Z-2.09

; === 5. PID (Hotend y Cama) y Presets ===
M301 P30.11 I2.63 D86.12
M304 P102.91 I20.42 D345.78
M145 S0 H210 B60 F0  ; PLA
M145 S1 H240 B90 F0  ; ABS/PETG

; === 6. Extras (PLR, Filamento, LA, Input Shaping) ===
M413 S1              ; Power-Loss Recovery ON
M412 S1              ; Sensor de filamento ON
M603 L380.00 U420.00 ; Longitud carga (380) / descarga (420) Bowden
M900 K0              ; Linear Advance a 0 (hasta calibrar)
M593 F0              ; Input Shaping a 0 (hasta calibrar)

; === 7. Guardar ajustes básicos ===
M500

; === 8. Homing y nueva malla de nivelación ===
; M190 S60           ; Descomenta si quieres nivelar con cama a 60 °C
G28
G29
M420 S1 Z10.00       ; Activar malla con fade height de 10 mm
M500                 ; Guardar malla en EEPROM

; === 9. Mostrar resumen final ===
M503
