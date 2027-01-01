module ClosedArgRoseTree

(* A large evaluation whose result has many type arguments: a rose tree of
   triples of an abbreviation. The type arguments of [Node], [Cons], [Nil] and
   the tuple constructor are closed, so each of [triple], [rose triple] and
   [label] is normalized once and its normal form is shared by all of the
   5461 nodes, rather than normalized again for each of them. *)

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

let big () = build 6 4 1

let strong = assert True by (
  let _ = norm_term [delta; zeta; iota; primops] (`(big ())) in ())

(* The same tree at depth 4, normalized and then typechecked as a definition,
   as when the result of an evaluation is spliced. The cache makes the
   normalization cheaper, but the result still has every type argument
   normalized ([label] unfolded to its refinement), so checking it costs the
   same as without the cache. Compare with the [delayed_irrelevant] step. *)
let checked : rose triple =
  synth_by_tactic (fun () -> exact (norm_term [delta; zeta; iota; primops] (`(build 4 4 1))))
