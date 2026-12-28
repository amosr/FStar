module DynCheckRuntime

open FStar.All
open FStar.DynCheck

let positive (n:int) : DynCheck int (ensures fun r -> r > 0) = n

let divide (x y:int) : Tot int (requires y <> 0) = x / y
let checked_divide (x y:int) : DynCheck int = divide x y

type u48 = n:nat { n < pow2 48 }
let as_u48 (n:int) : DynCheck u48 = n

let even_nat (n:nat) : Tot bool = n % 2 = 0
type even = n:nat { even_nat n }
let as_even (n:int) : DynCheck even = n

let positive_divisor (n:pos) : Tot bool = 10 / n > 0
type safe_divisor = n:pos { positive_divisor n }
let as_safe_divisor (n:int) : DynCheck safe_divisor = n

let range (n:int) : Tot unit (requires n >= 0 /\ n < 10) = ()
let checked_range (n:int) : DynCheck unit = range n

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
  let valid_bounds =
    as_u48 281474976710655 = 281474976710655 &&
    as_even 2 = 2 && as_safe_divisor 2 = 2
  in
  let bad_lower =
    try (let _ = as_even (-1) in false) with
    | DynCheck_failed _ -> true
    | e -> raise e
  in
  let bad_upper =
    try (let _ = as_u48 281474976710656 in false) with
    | DynCheck_failed _ -> true
    | e -> raise e
  in
  let bad_divisor =
    try (let _ = as_safe_divisor 0 in false) with
    | DynCheck_failed _ -> true
    | e -> raise e
  in
  let bad_even =
    try (let _ = as_even 3 in false) with
    | DynCheck_failed _ -> true
    | e -> raise e
  in
  let bad_range =
    try (checked_range 10; false) with
    | DynCheck_failed _ -> true
    | e -> raise e
  in
  if valid && bad_result && bad_arg && valid_bounds &&
     bad_lower && bad_upper && bad_divisor && bad_even && bad_range
  then 0l else 1l
