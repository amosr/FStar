module DynEffect

(* The DYN effect turns obligations that need SMT into runtime checks. *)
open FStar.DynCheck

(* A result refinement *)
let incr_pos (x:int) : Dyn pos = x + 1

(* An argument refinement *)
let take_nat (n:nat) : Tot nat = n
let call_take (x:int) : Dyn nat = take_nat x

(* A precondition *)
let div_by (x y:int) : Pure int (requires y <> 0) (ensures fun _ -> True) = x / y
let call_div (x y:int) : Dyn int = div_by x y

(* Connectives, and a user-defined predicate that unfolds to them *)
let in_range (x:int) : Dyn (z:int{z >= 0 /\ z < 10}) = x
let small (x:int) : prop = x < 100
let use_small (x:int) : Dyn (z:int{small z}) = x

(* Trivial obligations need no check *)
let triv (x:nat) : Dyn int = x

(* An undecidable obligation is an error *)
let p (x:int) : prop = forall (y:int). y * y >= x
[@@expect_failure [12]]
let undecidable (x:int) : Dyn (z:int{p z}) = x

(* Outside DYN, obligations still go to SMT *)
[@@expect_failure [19]]
let tot_bad (x:int) : Tot pos = x + 1
