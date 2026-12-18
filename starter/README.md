# starter

The template for new libraries in [haxelib-monorepo](https://github.com/aljazmc/haxelib-monorepo): it greets a given name, or the world when no name is given.

```haxe
trace(starter.Greeter.greet("Ada")); // Hello, Ada!
trace(starter.Greeter.greet());      // Hello, world!
```

Install it with `haxelib install starter`, and use it with `-lib starter`.
