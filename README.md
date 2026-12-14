# Cube

[![Package Version](https://img.shields.io/hexpm/v/cube?style=for-the-badge&color=75618E)](https://hex.pm/packages/cube)
[![Hex Docs](https://img.shields.io/website?url=https%3A%2F%2Fcube.hexdocs.pm%2F&style=for-the-badge&label=hex&up_message=docs&up_color=FF891F&down_message=not%20found&down_color=lightgrey)](https://cube.hexdocs.pm/)
[![Tests](https://img.shields.io/github/actions/workflow/status/peregrinefinch/cube/test.yml?branch=main&style=for-the-badge&label=tests)](https://github.com/peregrinefinch/cube/actions/workflows/test.yml)

Build QBE intermediate language in Pooka. Cube follows the builder approach in [Glove](https://github.com/Willyboar/glove), with coverage tracked against the [QBE IL reference](https://c9x.me/compile/doc/il.html).

The [guide](docs/guide.md) builds and runs a native program with QBE. The [coverage guide](docs/coverage.md) describes the supported forms and what QBE checks.

## Installation

```sh
pooka add cube
```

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

## Licence

Apache 2.0. See [LICENSE](LICENSE).
