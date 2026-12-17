# 8086 TSR Popup Window (`INT 09h` Hook)

A 16-bit x86 assembly **Terminate and Stay Resident (TSR)** program for DOS / DOSBox, developed as a project for the **Computer Structure and Language** course at Sharif University of Technology.

The program hooks the hardware keyboard interrupt (`INT 09h`) to monitor keystrokes in the background. When the user presses **`Alt + Shift + H`**, it saves the current text-mode video memory (`0B800h`), displays a popup window, and restores the exact previous screen state when **`Esc`** is pressed.

---

## Features

- **Hardware Interrupt Hooking (`INT 09h`):** Intercepts keyboard scan codes directly from port `60h` and checks modifier states (Alt and Shift) in the BIOS Data Area (`0040h:0017h`) without disrupting normal system operation.
- **Double Buffering (Video Memory Save/Restore):** Copies the full 80×25 text-mode screen (2000 words / 4000 bytes) from segment `0B800h` into an internal buffer before drawing the popup, then restores it upon exit.
- **PIC Management:** Properly resets the keyboard controller (port `61h`) and sends End of Interrupt (`EOI`, `20h`) to the Programmable Interrupt Controller (port `20h`) to prevent system hangs.
- **AutoHotkey Helper Script:** Includes a convenient `.ahk` script to automatically focus the DOSBox window and forward the `Alt + Shift + H` shortcut.

---

## Repository Structure

- `project.asm` — Main 8086 assembly source code (TASM syntax).
- `launcher.ahk` *(optional)* — AutoHotkey script to focus DOSBox and trigger `Alt + Shift + H`.
- `report.pdf` — Detailed technical report covering implementation and challenges (Persian).

---

## How to Build & Run (DOSBox + TASM)

1. Place `project.asm` in your DOSBox directory alongside **Turbo Assembler (TASM)**.
2. Assemble and link the source code:
   ```text
   tasm project.asm
   tlink project.obj
   ```
3. Run the executable to install the TSR into memory:
   ```text
   project.exe
   ```
   You should see: `TSR Ready. Press Alt+Shift+H.`
4. Press **`Alt + Shift + H`** anywhere in DOSBox to open the popup window.
5. Press **`Esc`** to close the popup and restore the screen.

*(Note: If your host OS intercepts `Alt + Shift + H`, you can use the included AutoHotkey script while DOSBox is open.)*

---

## Key Technical Notes

- **Code Segment Variables:** Because `DS` is unknown when a hardware interrupt fires inside another running program, critical variables (old interrupt vector, messages, and the screen buffer) are stored in the Code Segment and accessed via the `CS:` segment override prefix.
- **Resident Memory Calculation:** Uses DOS interrupt `INT 21h` (`AH=31h`) to terminate while keeping the handler and the 4000-byte `SaveBuffer` resident in memory.

