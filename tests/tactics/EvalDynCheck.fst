module EvalDynCheck

(* [eval_exn] evaluates [DynCheck] computations, including the runtime
   checks that elaboration inserts for their proof obligations. *)

open FStar.Tactics.V2
open FStar.DynCheck
module U32 = FStar.UInt32

(* A result refinement, checked by [dyn_cast] *)
let incr_pos (x:int) : DynCheck pos = x + 1

(* A precondition, checked by [dyn_require] *)
let div_by (x y:int) : Pure int (requires y <> 0) (ensures fun _ -> True) = x / y
let call_div (x y:int) : DynCheck int = div_by x y

(* The no-overflow precondition of [U32.add], checked at each step *)
let rec sum_list (vs: list U32.t) : DynCheck U32.t =
  let open FStar.UInt32 in
  match vs with
  | [] -> 0ul
  | v :: vs -> sum_list vs + v

let steps = [eval_exn; delta; zeta; iota; primops]

let rec strip (t:term) : Tac term =
  match inspect t with
  | Tv_AscribedT e _ _ _
  | Tv_AscribedC e _ _ _ -> strip e
  | _ -> t

let is_dyn_failure (t:term) : Tac bool =
  let hd, args = collect_app (strip t) in
  match inspect hd, List.Tot.rev args with
  | Tv_UInst fv _, (e, _) :: _
  | Tv_FVar fv, (e, _) :: _ ->
    inspect_fv fv = ["FStar"; "Exn"; "raise"] &&
    (let c, _ = collect_app e in
     match inspect c with
     | Tv_FVar c
     | Tv_UInst c _ -> inspect_fv c = ["FStar"; "DynCheck"; "DynCheck_failed"]
     | _ -> false)
  | _ -> false

let reduces_to (e v:term) : Tac unit =
  let t = strip (norm_term steps e) in
  if not (term_eq t v) then fail ("expected " ^ term_to_string v ^ ", got " ^ term_to_string t)

let fails (e:term) : Tac unit =
  let t = norm_term steps e in
  if not (is_dyn_failure t) then fail ("expected a failed check, got " ^ term_to_string t)

let _ = assert True by (reduces_to (`(incr_pos 3)) (`4))
let _ = assert True by (fails (`(incr_pos (-5))))

let _ = assert True by (reduces_to (`(call_div 7 2)) (`3))
let _ = assert True by (fails (`(call_div 7 0)))

let _ = assert True by (reduces_to (`(sum_list [1ul; 2ul])) (`(U32.uint_to_t 3)))
let _ = assert True by (fails (`(sum_list [0xfffffffful; 2ul])))
