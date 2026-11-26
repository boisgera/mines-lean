import Lmd

def usage : IO Unit :=
  IO.println "Usage: lean-markdown LEAN-FILE"

def main (args : List String) : IO UInt32 := do
  match args with
  | [] =>
    usage
    return 1
  | filename :: _ =>
    let source ← IO.FS.readFile filename
    let md := source |> parse |> cleanUp |> toMarkdown
    IO.FS.writeFile (filename ++ ".md") md
    return 0
