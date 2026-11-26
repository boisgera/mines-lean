inductive Block where
| text (string : String)
| code (string : String)
deriving Repr, BEq

inductive State where
| text
| code
deriving BEq

def openMarkdown := "/-!" -- Convert module docstrings to Markdown
def closeMarkdown := "-/"

def flush (as : String -> Block) (blocks : List Block) (buffer: List String) :
  List Block × List String :=
  if !buffer.isEmpty then
    let block := buffer |>.reverse |> "\n".intercalate |> as
    let blocks := block :: blocks
    let buffer := []
    (blocks, buffer)
  else
    (blocks, buffer)

#guard flush (as := Block.code) [] [] == ([], [])
#guard flush (as := Block.code) [] ["b", "a"] == ([.code "a\nb"], [])
#guard flush (as := Block.text) [.code "x"] ["a"] == ([.text "a", .code "x"], [])

def parse (source : String) : List Block := Id.run do
  let lines := source.splitOn "\n"
  let mut blocks : List Block := []
  let mut buffer : List String := []
  let mut state := State.code
  for line in lines do
    if line == openMarkdown then
      (blocks, buffer) := flush (as := Block.code) blocks buffer
      state := State.text
    else if line == closeMarkdown then
      -- 🐉 Wrap up only if you know that you are parsing a module docstring.
      -- (The end marker could close a declaration docstring or a comment)
      if state == .text then
        (blocks, buffer) := flush (as := Block.text) blocks buffer
        state := State.code
      else
        buffer := line :: buffer
    else
      buffer := line :: buffer
  (blocks, _) := flush (as := Block.code) blocks buffer
  return blocks.reverse

#guard parse "def a := 1" == [.code "def a := 1"]
#guard parse "/-!\nHello\n-/" == [.text "Hello"]
#guard parse "/-!\nHello\n-/\ndef a := 1" == [.text "Hello", .code "def a := 1"]
#guard parse "def a := 1\n/-!\nHello\n-/" == [.code "def a := 1", .text "Hello"]
#guard parse "/-! Hello -/" == [.code "/-! Hello -/"]
#guard parse "/--\nDoc\n-/\ndef a := 1" == [.code "/--\nDoc\n-/\ndef a := 1"]
#guard parse "/-\nNote\n-/\n/-!\nHello\n-/" == [.code "/-\nNote\n-/", .text "Hello"]

def cleanUp (blocks : List Block) : List Block :=
  match blocks with
  | [] => []
  | (.text string) :: rest => (.text string) :: (cleanUp rest)
  | (.code string) :: rest =>
    let string := string.trimAscii.toString
    if string.isEmpty then
      cleanUp rest
    else
      (.code string) :: cleanUp rest

#guard cleanUp [] == []
#guard cleanUp [.code "\n\ndef a := 1\n"] == [.code "def a := 1"]
#guard cleanUp [.code "\n \n", .text "Hello"] == [.text "Hello"]
#guard cleanUp [.text "\nHello\n"] == [.text "\nHello\n"]

def toMarkdown (blocks : List Block) : String := Id.run do
  let mut markdown := ""
  for block in blocks do
    match block with
    | .text string => markdown := markdown ++ "\n" ++ string ++ "\n"
    | .code string => markdown := markdown ++ "\n```lean4\n" ++ string ++ "\n```\n"
  return markdown

#guard toMarkdown [] == ""
#guard toMarkdown [.text "Hello"] == "\nHello\n"
#guard toMarkdown [.code "def a := 1"] == "\n```lean4\ndef a := 1\n```\n"
#guard toMarkdown [.text "Hello", .code "def a := 1"]
  == "\nHello\n\n```lean4\ndef a := 1\n```\n"

#guard ("/-!\nI ❤️ lemons!\n-/\n\ndef lemon := 1\n" |> parse |> cleanUp |> toMarkdown)
  == "\nI ❤️ lemons!\n\n```lean4\ndef lemon := 1\n```\n"
