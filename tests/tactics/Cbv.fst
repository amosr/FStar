module Cbv

(* The [cbv] normalization step evaluates lets and explicit arguments before
   substituting them, and leaves implicit arguments alone. *)

open FStar.Tactics.V2

let adder (x:int) : int -> int =
  let base = x + 1 in
  fun y -> base + y

let steps = [cbv; weak; delta; zeta; iota; primops]

let rec strip (t:term) : Tac term =
  match inspect t with
  | Tv_AscribedT e _ _ _
  | Tv_AscribedC e _ _ _ -> strip e
  | _ -> t

(* A weakly evaluated function captures the value of [base], not [x + 1]. *)
let _ = assert True by (
  let t = strip (norm_term steps (`(adder 2))) in
  guard (term_eq t (`(fun (y:int) -> 3 + y))))

(* Without [cbv], [base] is substituted unevaluated. *)
let _ = assert True by (
  let t = strip (norm_term [weak; delta; zeta; iota; primops] (`(adder 2))) in
  guard (not (term_eq t (`(fun (y:int) -> 3 + y)))))

let first_implicit (t:term) : Tac term =
  let _, args = collect_app (strip t) in
  match args with
  | (a, Q_Implicit) :: _ -> a
  | _ -> fail ("no implicit argument in " ^ term_to_string t)

let naturals : list nat = [1; 2]

(* The implicit type argument of [Cons] keeps the abbreviation [nat]. *)
let _ = assert True by (
  let t = norm_term steps (`naturals) in
  guard (term_eq (first_implicit t) (`nat)))

(* Without [cbv], it is unfolded to a refinement of [int]. *)
let _ = assert True by (
  let t = norm_term [weak; delta; zeta; iota; primops] (`naturals) in
  guard (not (term_eq (first_implicit t) (`nat))))

type pair = { first : int; second : int }
let record = { first = 1 + 1; second = 2 + 3 }

(* Projecting a top-level definition evaluates it in full, once per context. *)
let _ = assert True by (
  let ctx = new_norm_ctx steps in
  guard (term_eq (norm_term_with_ctx ctx (`record.first)) (`2));
  guard (term_eq (norm_term_with_ctx ctx (`(record.second + record.first))) (`7)))
