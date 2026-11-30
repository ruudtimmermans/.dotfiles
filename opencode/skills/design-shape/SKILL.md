---
name: Design Shape
description: "Settle types, signatures and module boundaries before writing a plan for work that crosses a function, layer or API boundary."
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

Builders copy what the plan shows them, so the shape you choose is the shape you get. Settle it before you write steps.

## Steps

1. Trace every place the change touches: callers, routes, views, jobs, API consumers, tests.
2. Sketch two different shapes: where the logic lives, the signatures, the types, the contract. For Laravel that means the route, the controller or action, the model or service, the Form Request and the API Resource. For SvelteKit it means the `load` function, the component tree and the shape of the API call. Pick the shape where each piece of state has one owner, each task has one way to do it, and callers need to know the least.
3. Check the pick against the principles below.
4. Put the chosen interface into the plan: exact signatures, names, and the contract between layers. Name the seam where tests assert.

Redesign instead of patching when workarounds keep piling up.

## Principles

Use this vocabulary: **module** (anything with an interface and an implementation), **interface** (everything a caller must know: types, invariants, ordering, errors, config), **seam** (where an interface lives and behavior can change without editing in place).

- **Deep modules.** A lot of behavior behind a small interface. If the interface is nearly as complex as the implementation, the module is shallow, so fold it into its caller.
- **Deletion test.** Imagine deleting the module. If complexity vanishes, it was a pass-through. If it reappears in N callers, the module earns its place.
- **One adapter is a hypothetical seam, two is a real one.** Add a seam only where something actually varies across it. A single caller stays a plain function.
- **The interface is the test surface.** Tests and callers cross the same seam. If you want to test past the interface, the shape is wrong.
- **Testable by construction.** The module accepts its dependencies and returns results instead of creating collaborators or mutating shared state.
- **Pay for abstractions.** A new class, layer or interface must remove duplication that exists today. Prefer the smallest shape that meets the requirement.
