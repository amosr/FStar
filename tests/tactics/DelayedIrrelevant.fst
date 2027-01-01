module DelayedIrrelevant

(* The [delayed_irrelevant] normalization step leaves arguments in
   computationally irrelevant positions unnormalized, whether implicit or
   explicit, and normalizes the others, including implicit ones. *)

open FStar.Tactics.V2

let steps = [weak; delta; zeta; iota; primops]

let rec strip (t:term) : Tac term =
  match inspect t with
  | Tv_AscribedT e _ _ _
  | Tv_AscribedC e _ _ _ -> strip e
  | _ -> t

let nth_arg (n:nat) (t:term) : Tac term =
  let _, args = collect_app (strip t) in
  match List.Tot.nth args n with
  | Some (a, _) -> a
  | None -> fail ("no argument " ^ string_of_int n ^ " in " ^ term_to_string t)

noeq
type box =
  | Box : t:Type -> v:t -> box

let boxed : box = Box nat 1

(* An explicit type argument keeps the abbreviation [nat]. *)
let _ = assert True by (
  let t = norm_term (delayed_irrelevant :: steps) (`boxed) in
  guard (term_eq (nth_arg 0 t) (`nat)))

(* Without [delayed_irrelevant], it is unfolded to a refinement of [int]. *)
let _ = assert True by (
  let t = norm_term steps (`boxed) in
  guard (not (term_eq (nth_arg 0 t) (`nat))))

type sized =
  | Sized : #n:nat -> unit -> sized

let two : sized = Sized #(1 + 1) ()

(* An implicit argument that is not a type is still normalized. *)
let _ = assert True by (
  let t = norm_term (delayed_irrelevant :: steps) (`two) in
  guard (term_eq (nth_arg 0 t) (`2)))

let naturals : list nat = [1; 2]

(* The implicit type argument of [Cons] keeps the abbreviation, as with
   [delayed_implicits]. *)
let _ = assert True by (
  let t = norm_term (delayed_irrelevant :: steps) (`naturals) in
  guard (term_eq (nth_arg 0 t) (`nat)))
