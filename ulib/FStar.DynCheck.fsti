module FStar.DynCheck

/// [DynCheck] and [DYNCHECK] are spellings of [EXN] that opt into dynamically
/// checked proof obligations. Plain [Exn]/[EXN] annotations keep static
/// checking.
///
/// When the typechecker checks a [DynCheck] or [DYNCHECK] computation, proof
/// obligations that it cannot discharge by normalization and simplification
/// alone -- refinements of expected types and preconditions of callees -- are
/// not sent to the SMT solver. Instead, each one is compiled to a runtime
/// boolean test that raises [DynCheck_failed] if it fails. Such an
/// obligation must reduce to [b2t b] for a total boolean [b], or a conjunction
/// of such propositions. Use boolean operators such as [&&], [||] and [=]
/// rather than propositional disjunction or equality ([\/], [==]).
/// Other obligations are rejected.
///
/// Like [EXN], these computations may call [Div], [NDET] and [EXN] code.

effect DYNCHECK (a: Type) = EXN a
effect DynCheck (a: Type) = EXN a

exception DynCheck_failed of string

(** Raise [DynCheck_failed] with a message. *)
val dyn_abort (#a: Type) (msg: string) : Exn a

(** Return [x] if [check x] holds, and raise [DynCheck_failed] otherwise. *)
val dyn_cast (#a: Type) (check: a -> bool) (x: a) : Exn (y: a{check y})

(** Return a proof if [check] holds, and raise [DynCheck_failed] otherwise. *)
val dyn_require (check: bool) : Exn (squash check)
