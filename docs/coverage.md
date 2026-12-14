# QBE IL coverage

Cube is an emitter for the [documented QBE IL](https://c9x.me/compile/doc/il.html). QBE parses and validates the rendered program.

| Area | Cube API |
| --- | --- |
| Values and constants | Integer and floating-point literals, temporaries, globals, TLS, and extern references |
| Types and ABI | Word, long, single, and double, extended byte and halfword, signed and unsigned sub-word ABI, aggregates |
| Linkage | Export, thread-local, named sections, optional section flags |
| Aggregate and data definitions | Structs, arrays, unions, opaque layouts, alignment, data fields, strings, relocations, zero fill |
| Functions and calls | Void and typed results, environment arguments, direct and indirect calls |
| Blocks and control flow | Explicit jumps, branches, returns, halt, and implicit fallthrough |
| Instructions | Arithmetic, bitwise operations, memory operations, comparisons, conversions, casts, copies, calls, and phi nodes |

Most opcodes use the same comma-separated operand format and share the `instruction` builder. Calls and phi nodes have their own builders because their operands use distinct syntax. QBE validates operand types and counts, symbol references, block structure, and SSA constraints.
