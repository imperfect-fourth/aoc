let
  lib = import <nixpkgs/lib>;
  conns = lib.zipAttrsWith (_: lib.unique) (
    lib.concatMap (
      line:
      let
        conn = lib.splitString "-" line;
        o = lib.lists.elemAt conn 0;
      in
      lib.concatMap (d: [
        { ${o} = d; }
        { ${d} = o; }
      ]) (lib.splitString "," (lib.lists.elemAt conn 1))
    ) (lib.splitString "\n" (lib.trim (builtins.readFile ./input.txt)))
  );

  lights = builtins.attrNames conns;
  corners = builtins.filter (i: builtins.length conns.${i} == 2) lights;

  cornerA = lib.lists.elemAt corners 0;

  depthMap =
    start:
    builtins.listToAttrs (
      map
        (item: {
          name = item.key;
          value = item.depth;
        })
        (
          builtins.genericClosure {
            startSet = [
              {
                key = start;
                depth = 0;
              }
            ];
            operator =
              item:
              map (n: {
                key = n;
                depth = item.depth + 1;
              }) conns.${item.key};
          }
        )
    );

  cornerAAdjacent = builtins.filter (
    c: depthMapA.${c} == halfDepth && builtins.elem c corners
  ) corners;
  cornerB = builtins.elemAt cornerAAdjacent 0;

  depthMapA = depthMap cornerA;
  depthMapB = depthMap cornerB;

  halfDepth = (lib.foldl' lib.max 0 (builtins.attrValues depthMapA)) / 2;
  lightXY = l: {
    x = ((depthMapA.${l} - depthMapB.${l} + halfDepth) / 2);
    y = ((depthMapA.${l} + depthMapB.${l} - halfDepth) / 2);
  };

  startXY = {
    "1" = lightXY "1";
    "2" = lightXY "2";
    "3" = lightXY "3";
  };
  knownXY = {
    "1" = [
      47
      30
    ];
    "2" = [
      29
      59
    ];
    "3" = [
      56
      35
    ];
  };
  transforms = [
    ({ x, y }: [
      x
      y
    ])
    ({ x, y }: [
      (-x)
      y
    ])
    ({ x, y }: [
      x
      (-y)
    ])
    ({ x, y }: [
      (-x)
      (-y)
    ])
    ({ x, y }: [
      y
      x
    ])
    ({ x, y }: [
      y
      (-x)
    ])
    ({ x, y }: [
      (-y)
      x
    ])
    ({ x, y }: [
      (-y)
      (-x)
    ])
  ];

  getShift = transform: lib.zipListsWith (k: v: k - v) knownXY."1" (transform startXY."1");
  applyShift = cords: shift: lib.zipListsWith (a: b: a + b) cords shift;

  actualTransform = builtins.foldl' (
    f: t:
    let
      s = getShift t;
    in
    if applyShift (t startXY."2") s == knownXY."2" && applyShift (t startXY."3") s == knownXY."3" then
      (xy: applyShift (t xy) s)
    else
      f
  ) (l: l) transforms;
in
{
  part1 = builtins.filter (x: depthMapA.${x} == halfDepth && depthMapB.${x} == halfDepth) lights;
  part2 = actualTransform (lightXY "2026");
}
