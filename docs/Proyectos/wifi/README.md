# Wi-Fi en Anet ET4 con ESP-01 / ESP8266 (USB + Wi-Fi y Opción B)

Guía rápida para añadir conectividad Wi-Fi a la placa de la **Anet ET4 (STM32F407)** mediante un módulo **ESP-01 (ESP8266)** o similar.

---

## Opción A: Usar USB (CH340G) + Wi-Fi (ESP-01) simultáneamente

![Esquemático Opción A: USB + Wi-Fi](opcion_a_usb_wifi.jpg)

Permite mantener el puerto USB operativo y, al mismo tiempo, tener acceso por Wi-Fi sin desconectar nada (siempre que no se transmita por ambos canales exactamente en el mismo instante).

### 1. De dónde sacar las líneas en la placa ET4
- **`VCC` (3.3V)**: Del conector **SWD** de la placa (pin `3.3V`).
  - *Recomendación*: Añadir un condensador electrolítico de **100µF – 470µF** entre `VCC` y `GND` cerca del ESP-01 para absorber picos de corriente al transmitir por Wi-Fi.
- **`CH_PD` / `EN`**: A **`+3.3V`** (directo o con resistencia de `10kΩ`). Imprescindible para que el ESP-01 arranque.
- **`GND`**: Del conector SWD o cualquier punto de masa de la placa.
- **`TX` del STM32** (pin 3 `RXD` del CH340G): Conectar directamente al **`RX` del ESP-01**.
- **`RX` del STM32** (pista desde pin 2 `TXD` del CH340G):
  1. **Cortar la pista** que une `TXD` (pin 2) del CH340G con el `RX` del STM32.
  2. Colocar una **resistencia pull-up de `4.7kΩ`** entre el `RX` del STM32 y `+3.3V`.
  3. Conectar un **diodo Schottky `1N5819`** desde `TXD` del CH340G hacia `RX` del STM32 (**cátodo/raya mirando hacia el `TXD` del CH340G**).
  4. Conectar otro **diodo Schottky `1N5819`** desde `TX` del ESP-01 hacia `RX` del STM32 (**cátodo/raya mirando hacia el `TX` del ESP-01**).

### 2. Software en el ESP y en el PC
- **Firmware del ESP**:
  - **ESP3D** (recomendado para Marlin: incluye interfaz web propia, subida de G-codes y puente TCP/Telnet).
  - **esp-link** (puente serie transparente Wi-Fi ↔ UART muy ligero).
- **Conexión desde el PC (COM Virtual)**:
  - Si necesitas un puerto serie tradicional en Windows (por ejemplo para Pronterface, Cura o Repetier), usa **HW VSP3** o **com0com + hub4com** apuntando a la IP del ESP y al puerto TCP configurado (por defecto `23` en esp-link o `8888` en ESP3D).
  - Si usas **OctoPrint / Mainsail / Klipper**, puedes conectar directamente al socket TCP (`tcp://<IP_ESP>:<PUERTO>`) o usar `socat` en Linux/WSL2 para crear un `/dev/ttyV0`.

---

## Opción B: Sustituir directamente el CH340G por el ESP

![Esquemático Opción B: Solo Wi-Fi](opcion_b_solo_wifi.jpg)

Si no necesitas el puerto USB físico de la placa:
1. Desuelda el **CH340G** (o levanta sus pines `TXD` y `RXD`).
2. Conecta directamente:
   - `ESP TX` → `STM32 RX`
   - `ESP RX` → `STM32 TX`
   - `VCC` y `CH_PD` → `+3.3V` (del puerto SWD, con condensador de desacoplo).
   - `GND` → `GND`.
3. No requiere diodos ni resistencia pull-up externa (conexión punto a punto UART 3.3V).

---

## Consideraciones de señal Wi-Fi, longitud de cable y protección de la MCU

### 1. Sacar el ESP fuera de la caja metálica (señal Wi-Fi)
La caja de la Anet ET4 es metálica y actúa como jaula de Faraday, atenuando mucho la señal Wi-Fi. Lo ideal es **sacar el ESP fuera de la caja** (o usar un ESP con conector de antena externa `U.FL`/`IPEX`).

### 2. Problema con la longitud de las líneas TX y RX
Al sacar el ESP fuera de la caja, los cables hasta la soldadura del CH340G/STM32 se alargan y pueden sufrir:
- **Capacitancia parásita** y **reflexiones** a baudios altos (`115200` o `250000` bps).
- **Ruido electromagnético (EMI)** inducido por los drivers de los motores paso a paso y la fuente de alimentación.

**Buenas prácticas:**
- Mantén los cables **lo más cortos posible** (idealmente < 15–20 cm).
- Usa **cable trenzado** (`TX` trenzado con `GND`, y `RX` trenzado con `GND`) o **cable apantallado** conectado a `GND` en un solo extremo.
- Evita pasar los cables UART pegados a los cables de los motores o de la cama caliente.

### 3. Protección adicional para los pines de la MCU (STM32)
Al ir conectados casi directamente a los pines del microcontrolador `STM32F407` (lógica estricta de **3.3V**, sin buffer intermedio):
- **Resistencias en serie (`100Ω` – `330Ω`)**: Coloca una resistencia en serie en `TX` y otra en `RX` lo más cerca posible de los pines del STM32. Limitan la corriente ante cortocircuitos/errores de conexión y amortiguan el *ringing* (rebotes de señal) en cables largos.
- **Protección ESD / Sobretensión**: Si el cable sale al exterior de la caja, es recomendable añadir diodos de protección ESD (por ejemplo, array **USBLC6** o diodos Schottky de clamp a `3.3V` y `GND`) para evitar que una descarga estática al tocar el módulo dañe el pin del STM32.
- **Alimentación estricta a 3.3V**: Nunca alimentes el ESP-01 ni inyectes señales de 5V en los pines UART.
