# sema-example

Greeting utilities demonstrating the sema-lisp package conventions.

> This is the template package for the `sema-lisp` org. Copy it, rename
> `sema-example` and the `example/` prefix to your package name, and replace the
> functions. Conventions live in [STYLE.md](../STYLE.md).

## Install

```bash
sema pkg add sema-example                        # registry
sema pkg add github.com/sema-lisp/sema-example   # git
```

## Quick start

```sema
(import "sema-example")

(example/greet "world")
; => "Hello, World!"

(example/greet "ada" {:greeting "Hei" :punct "?"})
; => "Hei, Ada?"
```

## API

| Function | Description |
|---|---|
| `(example/greet name opts?)` | Greet a name, capitalized. Options: `:greeting`, `:punct` |
| `(example/greet-all names)` | Greet every name in a list |
| `(example/shout! name)` | Greeting in uppercase; errors on empty name |

### `example/greet`

```sema
(example/greet name)
(example/greet name {:greeting "Hello" :punct "!"})
```

Returns `"<greeting>, <Name><punct>"`. `name` must be a string — anything else
raises an error.

### `example/greet-all`

```sema
(example/greet-all (list "x" "y"))
; => ("Hello, X!" "Hello, Y!")
```

### `example/shout!`

```sema
(example/shout! "bob")
; => "HELLO, BOB!"
```

Raises an error if `name` is empty.

## Testing

```bash
sema pkg add sema-test   # once
sema tests.sema
```

## License

MIT
