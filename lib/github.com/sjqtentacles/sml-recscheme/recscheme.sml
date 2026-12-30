(* recscheme.sml - recursion schemes over functor fixpoints.

   The generic schemes are written once in terms of an explicitly-supplied
   `out`/`inn` and `fmap` (the hand-rolled Functor dictionary). Each concrete
   functor below specialises them by baking in its own dictionary. *)

structure Recscheme :> RECSCHEME =
struct

  (* ---- generic engine ---- *)
  fun cata out fmap alg =
    let fun c m = alg (fmap c (out m)) in c end

  fun ana inn fmap coalg =
    let fun a seed = inn (fmap a (coalg seed)) in a end

  fun para out fmap alg =
    let fun p m = alg (fmap (fn t => (t, p t)) (out m)) in p end

  fun hylo fmap alg coalg =
    let fun h seed = alg (fmap h (coalg seed)) in h end

  (* ---- the list functor ---- *)
  structure ListR =
  struct
    (* alias the generic engine before shadowing the names below *)
    val gcata = cata and gana = ana and gpara = para and ghylo = hylo

    datatype 'a base = NilF | ConsF of int * 'a
    datatype mu = In of mu base

    fun out (In x) = x
    val inn = In
    fun fmap _ NilF = NilF
      | fmap f (ConsF (x, a)) = ConsF (x, f a)

    fun cata alg = gcata out fmap alg
    fun ana coalg = gana inn fmap coalg
    fun para alg = gpara out fmap alg
    fun hylo alg coalg = ghylo fmap alg coalg

    fun fromList xs =
      ana (fn [] => NilF | (y :: ys) => ConsF (y, ys)) xs
    fun toList m =
      cata (fn NilF => [] | ConsF (x, acc) => x :: acc) m
    fun range n =
      ana (fn k => if k > n then NilF else ConsF (k, k + 1)) 1

    fun sum m = cata (fn NilF => 0 | ConsF (x, acc) => x + acc) m
    fun product m = cata (fn NilF => 1 | ConsF (x, acc) => x * acc) m
    fun length m = cata (fn NilF => 0 | ConsF (_, acc) => 1 + acc) m

    fun tails m =
      para (fn NilF => [[]]
             | ConsF (x, (rest, ts)) => (x :: toList rest) :: ts) m

    fun factorial n =
      hylo (fn NilF => 1 | ConsF (x, acc) => x * acc)
           (fn k => if k <= 0 then NilF else ConsF (k, k - 1))
           n
  end

  (* ---- a binary-tree functor ---- *)
  structure TreeR =
  struct
    val gcata = cata and gana = ana and gpara = para and ghylo = hylo

    datatype 'a base = LeafF of int | BranchF of 'a * 'a
    datatype mu = In of mu base

    fun out (In x) = x
    val inn = In
    fun fmap _ (LeafF n) = LeafF n
      | fmap f (BranchF (l, r)) = BranchF (f l, f r)

    fun cata alg = gcata out fmap alg
    fun ana coalg = gana inn fmap coalg
    fun para alg = gpara out fmap alg
    fun hylo alg coalg = ghylo fmap alg coalg

    fun leaf n = In (LeafF n)
    fun branch (l, r) = In (BranchF (l, r))

    (* split [lo..hi] into a balanced tree whose leaves are lo..hi; the
       midpoint is written so that it cannot overflow when both ends are large *)
    fun split (a, b) =
      if a >= b then LeafF a
      else let val m = a + (b - a) div 2 in BranchF ((a, m), (m + 1, b)) end

    (* a tree has at least one leaf, so an empty range has no representation *)
    fun fromRange (lo, hi) =
      if lo > hi then raise Domain else ana split (lo, hi)

    fun toList m =
      cata (fn LeafF n => [n] | BranchF (l, r) => l @ r) m

    fun sum m = cata (fn LeafF n => n | BranchF (a, b) => a + b) m
    fun product m = cata (fn LeafF n => n | BranchF (a, b) => a * b) m
    fun depth m = cata (fn LeafF _ => 1 | BranchF (a, b) => 1 + Int.max (a, b)) m
    fun leaves m = cata (fn LeafF _ => 1 | BranchF (a, b) => a + b) m

    fun sumRange (lo, hi) =
      if lo > hi then raise Domain
      else hylo (fn LeafF n => n | BranchF (a, b) => a + b) split (lo, hi)
  end
end
