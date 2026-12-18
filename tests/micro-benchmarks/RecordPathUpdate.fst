module RecordPathUpdate

type inner = { z : int; q : int }
type middle = { y : inner; t : int }
type outer = { x : middle; w : int }

let update (o:outer) : outer =
  { o with x.y.z = 10; x.y.q = 11; x.t = 12; w = 13 }

let update_nontrivial (o:outer) : outer =
  { (id o) with x.y.z = 20; x.y.q = 21 }

let create () : outer =
  { x.y.z = 30; x.y.q = 31; x.t = 32; w = 33 }

let update_ok (o:outer) : Lemma
  (let r = update o in
   r.x.y.z == 10 /\ r.x.y.q == 11 /\ r.x.t == 12 /\ r.w == 13)
= ()
