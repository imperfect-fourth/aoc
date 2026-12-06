let
  lib = import <nixpkgs/lib>;
  conns = builtins.foldl' (
    acc: s:
    let
      conn = lib.splitString "-" s;
      o = lib.lists.elemAt conn 0;
      ds = lib.splitString "," (lib.lists.elemAt conn 1);
      tacc = acc // {
        ${o} = lib.unique ((acc.${o} or [ ]) ++ ds);
      };
    in
    builtins.foldl' (acc: i: acc // { ${i} = lib.unique ((acc.${i} or [ ]) ++ [ o ]); }) tacc ds
  ) { } (lib.splitString "\n" (lib.trim (builtins.readFile ./input.txt)));

  sqrt =
    n: lo: hi:
    if lo > hi then
      hi
    else
      let
        mid = lo + ((hi - lo) / 2);
        sq = mid * mid;
      in
      if sq == n then
        mid
      else if sq < n then
        sqrt n (mid + 1) hi
      else
        sqrt n lo (mid - 1);

  length =
    let
      n = builtins.length (builtins.attrNames conns);
    in
    sqrt n 1 (n / 2);
  halfDepth = length - 1;

  corners = builtins.foldl' (
    acc: i: if builtins.length conns.${i} == 2 then acc ++ [ i ] else acc
  ) [ ] (builtins.attrNames conns);
  cornerA = lib.lists.elemAt corners 0;

  depthMap =
    start:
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
    };

  halfDepthElems =
    start: map (item: item.key) (builtins.filter (item: item.depth == halfDepth) (depthMap start));
  halfDepthElemsA = halfDepthElems cornerA;
  cornerAAdjacent = builtins.filter (c: builtins.elem c halfDepthElemsA) corners;
  cornerB = builtins.elemAt cornerAAdjacent 0;

  depthMapA = builtins.listToAttrs (
    map (item: {
      name = item.key;
      value = item.depth;
    }) (depthMap cornerA)
  );
  depthMapB = builtins.listToAttrs (
    map (item: {
      name = item.key;
      value = item.depth;
    }) (depthMap cornerB)
  );
  lightXY = l: [
    ((depthMapA.${l} - depthMapB.${l} + halfDepth) / 2)
    ((depthMapA.${l} + depthMapB.${l} - halfDepth) / 2)
  ];
  startXY = builtins.listToAttrs (
    map
      (l: {
        name = l;
        value = lightXY l;
      })
      [
        "1"
        "2"
        "3"
      ]
  );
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
    (u: v: [
      u
      v
    ])
    (u: v: [
      (0 - u)
      v
    ])
    (u: v: [
      u
      (-v)
    ])
    (u: v: [
      (-u)
      (-v)
    ])
    (u: v: [
      v
      u
    ])
    (u: v: [
      v
      (-u)
    ])
    (u: v: [
      (-v)
      u
    ])
    (u: v: [
      (-v)
      (-u)
    ])
  ];

  getShift =
    transform:
    let
      xy1 = startXY."1";
    in
    lib.lists.imap0 (i: v: (builtins.elemAt knownXY."1" i) - v) (
      transform (builtins.elemAt xy1 0) (builtins.elemAt xy1 1)
    );

  applyShift = cords: shift: [
    ((builtins.elemAt cords 0) + (builtins.elemAt shift 0))
    ((builtins.elemAt cords 1) + (builtins.elemAt shift 1))
  ];

  actualTransform = builtins.elemAt (builtins.filter (
    t:
    let
      s = getShift t;
    in
    builtins.all (
      l:
      let
        k = knownXY.${l};
        xy = startXY.${l};
      in
      applyShift (t (builtins.elemAt xy 0) (builtins.elemAt xy 1)) s == k
    ) (builtins.attrNames knownXY)
  ) transforms) 0;
in
{
  part1 = lib.intersectLists (halfDepthElems cornerA) (halfDepthElems cornerB);
  part2 =
    let
      xy = lightXY "2026";
      s = getShift actualTransform;
    in
    applyShift (actualTransform (builtins.elemAt xy 0) (builtins.elemAt xy 1)) s;
}
