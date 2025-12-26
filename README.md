# 🔐 AVR Password Manager System (Proteus Simulation)

A complete **AVR-based password manager system** designed and simulated in **Proteus 8/9**, using an **ATmega32 microcontroller**.  
The system features **password authentication**, **EEPROM storage**, **keypad input**, **LCD & GLCD display**, and **USART communication**.

This project demonstrates practical embedded systems concepts including non-volatile memory, serial communication, and multi-display control.

---

## ✨ Features

- 🔑 **Password Authentication System**
  - Secure password entry via keypad
  - Password stored and retrieved from EEPROM
  - Verification logic handled by ATmega32

- 💾 **EEPROM Usage**
  - Non-volatile storage for passwords
  - Retains data after power-off

- ⌨️ **Matrix Keypad Input**
  - Numeric input with `*` and `#` control keys
  - Debounced keypad scanning

- 📟 **Character LCD (16x2)**
  - Displays system messages
  - Password prompt and user feedback

- 🖼️ **Graphical LCD (GLCD)**
  - Displays graphical content and icons
  - Visual system status representation

- 🔌 **USART Communication**
  - Serial data transmission
  - Useful for debugging and external monitoring

- 🔊 **Status Indicators**
  - LEDs for system states
  - Buzzer / logic indicators (if enabled)

- 🧪 **Fully Simulated in Proteus**
  - No physical hardware required
  - Accurate microcontroller behavior

---

## 🎬 Demo

### Live Demo (GIF)
![Working Demo](ScreenShots/sample_working.gif)

📹 Full video version available here:  
`ScreenShots/sample_working.mp4`

---

## 🖼️ Schematic Overview

![Proteus Schematic](ScreenShots/screens_shos.png)

---

## 🧩 Hardware Components (Simulated)

- **Microcontroller:** ATmega32
- **Keypad:** 4×3 Matrix Keypad
- **Character LCD:** LM016L (16×2)
- **Graphical LCD:** AMPIRE128×64
- **Memory:** Internal EEPROM
- **Communication:** USART (Serial)
- **Logic & Support Components:**
  - NAND / OR logic
  - Op-Amp
  - DAC (DAC0808)
  - Potentiometers
  - LEDs
  - Resistors & capacitors

---

## 🛠️ Software & Tools

- **Proteus Professional 8 / 9**
- **AVR-GCC**
- **ATmega32**
- **Embedded C**
- **AVR EEPROM Library**
- **USART Driver**
- **GLCD & LCD Drivers**

---
