exception Dyn_check_failed of string

let dyn_abort msg = raise (Dyn_check_failed msg)
let dyn_cast check x = if check x then x else dyn_abort "dynamic check failed"
let dyn_require check = if check then () else dyn_abort "dynamic precondition check failed"
