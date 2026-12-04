let
  lib = import <nixpkgs/lib>;
  instrns = map lib.strings.stringToCharacters (
    lib.lists.filter (x: x != "") (lib.splitString "\n" (builtins.readFile ./input.txt))
  );
  count_distinct =
    instrn:
    builtins.length (
      builtins.attrNames (
        builtins.foldl' (acc: i: if i != "?" then acc // { ${i} = i; } else acc) { } instrn
      )
    );
  verify_index =
    instrn: l: d: i: j:
    j >= l
    ||
      (lib.lists.elemAt instrn j == "?" || lib.lists.elemAt instrn i == lib.lists.elemAt instrn j)
      && (verify_index instrn l d i (j + d));
  verify_interval =
    instrn: l: d:
    builtins.length (
      builtins.genericClosure {
        startSet = [ { key = 0; } ];
        operator =
          { key }:
          if key + d >= l then
            [ ]
          else if (lib.lists.elemAt instrn key == "?" || verify_index instrn l d key (key + d)) then
            [ { key = (key + 1); } ]
          else
            [ ];
      }
    ) == l - d + 1;
  find_interval =
    instrn: l: i:
    if i >= l then
      l
    else if (verify_interval instrn l i) then
      i
    else
      find_interval instrn l (i + 1);
in
{
  part1 = builtins.foldl' (sum: n: sum + n) 0 (
    map (
      instrn:
      let
        ds = count_distinct instrn;
      in
      if ds == 0 then 1 else find_interval instrn (builtins.length instrn) ds
    ) instrns
  );
  part2 =
    let
      full_instrn = lib.lists.flatten instrns;
    in
    find_interval full_instrn (builtins.length full_instrn) 6;
}
