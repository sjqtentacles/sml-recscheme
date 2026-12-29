(* Tests for sml-recscheme: catamorphisms, anamorphisms, paramorphisms and
   hylomorphisms over the list functor and a binary-tree functor, plus direct
   use of the generic engine. Reference values are computed by hand. *)

structure Tests =
struct
  open Harness
  structure R = Recscheme
  structure L = Recscheme.ListR
  structure T = Recscheme.TreeR

  (* direct (non-scheme) references for cross-checking *)
  fun directFact 0 = 1 | directFact n = n * directFact (n - 1)
  fun rangeList n = List.tabulate (n, fn i => i + 1)

  fun runAll () =
    let
      (* ------------------- list functor: cata ------------------- *)
      val () = section "ListR: fromList / toList"
      val l10 = L.fromList [1,2,3,4,5,6,7,8,9,10]
      val () = checkIntList "toList round-trips" ([1,2,3,4,5,6,7,8,9,10], L.toList l10)
      val () = checkIntList "fromList [] -> []" ([], L.toList (L.fromList []))
      val () = checkIntList "singleton" ([42], L.toList (L.fromList [42]))

      val () = section "ListR: cata (sum / product / length)"
      val () = checkInt "cata sum [1..10] = 55" (55, L.sum l10)
      val () = checkInt "cata sum [] = 0" (0, L.sum (L.fromList []))
      val () = checkInt "cata product [1..5] = 120" (120, L.product (L.fromList [1,2,3,4,5]))
      val () = checkInt "cata product [] = 1" (1, L.product (L.fromList []))
      val () = checkInt "cata length [1..10] = 10" (10, L.length l10)
      val () = checkInt "cata length [] = 0" (0, L.length (L.fromList []))

      val () = section "ListR: ana (range) + round-trip"
      val () = checkIntList "range 10 = [1..10]" (rangeList 10, L.toList (L.range 10))
      val () = checkIntList "range 1 = [1]" ([1], L.toList (L.range 1))
      val () = checkIntList "range 0 = []" ([], L.toList (L.range 0))
      val () = checkInt "cata sum of (range 100) = 5050" (5050, L.sum (L.range 100))
      (* ana build [1..n] then cata back round-trips *)
      val () = check "ana then cata round-trips for n=1..20"
                 (List.all (fn n => L.toList (L.range n) = rangeList n)
                           (rangeList 20))

      val () = section "ListR: para (tails)"
      val () = check "tails [1,2,3]"
                 (L.tails (L.fromList [1,2,3]) = [[1,2,3],[2,3],[3],[]])
      val () = check "tails []" (L.tails (L.fromList []) = [[]])
      val () = check "tails [9]" (L.tails (L.fromList [9]) = [[9],[]])
      val () = checkInt "number of tails of [1..5] = 6"
                 (6, List.length (L.tails (L.fromList [1,2,3,4,5])))

      val () = section "ListR: hylo (factorial, no intermediate list)"
      val () = checkInt "factorial 0 = 1" (1, L.factorial 0)
      val () = checkInt "factorial 1 = 1" (1, L.factorial 1)
      val () = checkInt "factorial 5 = 120" (120, L.factorial 5)
      val () = checkInt "factorial 6 = 720" (720, L.factorial 6)
      val () = checkInt "factorial 10 = 3628800" (3628800, L.factorial 10)
      val () = check "hylo factorial = direct for 0..10"
                 (List.all (fn n => L.factorial n = directFact n)
                           (List.tabulate (11, fn i => i)))
      (* hylo equals cata-after-ana of the same alg/coalg *)
      val () = checkInt "hylo 7 = cata(sum-ish via product) check"
                 (directFact 7, L.factorial 7)

      (* ------------------- tree functor ------------------- *)
      val () = section "TreeR: build / toList / sum / product"
      (* tree: branch(branch(leaf 1, leaf 2), leaf 3) *)
      val t = T.branch (T.branch (T.leaf 1, T.leaf 2), T.leaf 3)
      val () = checkIntList "toList leaves L->R" ([1,2,3], T.toList t)
      val () = checkInt "sum leaves" (6, T.sum t)
      val () = checkInt "product leaves" (6, T.product t)
      val () = checkInt "leaf sum" (5, T.sum (T.leaf 5))
      val () = checkInt "depth of t" (3, T.depth t)
      val () = checkInt "depth of single leaf" (1, T.depth (T.leaf 9))
      val () = checkInt "leaves count" (3, T.leaves t)

      val () = section "TreeR: ana (fromRange) + cata"
      val tr = T.fromRange (1, 8)        (* leaves 1..8 *)
      val () = checkIntList "fromRange leaves" ([1,2,3,4,5,6,7,8], T.toList tr)
      val () = checkInt "sum of fromRange(1,8) = 36" (36, T.sum tr)
      val () = checkInt "leaves of fromRange(1,8) = 8" (8, T.leaves tr)
      val () = checkInt "fromRange(5,5) single leaf sum" (5, T.sum (T.fromRange (5,5)))
      val () = checkIntList "fromRange(1,1)" ([1], T.toList (T.fromRange (1,1)))
      (* ana build then cata back: leaves equal the range *)
      val () = check "tree ana then cata leaves = range for hi=1..16"
                 (List.all (fn n => T.toList (T.fromRange (1, n)) = rangeList n)
                           (rangeList 16))

      val () = section "TreeR: hylo (sumRange, no intermediate tree)"
      val () = checkInt "sumRange(1,8) = 36" (36, T.sumRange (1, 8))
      val () = checkInt "sumRange(1,100) = 5050" (5050, T.sumRange (1, 100))
      val () = checkInt "sumRange = sum o fromRange"
                 (T.sum (T.fromRange (1, 50)), T.sumRange (1, 50))
      val () = checkInt "sumRange(7,7) = 7" (7, T.sumRange (7, 7))

      val () = section "TreeR: range boundaries"
      fun raisesDomain f = (ignore (f ()); false) handle Domain => true | _ => false
      val () = check "fromRange (5,3) raises Domain"
                 (raisesDomain (fn () => T.fromRange (5, 3)))
      val () = check "fromRange (1,0) raises Domain"
                 (raisesDomain (fn () => T.fromRange (1, 0)))
      val () = check "sumRange (5,3) raises Domain"
                 (raisesDomain (fn () => T.sumRange (5, 3)))
      val () = checkIntList "fromRange across zero"
                 ([~3,~2,~1,0,1,2], T.toList (T.fromRange (~3, 2)))
      (* both ends above 2^30: lo + hi does not fit a 32-bit int *)
      val () = checkIntList "fromRange above 2^30"
                 ([1073741824, 1073741825], T.toList (T.fromRange (1073741824, 1073741825)))
      val () = checkIntList "fromRange up to 2^31 - 1"
                 ([2147483645, 2147483646, 2147483647],
                  T.toList (T.fromRange (2147483645, 2147483647)))
      val () = checkInt "sumRange single leaf at 2^31 - 1"
                 (2147483647, T.sumRange (2147483647, 2147483647))

      (* ------------------- generic engine used directly ------------------- *)
      val () = section "generic engine: direct cata/ana/hylo"
      (* cata directly with ListR's out & fmap *)
      val gsum = R.cata L.out L.fmap (fn L.NilF => 0 | L.ConsF (x, acc) => x + acc)
      val () = checkInt "R.cata sum [1..10]" (55, gsum l10)
      val gToList = R.cata T.out T.fmap (fn T.LeafF n => [n] | T.BranchF (a, b) => a @ b)
      val () = checkIntList "R.cata tree toList" ([1,2,3], gToList t)
      (* ana directly to build a list mu *)
      val gRange = R.ana L.inn L.fmap (fn k => if k > 5 then L.NilF else L.ConsF (k, k + 1))
      val () = checkIntList "R.ana range 5" ([1,2,3,4,5], L.toList (gRange 1))
      (* hylo directly: factorial *)
      val gFact = R.hylo L.fmap
                    (fn L.NilF => 1 | L.ConsF (x, acc) => x * acc)
                    (fn k => if k <= 0 then L.NilF else L.ConsF (k, k - 1))
      val () = checkInt "R.hylo factorial 6" (720, gFact 6)
      (* para directly: tails length *)
      val gSpineLen = R.para L.out L.fmap
                        (fn L.NilF => 0 | L.ConsF (_, (_, n)) => 1 + n)
      val () = checkInt "R.para spine-length of [1..4] = 4" (4, gSpineLen (L.fromList [1,2,3,4]))
    in
      Harness.run ()
    end

  val run = runAll
end
