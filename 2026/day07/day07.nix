let
  lib = import <nixpkgs/lib>;
  instrns =
    let
      lines = lib.splitString "\n" (lib.trim (builtins.readFile ./input.txt));
    in
    builtins.listToAttrs (
      map (
        line:
        let
          s = lib.splitString " " line;
        in
        {
          name = builtins.elemAt s 0;
          value = lib.sublist 1 100 s;
        }
      ) lines
    );

  fromI = s: lib.join "," (map (i: lib.toString (0 - i)) (parseCords s));

  fullInstrns =
    let
      missing = builtins.foldl' (
        m: name:
        let
          instrn = instrns.${name};
        in
        if builtins.elemAt instrn 2 == "from" then
          let
            f = builtins.elemAt instrn 3;
          in
          m
          // {
            ${f} =
              instrns.${f} or [
                "is"
                (fromI (builtins.elemAt instrn 1))
                "from"
                name
              ];
          }
        else
          m
      ) { } (builtins.attrNames instrns);
    in
    instrns // missing;

  parseCords =
    s:
    map (c: lib.toInt (if lib.substring 0 1 c == "+" then lib.substring 1 1000 c else c)) (
      lib.splitString "," s
    );
  at = parseCords;
  from = lib.zipListsWith (l: m: l + m);
  between = lib.zipListsWith (l: m: (l + m) / 2);

  cords = builtins.mapAttrs (name: _: getCords name) fullInstrns;

  getCords =
    name:
    let
      instrn = fullInstrns.${name};
    in
    if builtins.elemAt instrn 1 == "at" then
      at (builtins.elemAt instrn 2)
    else if builtins.elemAt instrn 2 == "from" then
      let
        ref = builtins.elemAt instrn 3;
      in
      from (cords.${ref} or (getCords cords ref)) (parseCords (builtins.elemAt instrn 1))
    else
      let
        ref1 = builtins.elemAt instrn 2;
        ref2 = builtins.elemAt instrn 4;
      in
      between (cords.${ref1} or (getCords cords ref1)) (cords.${ref2} or (getCords cords ref2));
in
{
  part1 = cords."SHOVEL";
  #  part2 = cords."X";
}
