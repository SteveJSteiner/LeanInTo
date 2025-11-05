import Lake
open Lake DSL

package «leaninto» where
  -- add package configuration options here

lean_lib «LeanInTo» where
  -- add library configuration options here

@[default_target]
lean_exe «leaninto» where
  root := `Main
