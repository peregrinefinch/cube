# Generating a native program

Cube builds the intermediate language (IL) that QBE reads. In this example, a Pooka program generates a native executable that prints a line using the C library.

## Set up the project

Install Pooka, QBE, and a C toolchain that provides `cc`. Create a project and add Cube. Fresh Pooka projects already declare the standard library, which the example uses to print the generated IL.

```sh
pooka new cube_demo
cd cube_demo
pooka add cube
```

## Build the module

Save this as `src/main.pooka`.

```pooka
module main

import cube.{Argument, Arguments, Block, Parameters}
import pooka/io

main() {
  let word = cube.abi(cube.Base.W)
  let pointer = cube.abi(cube.Base.L)
  let message = cube.global("message")
  let text = cube.data("message", [], None, [
    cube.data_items(cube.byte(), [
      cube.data_string("Hello from Cube"),
      cube.data_constant(cube.integer(0))
    ])
  ])
  let print = cube.call(
    cube.global("puts"),
    Arguments(None, [Argument(pointer, message)], None)
  )
  let entry = Block("entry", [
    cube.assign("written", cube.Base.W, print)
  ], cube.return_value(cube.integer(0)))
  let program = cube.function(
    "main",
    [cube.exported()],
    Parameters(None, [], False),
    Some(word),
    [entry]
  )

  io.println(cube.render([text, program]))
}
```

The `data` definition gives the string a global name. The trailing zero makes it a C string. The call passes the address as a `long` on a 64-bit target and assigns the word-sized result of `puts` to a temporary. Exporting `main` makes it visible to the linker.

## Compile and run

```sh
pooka run > demo.ssa
qbe -o demo.s demo.ssa
cc demo.s -o demo
./demo
```

```text
Hello from Cube
```

Open `demo.ssa` to see the mapping from builders to IL. Global symbols start with `$`, temporaries with `%`, and block labels with `@`. If QBE reports an error, start with the definition and operand named in its message. In a compiler frontend, rendering one failing function at a time can help isolate a bad lowering rule.

## Generated SSA

Cube emits this IL for the program above.

```qbe
data $message = { b "Hello from Cube" 0 }

export function w $main() {
@entry
  %written =w call $puts(l $message)
  ret 0
}
```

## Branches and a join

This program generates a function that clamps an integer to zero. It takes different paths for negative and nonnegative inputs, then uses a phi instruction to choose the value from the block that actually ran. The native entry point calls both paths and exits with status zero if they produce the expected results.

Replace `src/main.pooka` with this program and use the same commands to generate and run it.

```pooka
module main

import cube.{Argument, Arguments, Block, Incoming, Parameter, Parameters}
import pooka/io

main() {
  let word = cube.abi(cube.Base.W)
  let x = cube.temporary("x")
  let zero = cube.integer(0)
  let clamp = cube.function(
    "clamp",
    [],
    Parameters(None, [Parameter(word, "x")], False),
    Some(word),
    [
      Block("entry", [
        cube.assign("negative", cube.Base.W,
          cube.instruction(cube.Opcode.Csltw, [x, zero]))
      ], cube.branch(cube.temporary("negative"), "below", "keep")),
      Block("below", [], cube.jump("done")),
      Block("keep", [], cube.fallthrough()),
      Block("done", [
        cube.assign("value", cube.Base.W,
          cube.phi([Incoming("below", zero), Incoming("keep", x)]))
      ], cube.return_value(cube.temporary("value")))
    ]
  )
  let call_clamp = fn(value: Int) {
    cube.call(cube.global("clamp"),
      Arguments(None, [Argument(word, cube.integer(value))], None))
  }
  let entry = Block("entry", [
    cube.assign("below", cube.Base.W, call_clamp(-5)),
    cube.assign("keep", cube.Base.W, call_clamp(42)),
    cube.assign("wrong_below", cube.Base.W,
      cube.instruction(cube.Opcode.Cnew, [cube.temporary("below"), zero])),
    cube.assign("wrong_keep", cube.Base.W,
      cube.instruction(cube.Opcode.Cnew, [cube.temporary("keep"), cube.integer(42)])),
    cube.assign("status", cube.Base.W,
      cube.instruction(cube.Opcode.Or, [cube.temporary("wrong_below"), cube.temporary("wrong_keep")]))
  ], cube.return_value(cube.temporary("status")))
  let program = cube.function(
    "main", [cube.exported()], Parameters(None, [], False), Some(word), [entry]
  )

  io.println(cube.render([clamp, program]))
}
```

The generated IL shows how the incoming labels on the phi correspond to the two predecessors of `@done`. The `@keep` block falls through to `@done`, so it needs no explicit jump.

```qbe
function w $clamp(w %x) {
@entry
  %negative =w csltw %x, 0
  jnz %negative, @below, @keep
@below
  jmp @done
@keep

@done
  %value =w phi @below 0, @keep %x
  ret %value
}

export function w $main() {
@entry
  %below =w call $clamp(w -5)
  %keep =w call $clamp(w 42)
  %wrong_below =w cnew %below, 0
  %wrong_keep =w cnew %keep, 42
  %status =w or %wrong_below, %wrong_keep
  ret %status
}
```
