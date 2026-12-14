# Generating a native program

Add Cube and the Pooka standard library to a project. Save this program as `src/main.pooka`.

```pooka
module main

import cube.{Block, Parameters}
import pooka/io

main() {
  let entry = Block("entry", [], cube.return_value(cube.integer(0)))
  let program = cube.function(
    "main",
    [cube.exported()],
    Parameters(None, [], False),
    Some(cube.abi(cube.Base.W)),
    [entry]
  )
  io.println(cube.render([program]))
}
```

Generate the IL, compile it to assembly with QBE, and link it with your C toolchain.

```sh
pooka run > demo.ssa
qbe -o demo.s demo.ssa
cc demo.s -o demo
./demo
```

The executable exits with status zero.
