let
  lib = import <nixpkgs/lib>;
  forest = map (s: map (t: t == "#") (lib.strings.stringToCharacters s)) (
    builtins.filter (x: x != "") (lib.splitString "\n" (builtins.readFile ./input.txt))
  );
  isTree = i: j: treemap.${toString i}.${toString j} or false;
  treeIdx = builtins.concatLists (
    map (row: [
      (builtins.concatLists (lib.lists.imap0 (i: t: if t then [ i ] else [ ]) row))
    ]) forest
  );
  treemap = builtins.listToAttrs (
    lib.lists.imap0 (r: row: {
      name = toString r;
      value = builtins.listToAttrs (
        lib.lists.imap0 (c: t: {
          name = toString c;
          value = t;
        }) row
      );
    }) forest
  );
  square_checker =
    rowcheck:
    lib.lists.imap0 (
      ri: rowi:
      lib.lists.imap0 (
        rj: rowj:
        if !(rowcheck ri rj) then
          0
        else
          builtins.foldl' (
            acc: ti:
            acc
            + (builtins.foldl' (
              acc2: tj:
              acc2
              + (
                if
                  ti < tj
                  && (
                    let
                      dx = tj - ti;
                      dy = rj - ri;
                    in
                    isTree (rj + dx) (tj - dy) && isTree (ri + dx) (ti - dy)
                  )
                then
                  1
                else
                  0
              )
            ) 0 rowj)
          ) 0 rowi
      ) treeIdx
    ) treeIdx;
  sum = list: builtins.foldl' (s: n: s + n) 0 list;
  count_squares = rowchecker: sum (map sum (square_checker rowchecker));
in
{
  part1 = count_squares (ri: rj: ri == rj);
  part2 = count_squares (ri: rj: ri <= rj);
}
