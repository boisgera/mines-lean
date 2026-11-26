import Mathlib

/-!
Source: https://github.com/leanprover-community/lean4web

On can give a link to the Lean playground `https://live.lean-lang.org`
with pre-filled contents: use "https://live.lean-lang.org#code=..."
where the ellipsis stands for the a URI component encoding of the source code.

About encodeURIComponent: [MDN/Javascript docs]

[MDN/Javascript docs]: https://developer.mozilla.org/en/docs/Web/JavaScript/Reference/Global_Objects/encodeURIComponent
-/

/-!
Notes:

In the first stage, we
  - encode everything with the %XX scheme,
  - interpret no filename as request for usage
  - drop anything after the first command-line argument.

-/

namespace Hex

def allDigits := "0123456789ABCDEF".toList

def code(n : UInt8) : String :=
  let i := (n / 16).toNat
  let j := (n % 16).toNat
  allDigits[i]!.toString ++ allDigits[j]!.toString

#guard code 0 = "00"
#guard code 1 = "01"
#guard code 9 = "09"
#guard code 10 = "0A"
#guard code 16 = "10"
#guard code 255 = "FF"

end Hex

namespace URI

def encodeAll (s : String) : String :=
  let bytes : List UInt8 := s.toUTF8.data.toList
  let hex := bytes.map (fun byte => s!"%{Hex.code byte}")
  "".intercalate hex

#guard encodeAll "A B C" = "%41%20%42%20%43"

/-!

> encodeURIComponent() [...] escapes all characters except:
>     A–Z a–z 0–9 - _ . ! ~ * ' ( )

-/

def encodeMinimal (s : String) : String :=
  let bytes : List UInt8 := s.toUTF8.data.toList
  let hex := bytes.map
    fun byte =>
      let char := byte.toChar
      if (
        ('A' ≤ char && char ≤ 'Z') ||
        ('a' ≤ char && char ≤ 'z')||
        ('0' ≤ char && char ≤ '9') ||
        "-_.!~*'()".contains char
      ) then
        char.toString
      else
        s!"%{Hex.code byte}"
  "".intercalate hex

#guard encodeMinimal "A B C" = "A%20B%20C"

def encode := encodeMinimal

end URI

namespace LeanLive

def uri (source : String) : String :=
  let encodedSource := URI.encode source
  s!"https://live.lean-lang.org/#code={encodedSource}"

#eval uri "def two := 1 + 1"

/--
info: https://live.lean-lang.org/#code=def%20two%20%3A%3D%201%20%2B%201-/
#guard_msgs in
#eval IO.println (uri "def two := 1 + 1")

end LeanLive

def usage : IO Unit :=
  IO.println "Usage: lean-live LEAN-FILENAME"

def main (args : List String) : IO Unit := do
  match args with
  | [] => usage
  | filename :: _ =>
    let source ← IO.FS.readFile filename
    IO.println (LeanLive.uri source)
