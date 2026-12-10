# Encoder Rotatorio (EC11 / KY-040) en Anet ET4 (Marlin)

Documentación de pines disponibles y propuesta de conexión para añadir un dial rotatorio con pulsador (`BTN_EN1`, `BTN_EN2`, `BTN_ENC`) en la placa de la **Anet ET4 (STM32F407)**.

> **Nota**: Un encoder mecánico (EC11 / KY-040) es pasivo y **no necesita señal de reloj**; aunque los módulos etiqueten `CLK` y `DT`, son simplemente dos entradas digitales normales (fases A y B) que cierran a `GND`.

---

## 1. Pines ocupados (JTAG / relevantes en `pins_ANET_ET4.h`)

Los pines JTAG habituales del STM32 ya están asignados a los motores en [pins_ANET_ET4.h](../../Marlin/src/pins/stm32f4/pins_ANET_ET4.h):

| Pin | Función en STM32 | Uso actual en Marlin |
| :--- | :--- | :--- |
| `PB3` | JTAG (`JTDO`) | `Y_STEP_PIN` |
| `PB4` | JTAG (`NJTRST`) | `Y_ENABLE_PIN` |
| `PA15` | JTAG (`JTDI`) | `Z_ENABLE_PIN` |

---

## 2. Pines libres / reutilizables

| Pin | Ubicación / Función original | Estado |
| :--- | :--- | :--- |
| **`PA13`** | Conector **SWD** (`SWDIO`) | **Libre** (deshabilita debug SWD mientras Marlin corre; OpenBLT sigue funcionando). |
| **`PA14`** | Conector **SWD** (`SWCLK`) | **Libre** (misma consideración que `PA13`). |
| **`PD12`** | `LED_PIN` (LED de estado en placa) | **Reutilizable sin perder funciones** de la impresora. |
| **`PA2`** | `FIL_RUNOUT_PIN` (sensor de filamento) | Libre **solo si no usas** sensor de filamento. |

---

## 3. Configuración recomendada para el mini-proyecto

![Esquemático Encoder EC11 / KY-040](esquematico_encoder.svg)

Para no sacrificar ninguna función de la impresora:

| Señal del Encoder | Pin en Anet ET4 | Definición en Marlin |
| :--- | :--- | :--- |
| **`CLK` (Fase A)** | `PA13` (SWD) | `BTN_EN1` |
| **`DT` (Fase B)** | `PA14` (SWD) | `BTN_EN2` |
| **`SW` (Pulsador)** | `PD12` (LED placa) | `BTN_ENC` |
| **`GND`** | `GND` (SWD) | Masa común |
| **`+` (si es KY-040)** | `+3.3V` (SWD) | Pull-up externo a 3.3V (nunca 5V) |

### Ubicación física en la placa (`ET4-MB_V1.1`)

![Placa Anet ET4](../../docs/Tutorials/media/et4board.jpg)

- **Conector SWD (`+3.3V`, `GND`, `PA13`/`SWDIO`, `PA14`/`SWCLK`)**: Es la tira de 4 pines situada en la parte inferior central de la placa, justo entre el microcontrolador **STM32** y los conectores **USB** / **TF (microSD)**.
- **Pin `PD12` (`LED_PIN`)**: Corresponde al LED SMD de estado situado junto al microcontrolador **STM32** (requiere soldar un cable fino directamente al pad del LED o a su resistencia en serie).

---

## 4. Notas sobre I2C, EEPROM y expansores

- **Reutilizar los pines de la EEPROM I2C**: La placa incluye una EEPROM I2C (`24C04` de 512 B) que normalmente se desactiva en Marlin usando `FLASH_EEPROM_EMULATION`. Si se desactiva, sus pines `SCL`/`SDA` quedan libres en firmware (aunque están en pistas/pads SMD de la placa y llevan resistencias pull-up I2C) y podrían usarse como GPIOs para el encoder.
- **Expansor I2C (`PCF8574` / `MCP23017`) o encoder I2C**: Técnicamente es posible conectar un expansor o un encoder I2C al bus I2C de la placa, pero **Marlin no soporta encoders por I2C de forma nativa**; requeriría modificar el código fuente de lectura de entradas/menús. Por sencillez y latencia cero, es preferible usar los 3 GPIOs directos (`PA13`, `PA14`, `PD12`).
