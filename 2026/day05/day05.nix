let
  lib = import <nixpkgs/lib>;
  ops = map lib.strings.stringToCharacters (
    lib.splitString " " (lib.trim (builtins.readFile ./input.txt))
  );
  oct = n: lib.toInt (lib.concatMapStrings toString (lib.toBaseDigits 8 n));
  convert = f: t: (n: lib.toInt (lib.replaceString f t (lib.toString n)));
  opToFn =
    op:
    let
      e = lib.lists.elemAt op 1;
    in
    if e == "/" then
      (n: n / (lib.toInt (lib.lists.elemAt op 2)))
    else if e == "*" then
      (n: n * (lib.toInt (lib.lists.elemAt op 2)))
    else if e == "o" then
      oct
    else if e == "b" then
      (n: n / 10)
    else if builtins.length op > 3 then
      convert e (lib.lists.elemAt op 4)
    else
      (n: n * 10 + (lib.toInt e));
  generate =
    opFns: depth:
    builtins.genericClosure {
      startSet = [
        {
          key = 0;
          depth = 0;
          orig = 0;
        }
      ];
      operator =
        item:
        if item.depth == depth then
          [ ]
        else
          (map (
            f:
            let
              n = f item.key;
            in
            if n >= 10000 then
              item
            else
              {
                key = f item.key;
                depth = item.depth + 1;
                orig = item.key;
              }
          ) opFns);
    };
in

{
  part1 = builtins.foldl' (sum: item: sum + item.key) 0 (generate (map opToFn ops) 3);
  part2 = builtins.foldl' (sum: item: sum + item.key) 0 (generate (map opToFn ops) (-1));
}
