# DE10Lite-MultiMode-PWM-Dimmer
Mixed Verilog + VHDL FPGA project for the DE10-Lite board implementing a multi-mode PWM LED dimmer with manual, fade, random, and optional UART control. Includes seven-segment display output, alarm indicator, and simulation testbench.

This project implements a **multi-mode PWM LED dimmer** on the **Intel DE10-Lite (MAX10) FPGA** using a **mixed HDL design**:

- **Verilog** → PWM core, clock dividers, fade generator, random generator  
- **VHDL** → Mode controller, seven-segment display driver, top-level integration  

The system uses *only on-board hardware* (switches, LEDs, seven-segment displays).  
No UART or external modules required.

---

## ✨ Features

### ✔️ **Three Operating Modes**
| Mode | Switch (SW5..SW4) | Behavior |
|------|-------------------|----------|
| **Manual Duty Mode** | `00` | User selects brightness using SW3..SW0 (0–9 → 0–90%) |
| **Automatic Fade Mode** | `01` | LED smoothly fades up & down (breathing effect) |
| **Random Duty Mode** | `10` | LED changes brightness randomly using an LFSR |

---

## 🔧 **Inputs & Outputs**

### Inputs  
| Input | Description |
|--------|-------------|
| `SW3..SW0` | Manual brightness digit (0–9) |
| `SW5..SW4` | Mode select |
| `KEY0` | Active-low reset |
| `CLK50` | On-board 50 MHz oscillator |

### Outputs  
| Output | Description |
|--------|-------------|
| `LEDR0` | PWM LED output (brightness) |
| `LEDR1` | Alarm when duty ≥ 80% |
| `HEX1:HEX0` | Shows duty cycle (00–99) |

---

## **How It Works**

### PWM Core  
A Verilog PWM engine compares a counter with a threshold derived from the selected duty cycle.  
This produces variable LED brightness.

### Duty Cycle Generation  
The duty cycle comes from one of three sources:

1. **Manual Mode**  
   `duty = SW[3:0] * 10`

2. **Fade Mode**  
   A triangular counter cycles 0 → 99 → 0, creating a breathing effect.

3. **Random Mode**  
   A 7-bit LFSR generates pseudo-random numbers mapped to 0–99.

A VHDL **mode controller** selects which duty source is active.

### Seven-Segment Display  
Two multiplexed displays show the current duty cycle:

- HEX1 → tens digit  
- HEX0 → ones digit  

Values update in real time.

### Alarm LED  
If duty ≥ 80%, `LEDR1` turns ON.

---

## 🧱 **Block Diagram**

![Block Diagram](block_diagram.png)

*(Image included in repo)*

---

## 📌 **Switch Settings Summary**

| SW5 | SW4 | Mode | Action |
|-----|-----|------|--------|
| 0 | 0 | Manual | SW3..SW0 selects duty (x10) |
| 0 | 1 | Fade | LED smoothly fades up/down |
| 1 | 0 | Random | Duty randomly updated |
| 1 | 1 | Manual | Same as 00 |

---

## 💡 Example Behavior

- SW5..SW4 = `00`, SW3..SW0 = `0101` → **50% duty**, HEX = `50`, medium brightness  
- SW5..SW4 = `01` → LED breathes, HEX cycles `00` → `99`  
- SW5..SW4 = `10` → LED flickers randomly, HEX shows random values  

---

## **Simulation Testbench**

A unified Verilog testbench `tb_top_de10lite.v` is provided to test:  
✔ PWM  
✔ Fade generator  
✔ Random generator  
✔ Mode switching  
✔ HEX updates  

---

## 🔌 **Hardware Setup (DE10-Lite)**

| Component | Connection |
|----------|------------|
| LEDR0 | PWM output |
| LEDR1 | Alarm indicator |
| SW5..SW0 | Mode + manual duty |
| HEX1, HEX0 | 7-segment output |
| KEY0 | Reset |
| CLK50 | On-board 50 MHz |

Program using **USB-Blaster II**.

---

## 📂 Folder Structure

```text
DE10Lite-MultiMode-PWM-Dimmer/
│
├── DE10Lite_MultiMode_PWM_Dimmer
│   ├── pwm_core.v           # PWM engine
│   ├── clkdiv_tick.v        # Clock divider (PWM + slow tick)
│   ├── fade_gen.v           # Breathing LED generator
│   ├── lfsr_random.v        # Random duty generator
│   ├── sevenseg.vhd         # Seven-seg driver (active-low)
│   ├── mode_ctrl.vhd        # Selects manual/fade/random duty
│   ├── top_de10lite.vhd     # Top integration (VHDL top level)
│   ├── tb_top_de10lite.v    # Full-system Verilog testbench
│
├── doc/
│   ├── block_diagram.png    # Project block diagram
|   ├── board_output.png
│   └── timing_waveforms.png
│
├── README.md                

