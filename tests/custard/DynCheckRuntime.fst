module DynCheckRuntime

open FStar.All
open FStar.DynCheck

let positive (n:int) : DynCheck int (ensures fun r -> r > 0) = n

let divide (x y:int) : Tot int (requires y <> 0) = x / y
let checked_divide (x y:int) : DynCheck int = divide x y

let main () : ML FStar.Int32.t =
  let valid = positive (checked_divide 6 2) = 3 in
  let bad_result =
    try (let _ = positive 0 in false) with
    | DynCheck_failed _ -> true
    | e -> raise e
  in
  let bad_arg =
    try (let _ = checked_divide 6 0 in false) with
    | DynCheck_failed _ -> true
    | e -> raise e
  in
  if valid && bad_result && bad_arg then 0l else 1l
