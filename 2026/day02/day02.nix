let
  lib = import <nixpkgs/lib>;

  # i know i can directly declare idx = { r=0; o=1; y=2; g=3; b=4; v=5 } but this way i get to learn more about the language
  idx = builtins.foldl' (acc: v: acc // v) { } (
    lib.lists.imap0 (i: v: { ${v} = i; }) (lib.strings.stringToCharacters "roygbv")
  );

  instrn = builtins.filter (c: c != "\n") (
    lib.malib.strings.stringToCharacters (builtins.readFile ./input.txt)
  );

  accumulator =
    builtins.foldl'
      (
        state: c:
        let
          ci = idx.${c};
          diff = ci - state.prev;
        in
        state
        // {
          sum = state.sum + (if diff > 0 then diff else 6 + diff);
          prev = ci;
        }
      )
      {
        prev = 0;
        sum = 0;
      };

  improved_instrn = builtins.sort (
    a: b:
    let
      ai = idx.${a};
      bi = idx.${b};
    in
    (if ai == 0 then 6 else ai) > (if bi == 0 then 6 else bi)
  ) instrn;
in
{
  part1 = (accumulator instrn).sum;
  part2 = (accumulator improved_instrn).sum;
}
