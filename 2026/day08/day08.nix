let
  lib = import <nixpkgs/lib>;
  inherit
    (
      let
        lines = map (lib.splitString " ") (lib.splitString "\n" (lib.trim (builtins.readFile ./input.txt)));
      in
      {
        pseed = lib.strings.stringToCharacters (builtins.elemAt (builtins.elemAt lines 0) 1);
        pstart = lib.toInt (builtins.elemAt (builtins.elemAt lines 1) 2);
        plength = lib.toInt (builtins.elemAt (builtins.elemAt lines 2) 2);
      }
    )
    pseed
    pstart
    plength
    ;

  initLength = builtins.length pseed;

  sqrt =
    x:
    let
      go = g: i: if i == 0 then g else go ((g + x / g) / 2.0) (i - 1);
    in
    go (x * 1.0) 40;

  backtrack =
    i:
    let
      previ =
        let
          ni = i - initLength;
          stepn = lib.ceil (((sqrt (8 * ni)) - 1) / 2);
          stepntotal = (stepn * (stepn + 1)) / 2;
          dist = stepntotal - ni;
        in
        stepn + dist;
    in
    if previ <= initLength then builtins.elemAt pseed (previ - 1) else backtrack previ;

in
{
  part1 = lib.join "" (map backtrack (builtins.genList (n: n + pstart) plength));
  part2 = lib.join "" (map backtrack (builtins.genList (n: n + pstart + 100000000000000) plength));
}
