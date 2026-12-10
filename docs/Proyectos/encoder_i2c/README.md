# Encoder I2C en Anet ET4 (STM32F407) compartiendo bus con la EEPROM

## Objetivo
Conectar un encoder de posición I2C en una placa **Anet ET4 (STM32F407)** aprovechando el bus I2C ya existente de la EEPROM (`PB10` / `PB11`).

---

## 1. Conexión física y hardware

El bus I2C permite conectar varios dispositivos **en paralelo** sobre las mismas líneas:

| Señal | Pin STM32F407 | Pin en EEPROM 24Cxx (SOIC-8) | Notas |
| --- | --- | --- | --- |
| **SDA** | `PB11` | Pin 5 | Línea de datos (con pull-up en placa) |
| **SCL** | `PB10` | Pin 6 | Línea de reloj (con pull-up en placa) |
| **GND** | `GND` | Pin 4 | Masa común |
| **VCC** | `3.3V` | Pin 8 | **Usar 3.3V**, no 5V |

### Opciones de montaje (EEPROM SMD)
Al ir la EEPROM soldada en superficie (SOIC-8, sin agujeros *through-hole*), no se puede pinchar un zócalo directamente en la placa:
1. **Cableado directo**: Soldar 4 cables finos (p. ej. *wire-wrap* / 30 AWG) a los pines 4, 5, 6 y 8 de la EEPROM (o a las resistencias pull-up asociadas) y llevarlos a un conector de 4 pines para el encoder.
2. **Adaptador SOIC-8 a DIP-8**: Si se quiere usar un zócalo para poder retirar/cambiar la EEPROM, cablear una pequeña placa adaptadora a los pads de la placa base.

> **Importante:** La lógica del STM32F407 y de la EEPROM trabaja a **3.3V**. El módulo del encoder debe alimentarse y operar a **3.3V**.

---

## 2. Configuración en Marlin

### EEPROM (`pins_ANET_ET4.h`)
Con `I2C_EEPROM` habilitado (p. ej. tras sustituir la `AT24C04C` original por una EEPROM I2C de mayor capacidad como una `AT24C256`), `Marlin/src/pins/stm32f4/pins_ANET_ET4.h` ya define:
- `I2C_SDA_PIN PB11`
- `I2C_SCL_PIN PB10`

### Encoder I2C (`Configuration_adv.h`)
Marlin incluye soporte nativo para encoders de posición I2C mediante:
```cpp
#define I2C_POSITION_ENCODERS
```
(Ver `Marlin/Configuration_adv.h`, sección `@section i2c encoders`).

### Puntos clave a vigilar
1. **Pines por defecto de `Wire` en STM32**:
   - `Marlin/src/feature/encoder_i2c.cpp` llama a `Wire.begin()` sin especificar pines.
   - En STM32F407, si la variante de STM32duino del entorno PlatformIO asigna `Wire` por defecto a I2C1 (`PB6`/`PB7` o `PB8`/`PB9`), **entrará en conflicto con los pines de los drivers de los motores** en la Anet ET4.
   - Asegurarse de que `Wire` apunte a `PB11` (SDA) y `PB10` (SCL) antes de `Wire.begin()` (por ejemplo mediante `Wire.setSDA(PB11); Wire.setSCL(PB10);` o definiendo `PIN_WIRE_SDA` / `PIN_WIRE_SCL` en la configuración del entorno).
2. **Dirección I2C**:
   - La EEPROM ocupa el rango `0x50`–`0x57`.
   - El encoder debe configurarse en una dirección distinta (`I2CPE_ENC_1_ADDR`).
3. **Protocolo del encoder**:
   - `I2C_POSITION_ENCODERS` está implementado para el protocolo de los módulos de Aus3D / Reliabuild. Si se utiliza otro sensor I2C distinto (p. ej. un AS5600 directo), habrá que adaptar la lectura de registros en `Marlin/src/feature/encoder_i2c.cpp`.
