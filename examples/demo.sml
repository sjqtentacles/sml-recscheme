(* demo.sml - recursion schemes over the list functor and a binary-tree
   functor. Deterministic: identical output on every run and both compilers. *)

structure L = Recscheme.ListR
structure T = Recscheme.TreeR

fun ints xs = "[" ^ String.concatWith "," (List.map Int.toString xs) ^ "]"

val () = print "List functor (NilF | ConsF of int * 'a):\n"
val xs = L.range 10
val () = print ("  range 10            = " ^ ints (L.toList xs) ^ "\n")
val () = print ("  cata sum            = " ^ Int.toString (L.sum xs) ^ "\n")
val () = print ("  cata product [1..5] = " ^ Int.toString (L.product (L.range 5)) ^ "\n")
val () = print ("  para tails [1,2,3]  = ["
                ^ String.concatWith "," (List.map ints (L.tails (L.fromList [1,2,3]))) ^ "]\n")
val () = print ("  hylo factorial 6    = " ^ Int.toString (L.factorial 6)
                ^ " (no intermediate list)\n")

val () = print "\nBinary-tree functor (LeafF of int | BranchF of 'a * 'a):\n"
val t = T.fromRange (1, 8)
val () = print ("  fromRange(1,8) leaves = " ^ ints (T.toList t) ^ "\n")
val () = print ("  cata sum              = " ^ Int.toString (T.sum t) ^ "\n")
val () = print ("  cata depth            = " ^ Int.toString (T.depth t) ^ "\n")
val () = print ("  cata leaf count       = " ^ Int.toString (T.leaves t) ^ "\n")
val () = print ("  hylo sumRange(1,100)  = " ^ Int.toString (T.sumRange (1, 100))
                ^ " (no intermediate tree)\n")
