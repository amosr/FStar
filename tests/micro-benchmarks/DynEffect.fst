module DynEffect

(* DynCheck uses EXN but turns selected obligations into runtime checks. *)
open FStar.DynCheck

(* A result refinement *)
let incr_pos (x:int) : DynCheck pos = x + 1

(* An argument refinement *)
let take_nat (n:nat) : Tot nat = n
let call_take (x:int) : DynCheck nat = take_nat x

(* A precondition *)
let div_by (x y:int) : Pure int (requires y <> 0) (ensures fun _ -> True) = x / y
let call_div (x y:int) : DynCheck int = div_by x y

(* Boolean connectives and predicates that unfold to an embedded boolean *)
let in_range (x:int) : DynCheck (z:int{z >= 0 && z < 10}) = x
let small (x:int) : prop = x < 100
let use_small (x:int) : DynCheck (z:int{small z}) = x

let prop_and (x:int) : DynCheck (z:int{z >= 0 /\ z < 10}) = x

type u48 = n:nat { n < pow2 48 }
let as_u48 (x:int) : DynCheck u48 = x

let even_nat (n:nat) : Tot bool = n % 2 = 0
type even = n:nat { even_nat n }
let as_even (x:int) : DynCheck even = x

let require_range (x:int) : Tot unit (requires x >= 0 /\ x < 10) = ()
let call_range (x:int) : DynCheck unit = require_range x

[@@expect_failure [12]]
let prop_eq (x:int) : DynCheck (z:int{z == 0}) = x

(* Trivial obligations need no check *)
let triv (x:nat) : DynCheck int = x

assume val choose () : Nd bool
let use_nondet () : DynCheck bool = choose ()

assume val may_diverge () : Dv int
let use_div () : DYNCHECK pos = may_diverge ()

exception Other
let propagate_exception () : DynCheck unit = FStar.Exn.raise Other

(* Plain EXN does not request elaboration, and checks cannot run in Div. *)
[@@expect_failure [19]]
let exn_bad (x:int) : Exn pos = x + 1
[@@expect_failure [34]]
let no_dyn_in_div (x:int) : Dv pos = incr_pos x

(* Bounded integers: additions use mathematical integers, then check the
   bounds at the recursive call rather than wrapping on overflow. *)
type u64 = n:int { n >= 0 && n < pow2 64 }

let sumupto (upto:u64) : DynCheck u64 =
  let rec loop (acc:u64) (n:u64) : DynCheck u64 =
    if n < upto then loop (acc + n) (n + 1) else acc
  in
  loop 0 0

(* Machine integers: the precondition of [+] (no overflow) mentions the
   result of the effectful recursive call. *)
module U32 = FStar.UInt32

let rec sum_list (vs: list U32.t) : DynCheck U32.t =
  let open FStar.UInt32 in
  match vs with
  | [] -> 0ul
  | v :: vs -> sum_list vs + v

(* An undecidable obligation is an error *)
let p (x:int) : prop = forall (y:int). y * y >= x
[@@expect_failure [12]]
let mixed (x:int) : DynCheck (z:int{z >= 0 /\ p z}) = x
[@@expect_failure [12]]
let undecidable (x:int) : DynCheck (z:int{p z}) = x

(* Outside DYNCHECK, obligations still go to SMT *)
[@@expect_failure [19]]
let tot_bad (x:int) : Tot pos = x + 1
