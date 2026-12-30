(* recscheme.sig

   Recursion schemes (catamorphisms, anamorphisms, paramorphisms and
   hylomorphisms) over the fixpoint of a functor, in pure Standard ML.

   Standard ML has no higher-kinded types, so we cannot abstract over an
   arbitrary `Functor f` and a single generic `Fix f`. Instead:

     - The *generic engine* (`cata`/`ana`/`para`/`hylo` at the top level) is
       written once, parameterised by the functor's `out`/`inn` projection and
       its `fmap`, which are passed in explicitly. This is the moral
       equivalent of `cata :: Functor f => (f a -> a) -> Fix f -> a`, with the
       `Functor`/`Fix` dictionary supplied by hand.

     - Concrete instances live in substructures, each pinning a base functor
       and its fixpoint `mu` so the schemes get clean, fully-applied types:

         `ListR` — the list functor `NilF | ConsF of int * 'a`
         `TreeR` — a binary-tree functor `LeafF of int | BranchF of 'a * 'a`

   Pure and deterministic: identical results under MLton and Poly/ML. *)

signature RECSCHEME =
sig
  (* ---- generic engine (functor dictionary passed explicitly) ----
     `cata out fmap alg`   folds a fixpoint bottom-up.
     `ana inn fmap coalg`  unfolds a seed top-down.
     `para out fmap alg`   like cata but the algebra also sees each subterm.
     `hylo fmap alg coalg` ana then cata, fused (no intermediate structure). *)
  val cata : ('s -> 'fs) -> (('s -> 'a) -> 'fs -> 'fa) -> ('fa -> 'a) -> 's -> 'a
  val ana  : ('fs -> 's) -> (('b -> 's) -> 'fb -> 'fs) -> ('b -> 'fb) -> 'b -> 's
  val para : ('s -> 'fs) -> (('s -> 's * 'a) -> 'fs -> 'fsa) -> ('fsa -> 'a) -> 's -> 'a
  val hylo : (('b -> 'c) -> 'fb -> 'fc) -> ('fc -> 'c) -> ('b -> 'fb) -> 'b -> 'c

  (* ---- the list functor and its fixpoint ---- *)
  structure ListR :
  sig
    datatype 'a base = NilF | ConsF of int * 'a
    type mu
    val inn  : mu base -> mu
    val out  : mu -> mu base
    val fmap : ('a -> 'b) -> 'a base -> 'b base

    val cata : ('a base -> 'a) -> mu -> 'a
    val ana  : ('a -> 'a base) -> 'a -> mu
    val para : ((mu * 'a) base -> 'a) -> mu -> 'a
    val hylo : ('a base -> 'a) -> ('b -> 'b base) -> 'b -> 'a

    (* construction / observation *)
    val fromList : int list -> mu
    val toList   : mu -> int list
    val range    : int -> mu                 (* ana: [1,2,..,n] *)

    (* example algebras / derived folds *)
    val sum       : mu -> int
    val product   : mu -> int
    val length    : mu -> int
    val tails     : mu -> int list list      (* para *)
    val factorial : int -> int               (* hylo, no intermediate list *)
  end

  (* ---- a binary-tree functor and its fixpoint ---- *)
  structure TreeR :
  sig
    datatype 'a base = LeafF of int | BranchF of 'a * 'a
    type mu
    val inn  : mu base -> mu
    val out  : mu -> mu base
    val fmap : ('a -> 'b) -> 'a base -> 'b base

    val cata : ('a base -> 'a) -> mu -> 'a
    val ana  : ('a -> 'a base) -> 'a -> mu
    val para : ((mu * 'a) base -> 'a) -> mu -> 'a
    val hylo : ('a base -> 'a) -> ('b -> 'b base) -> 'b -> 'a

    (* construction / observation *)
    val leaf      : int -> mu
    val branch    : mu * mu -> mu
    val fromRange : int * int -> mu           (* ana: balanced tree of leaves lo..hi;
                                                 raises Domain when lo > hi *)
    val toList    : mu -> int list            (* leaves, left to right *)

    (* example algebras / derived folds *)
    val sum       : mu -> int
    val product   : mu -> int
    val depth      : mu -> int
    val leaves     : mu -> int                (* count of leaves *)
    val sumRange   : int * int -> int         (* hylo, no intermediate tree;
                                                 raises Domain when lo > hi *)
  end
end
