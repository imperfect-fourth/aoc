let
  lib = import <nixpkgs/lib>;
  forest = map lib.strings.stringToCharacters (
    builtins.filter (x: x != "") (lib.splitString "\n" (builtins.readFile ./input.txt))
  );
  r = builtins.length forest;
  c = builtins.length (builtins.elemAt forest 0);
  isTree =
    i: j: i > -1 && j > -1 && i < r && j < c && ((builtins.elemAt (builtins.elemAt forest i) j) == "#");
  treeIdx = builtins.foldl' (
    acc: row:
    acc
    ++ [
      (builtins.concatLists (lib.lists.imap0 (i: t: if t == "#" then [ i ] else [ ]) row))
    ]
  ) [ ] forest;

  square_checker =
    rowcheck:
    lib.lists.imap0 (
      ri: rowi:
      lib.lists.imap0 (
        rj: rowj:
        if !(rowcheck ri rj) then
          [ ]
        else
          lib.lists.imap0 (
            i: ti:
            lib.lists.imap0 (
              j: tj:
              ti < tj
              && (
                let
                  dx = tj - ti;
                  dy = rj - ri;
                in
                isTree (rj + dx) (tj - dy) && isTree (ri + dx) (ti - dy)
              )
            ) rowj
          ) rowi
      ) treeIdx
    ) treeIdx;
  count_squares = rowchecker: lib.lists.count (x: x) (lib.lists.flatten (square_checker rowchecker));
in
{
  part1 = count_squares (ri: rj: ri == rj);
  part2 = count_squares (ri: rj: ri <= rj);
}
