\# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations



\## A. Project Overview

This project is a NASM x86-64 program (`register\_analyzer.asm`) designed to demonstrate and analyze core CPU concepts:

\- Organization and sizing relationships of general-purpose and special-purpose registers.

\- Different addressing modes (register, immediate, direct, indirect, based-indexed, and displacement).

\- Behavior of processor status flags (`ZF`, `CF`, `SF`, `OF`) after arithmetic instructions.

\- Bitwise operations (`AND`, `OR`, `XOR`, `NOT`) and their effect on individual bits.



\---



\## B. Register Organization



\### General-Purpose Registers \& Relationships

In x86-64, general-purpose registers like `RAX`, `RBX`, `RCX`, and `RDX` can be accessed as 64-bit (`RAX`), 32-bit (`EAX`), 16-bit (`AX`), or 8-bit (`AH`, `AL`) sub-registers.

\- Modifying `AL` (8-bit) or `AX` (16-bit) only changes the lowest bits of `RAX`, leaving the upper bits intact.

\- \*\*Why writing to EAX clears the upper 32 bits of RAX:\*\* In x86-64 architecture, 32-bit operations automatically zero-extend the result to 64 bits. This design avoids partial register dependencies and allows the CPU to execute out-of-order instructions more efficiently.



\### Special-Purpose Registers

| Register | Purpose |

| :--- | :--- |

| \*\*RIP\*\* | Instruction Pointer — holds the memory address of the next instruction to execute. Increments automatically after each instruction based on its byte length. |

| \*\*RFLAGS\*\* | Processor Flags — stores status bits (`ZF`, `CF`, `SF`, `OF`, etc.) and control flags. |

| \*\*RSP\*\* | Stack Pointer — points to the top of the current stack frame. |

| \*\*RBP\*\* | Base Pointer — serves as a fixed reference point for accessing function arguments and local variables on the stack. |

| \*\*CS, DS, SS, ES\*\* | Segment Registers (Code, Data, Stack, Extra) — historically used for segmented memory addressing; in x86-64 flat memory mode, they are mostly managed by the OS. |



!\[Register Experiment](docs/screenshots/registers\_before.png)

!\[Register Modification](docs/screenshots/registers\_al\_ax\_eax.png)



\---



\## C. Addressing Modes



\- \*\*Register Addressing\*\* (`mov rax, rbx`): Source is register `RBX`, destination is register `RAX`. Fast, no memory access.

\- \*\*Immediate Addressing\*\* (`mov rcx, 100`): Source is a constant value encoded directly in the instruction.

\- \*\*Direct Memory Addressing\*\* (`mov rax, \[numbers]`): Accesses data directly via its memory label.

\- \*\*Register Indirect Addressing\*\* (`mov rax, \[rbx]`): Uses a register holding the memory address.

\- \*\*Based-Indexed \& Displacement Addressing\*\* (`\[base + index\*scale + displacement]`): Calculates the effective address as `Base + (Index \* Scale) + Displacement`. Since each `dq` element is \*\*8 bytes\*\*, the scale factor is `8` to access consecutive 64-bit integers.



!\[Memory Addressing](docs/screenshots/addressing\_memory.png)



\---



\## D. Processor Flags



| Operation | Result | ZF | CF | SF | OF |

| :--- | :--- | :---: | :---: | :---: | :---: |

| `25 - 25` | `0` | 1 | 0 | 0 | 0 |

| `3 - 5` (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 |

| `127 + 1` (8-bit) | `0x80` | 0 | 0 | 1 | 1 |



\- \*\*Zero Flag (ZF):\*\* Set to `1` when the result is zero (`25 - 25 = 0`).

\- \*\*Carry Flag (CF):\*\* Set to `1` when an unsigned arithmetic operation produces a carry or borrow (`3 - 5` requires a borrow).

\- \*\*Sign Flag (SF):\*\* Mirrors the most significant bit (MSB) of the result. For `0xFFFE` and `0x80`, the MSB is `1`, so `SF = 1`.

\- \*\*Overflow Flag (OF):\*\* Set to `1` when signed arithmetic exceeds the representable range. In signed 8-bit integers (`-128` to `+127`), adding `1` to `127` produces `-128` (`0x80`), causing a signed overflow (`OF = 1`), whereas unsigned carry (`CF`) remains `0`.



!\[Flags ZF](docs/screenshots/flags\_zf.png)

!\[Flags CF and SF](docs/screenshots/flags\_cf\_sf.png)

!\[Flags OF](docs/screenshots/flags\_of.png)



\---



\## E. Bitwise Operations



Operands: `bit\_a = 0x3C (0011 1100₂)`, `bit\_b = 0x0F (0000 1111₂)`.



| Operation | Operand A (Hex / Bin) | Operand B (Hex / Bin) | Result (Hex / Bin) |

| :--- | :--- | :--- | :--- |

| \*\*AND\*\* | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x0C` (`0000 1100`) |

| \*\*OR\*\* | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x3F` (`0011 1111`) |

| \*\*XOR\*\* | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x33` (`0011 0011`) |

| \*\*NOT\*\* | `0x3C` (`0011 1100`) | — | `0xC3` (`1100 0011`) |



\- \*\*AND:\*\* Outputs `1` only if both corresponding bits are `1` (used for masking).

\- \*\*OR:\*\* Outputs `1` if at least one bit is `1` (used for setting bits).

\- \*\*XOR:\*\* Outputs `1` if bits differ (used for toggling bits or clearing registers).

\- \*\*NOT:\*\* Inverts every bit (`0` → `1`, `1` → `0`). By x86 design, `NOT` does \*\*not\*\* affect any processor flags.



!\[Bitwise Operations](docs/screenshots/bitwise\_results.png)



\---



\## F. Instructions to Compile and Run

1\. Install \*\*SASM\*\* (SimpleASM) with \*\*NASM\*\* assembler.

2\. In SASM, go to \*\*Settings → Build\*\*, select \*\*x64\*\* mode and \*\*NASM\*\*.

3\. Open `src/register\_analyzer.asm`.

4\. Set breakpoints on the marked instructions and press \*\*F5\*\* (Debug) to inspect registers, flags, and memory values.



\---



\## G. Reflection

Completing this assignment provided hands-on experience with how the x86-64 CPU manages data at the lowest level. Observing how writing to 32-bit sub-registers clears the upper 32 bits of 64-bit registers helped clarify hardware-level optimization. Working with based-indexed addressing modes demonstrated how arrays are efficiently traversed in memory using a scale factor equal to the element size.



Understanding processor flags (`ZF`, `CF`, `SF`, `OF`) is essential for implementing conditional jumps and detecting arithmetic errors in both signed and unsigned contexts. Finally, practicing bitwise operations reinforced their practical value in masking, setting, and toggling individual bits without altering surrounding data.

