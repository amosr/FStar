module FStar.DynCheck

let dyn_abort #a msg = FStar.Exn.raise (Dyn_check_failed msg)

let dyn_cast #a check x =
  if check x then x else dyn_abort "dynamic check failed"

let dyn_require check =
  if check then () else dyn_abort "dynamic precondition check failed"
