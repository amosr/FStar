module RecordPathUpdate

type inner = { z : int; q : int }
type outer = { x : inner; w : int }

[@@expect_failure [168]]
let overlapping_update (o:outer) : outer =
  { o with x = o.x; x.z = 1 }
