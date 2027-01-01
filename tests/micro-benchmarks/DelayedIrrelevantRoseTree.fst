module DelayedIrrelevantRoseTree

(* A large evaluation whose result has many type arguments: a rose tree of
   triples of an abbreviation. With [delayed_irrelevant], the type arguments
   of [Node], [Cons], [Nil] and the tuple constructor stay as written
   ([triple], [rose triple], [label]); without it, each one is normalized,
   unfolding [label] to its refinement. The tree has 5461 nodes; compare the
   two declarations with --timing. *)

open FStar.Tactics.V2

noeq
type rose (a:Type) =
  | Node : a -> list (rose a) -> rose a

let label = n:nat{n < 1000000}
let triple = label & label & label

let rec build (depth width:nat) (x:label) : Tot (rose triple) (decreases %[depth; 0; 0]) =
  if depth = 0 then Node (x, x, x) []
  else Node (x, x, x) (children (depth - 1) width width x)
and children (depth width i:nat) (x:label) : Tot (list (rose triple)) (decreases %[depth; 1; i]) =
  if i = 0 then []
  else build depth width ((x + i) % 1000000) :: children depth width (i - 1) x

let steps = [delta; zeta; iota; primops]

let big () = build 6 4 1

let with_delayed_irrelevant = assert True by (
  let _ = norm_term (delayed_irrelevant :: steps) (`(big ())) in ())

let without_delayed_irrelevant = assert True by (
  let _ = norm_term steps (`(big ())) in ())

(* The same tree at depth 4, normalized and then typechecked as a definition,
   as when the result of an evaluation is spliced. Checking the result is much
   cheaper with [delayed_irrelevant], as the type arguments are smaller and
   keep their abbreviations. *)
let checked_with_delayed_irrelevant : rose triple =
  synth_by_tactic (fun () -> exact (norm_term (delayed_irrelevant :: steps) (`(build 4 4 1))))

let checked_without_delayed_irrelevant : rose triple =
  synth_by_tactic (fun () -> exact (norm_term steps (`(build 4 4 1))))
