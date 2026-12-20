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

## Choose a builder

Use `Base` for instruction results. Function parameters and call arguments use ABI types, which also include aggregate names and sub-word types. A byte or halfword in a data definition describes storage, while signed and unsigned sub-word ABI types describe how a value crosses a call boundary.

Use `assign` when an instruction produces a temporary and `effect` for instructions such as stores. Supply a block's final action separately. Use `fallthrough` when control should pass to the next block in source order. When a join needs a phi, list one incoming value per predecessor and place the phi assignment before the ordinary instructions in that block.

## Keep layout in the frontend

Cube preserves definition order, so put aggregate definitions before the places that refer to them. Use explicit alignment and zero-filled fields when your language's data layout calls for padding. If your frontend uses closures or manages heap values, its lowering pass determines their representation and which runtime functions to call.
