# 🔹 Mini Case Study: UART Protocol Implementation (Verilog HDL)
📌 Problem
Serial communication is fundamental in embedded systems, but implementing a reliable UART requires precise timing, FSM control, and safe data buffering.
 The challenge was to design a fully functional UART TX–RX system that works correctly at the bit level and is verifiable through simulation.

# 🛠️ Solution
I designed a complete UART module using Verilog HDL, integrating transmitter, receiver, baud rate generator, and FIFOs to ensure accurate and lossless communication.
Architecture Highlights:
1. Baud rate generator for precise timing
2. FSM-based UART Receiver (IDLE → START → DATA → STOP)
3. UART Transmitter with busy control
4. TX & RX FIFOs for smooth data flow
5. Clean top-level integration

# ⚙️ Technical Implementation
1. RX FSM detects start bit, samples data bits at baud ticks, and validates stop bit
2. TX logic reads from FIFO and transmits data serially
3. FIFO buffers decouple producer–consumer timing
4. Fully verified using ModelSim waveforms

# ✅ Results
1. Successful byte-level transmission and reception
2. Correct FSM transitions verified in simulation
3. Stable baud timing with no data corruption
4. Modular, reusable RTL design

# 🎯 Key Learnings
1. UART timing & sampling accuracy
2. FSM design and debugging strategies
3. FIFO-based data management
4. RTL-level verification using ModelSim

# 🔹 Tools & Tech
Verilog HDL | ModelSim | Intel Quartus Prime Lite Edition
