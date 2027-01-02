module EvalExn

(* The [eval_exn] normalization step evaluates [EXN] computations. *)

open FStar.Tactics.V2
module U32 = FStar.UInt32

exception Overflow

let add (a b: U32.t) : Exn U32.t =
  if U32.v a + U32.v b > 0xffffffff then FStar.Exn.raise Overflow else U32.add a b

let rec sum (vs: list U32.t) : Exn U32.t =
  match vs with
  | [] -> 0ul
  | v :: vs -> let s = sum vs in add s v

let twice (f: unit -> Exn U32.t) : Exn U32.t = let x = f () in add x x

let steps = [eval_exn; delta; zeta; iota; primops]

let rec strip (t:term) : Tac term =
  match inspect t with
  | Tv_AscribedT e _ _ _
  | Tv_AscribedC e _ _ _ -> strip e
  | _ -> t

let is_raise_of (exn:term) (t:term) : Tac bool =
  let hd, args = collect_app (strip t) in
  match inspect hd, List.Tot.rev args with
  | Tv_UInst fv _, (e, _) :: _
  | Tv_FVar fv, (e, _) :: _ ->
    inspect_fv fv = ["FStar"; "Exn"; "raise"] && term_eq e exn
  | _ -> false

let is_let (t:term) : Tac bool = Tv_Let? (inspect (strip t))

(* A computation that returns reduces to its value. *)
let _ = assert True by (
  guard (term_eq (strip (norm_term steps (`(sum [1ul; 2ul])))) (`(U32.uint_to_t 3))))

(* A computation that raises reduces to the [raise]. *)
let _ = assert True by (
  guard (is_raise_of (`Overflow) (norm_term steps (`(sum [0xfffffffful; 2ul])))))

(* A let whose definiens is stuck is kept, so the computation is neither
   duplicated nor dropped. *)
let _ = assert True by (
  match inspect (strip (norm_term steps (`(fun (f: unit -> Exn U32.t) -> twice f)))) with
  | Tv_Abs _ body -> guard (is_let body)
  | _ -> fail "expected a function")

(* An unapplied [raise] is a value, not a raise. *)
let tick () : Exn unit = ()

let raise_later (b: bool) : Exn U32.t =
  let r = (tick (); FStar.Exn.raise #U32.t) in
  if b then r Overflow else 0ul

let _ = assert True by (
  guard (term_eq (strip (norm_term steps (`(raise_later false)))) (`0ul)))

(* Without [eval_exn], the lets are kept. *)
let _ = assert True by (
  guard (is_let (norm_term [delta; zeta; iota; primops] (`(sum [1ul; 2ul])))))

(* A top-level EXN definition masks its effect. [eval_exn] still unfolds it,
   since evaluating it again gives the same result. *)
let three : int = U32.v (sum [1ul; 2ul])
let _ = assert True by (
  guard (term_eq (strip (norm_term steps (`(three + 1)))) (`4)))
