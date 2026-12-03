let
  lib = import <nixpkgs/lib>;
  ids = lib.filter (x: x != "") (lib.splitString "\n" (builtins.readFile ./input.txt));
  counts = lib.mapAttrsToList (id: group: {
    inherit id;
    count = builtins.length group;
  }) (builtins.groupBy (x: x) ids);
  sorted = lib.sort (x: y: x.count > y.count) counts;
  mul = builtins.foldl' (m: c: m * (lib.toInt c.id)) 1;
in
{
  part1 = mul (lib.take 3 sorted);
  part2 = mul (lib.takeEnd 3 sorted);
}
