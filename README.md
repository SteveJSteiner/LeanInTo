# LeanInTo

Experiment with Lean - A project for exploring the Lean theorem prover and functional programming language.

## What is Lean?

[Lean](https://lean-lang.org/) is both a functional programming language and an interactive theorem prover. It's designed for formalizing mathematics and writing verified software. Lean 4 is the latest version, featuring improved performance, better ergonomics, and enhanced metaprogramming capabilities.

## Quick Start

The fastest way to get started is using the bootstrap script:

```bash
./bootstrap.sh
```

This will automatically:
- Check for elan installation and offer to install it if needed
- Set up the Lean toolchain
- Verify all tools are working
- Optionally build the project

## Project Structure

```
LeanInTo/
├── bootstrap.sh           # Automated setup script
├── lakefile.lean          # Lake build configuration
├── lean-toolchain         # Specifies the Lean version
├── Main.lean              # Entry point for the executable
├── LeanInTo.lean          # Root module of the library
└── LeanInTo/              # Library source files
    └── Basic.lean         # Example Lean code
```

## Prerequisites

### Installing elan (Lean Version Manager)

[elan](https://github.com/leanprover/elan) is the Lean version manager, similar to rustup for Rust or nvm for Node.js. It automatically manages Lean toolchain installations.

**On Linux/macOS:**
```bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
```

**On Windows:**
Download and run the installer from the [elan releases page](https://github.com/leanprover/elan/releases).

After installation, add elan to your PATH (the installer will prompt you to do this).

### Verifying Installation

```bash
elan --version
lean --version
lake --version
```

## Getting Started

### 1. Clone and Setup

When you first enter the project directory, elan will automatically install the correct Lean version specified in `lean-toolchain`:

```bash
cd LeanInTo
```

### 2. Build the Project

Use Lake (Lean's build system and package manager) to build the project:

```bash
lake build
```

This will:
- Download and cache dependencies
- Compile all Lean files
- Create the executable

### 3. Run the Executable

After building, run the main executable:

```bash
lake exe leaninto
```

Or use the direct path:

```bash
./.lake/build/bin/leaninto
```

### 4. Interactive Development

For the best experience, use an editor with Lean support:

**Visual Studio Code (Recommended):**
1. Install the [Lean 4 extension](https://marketplace.visualstudio.com/items?itemName=leanprover.lean4)
2. Open the project folder
3. The extension will automatically use the project's Lean version

**Emacs:**
Install [lean4-mode](https://github.com/leanprover/lean4-mode)

**Neovim:**
Use [lean.nvim](https://github.com/Julian/lean.nvim)

## Lake Commands Reference

Lake is Lean's build system and package manager. Here are the most common commands:

```bash
# Build the project
lake build

# Build and run the executable
lake exe leaninto

# Clean build artifacts
lake clean

# Update dependencies
lake update

# Run a specific Lean file
lake env lean --run Main.lean
```

## Project Files Explained

### `lean-toolchain`

Specifies which version of Lean to use. elan reads this file and automatically installs/switches to the correct version.

```
leanprover/lean4:v4.13.0
```

### `lakefile.lean`

The Lake build configuration file. It defines:
- Package metadata
- Library targets
- Executable targets
- Dependencies

### `LeanInTo.lean`

The root module file that imports all library modules. This allows other projects to import your library with a single import statement.

### `Main.lean`

The entry point for the executable. Contains the `main` function that runs when you execute the program.

## Writing Lean Code

### Basic Example

See `LeanInTo/Basic.lean` for examples including:
- Simple functions
- Theorems and proofs
- Inductive types
- Pattern matching

### Testing Your Code

Lean has built-in support for evaluation and testing:

```lean
-- Use #eval to evaluate expressions
#eval add 2 3  -- Outputs: 5

-- Use #check to see the type of an expression
#check add     -- Outputs: add : Nat → Nat → Nat

-- Use #print to see definitions
#print add
```

## Adding Dependencies

To add dependencies to your project, edit `lakefile.lean`:

```lean
require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git"
```

Then run:
```bash
lake update
```

## Learning Resources

- [Lean Manual](https://lean-lang.org/lean4/doc/) - Official documentation
- [Theorem Proving in Lean 4](https://leanprover.github.io/theorem_proving_in_lean4/) - Comprehensive tutorial
- [Functional Programming in Lean](https://leanprover.github.io/functional_programming_in_lean/) - Learn Lean as a programming language
- [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/) - Mathematical formalization
- [Lean Zulip Chat](https://leanprover.zulipchat.com/) - Community forum

## Troubleshooting

### "Command not found: lean" or "Command not found: lake"

Make sure elan is properly installed and in your PATH. Restart your terminal after installation.

### Build errors after updating

Try cleaning the build cache:
```bash
lake clean
lake build
```

### Editor shows errors but code compiles

Restart your editor's Lean extension. In VS Code: `Ctrl+Shift+P` → "Lean 4: Restart Server"

## Contributing

This is an experimental project for learning Lean. Feel free to explore, break things, and learn!

## License

This project is open source and available for educational purposes.
