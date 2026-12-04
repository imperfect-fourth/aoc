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
    instrn: d: i: j:
    if j >= builtins.length instrn then
      true
    else
      (lib.lists.elemAt instrn j == "?" || lib.lists.elemAt instrn i == lib.lists.elemAt instrn j)
      && (verify_index instrn d i (j + d));
  verify_interval =
    instrn: d: i:
    let
      l = builtins.length instrn;
    in
    if (i >= l) || (i + d >= l) then
      true
    else
      (lib.lists.elemAt instrn i == "?" || verify_index instrn d i (i + d))
      && verify_interval instrn d (i + 1);
  find_interval =
    instrn: i: j:
    if i >= j then
      j
    else if (verify_interval instrn i 0) then
      i
    else
      find_interval instrn (i + 1) j;
in
{
  part1 = builtins.foldl' (sum: n: sum + n) 0 (
    map (
      instrn:
      let
        ds = count_distinct instrn;
      in
      if ds == 0 then 1 else find_interval instrn ds (builtins.length instrn)
    ) instrns
  );
  part2 =
    let
      full_instrn = lib.lists.flatten instrns;
    in
    find_interval full_instrn 6 (builtins.length full_instrn);
}
