module FStar.DynCheck

/// The [DYNCHECK] effect: dynamically-checked proof obligations.
///
/// When the typechecker checks a computation in the [DYNCHECK] effect, proof
/// obligations that it cannot discharge by normalization and simplification
/// alone -- refinements of expected types and preconditions of callees -- are
/// not sent to the SMT solver. Instead, each one is compiled to a boolean
/// test that runs at runtime and aborts the program if it fails. Such an
/// obligation must therefore be decidable: it must be built from [b2t] of
/// boolean expressions, [True], [False], [/\], [\/], [~], [==>], [<==>] and
/// [==] at an [eqtype]. Any other obligation is reported as an error.
///
/// [DYNCHECK] admits pure, deterministic computations, but is partial: a failed
/// check never returns normally, and a computation may diverge. [DYNCHECK] lifts
/// to [Div], but does not admit [NDET] or [Div] computations.

assume effect DYNCHECK

assume sub_effect Tot ~> DYNCHECK

assume sub_effect DYNCHECK ~> Div

(** [DynCheck] is the Hoare-style counterpart of [DYNCHECK] *)
effect DynCheck (a: Type) = DYNCHECK a

(** Abort the program with a message. *)
val dyn_abort (#a: Type) (msg: string) : DynCheck a

(** [dyn_cast #a #p check x] returns [x] at the refined type [y:a{p y}] if
    [check x] holds, and aborts otherwise.

    TRUSTED: this is sound only if [check] decides [p]. The typechecker
    inserts it only with a [check] that it derived from [p]; do not call it
    directly. *)
val dyn_cast (#a: Type) (#p: a -> prop) (check: a -> bool) (x: a) : DynCheck (y: a{p y})

(** [dyn_require #p check] proves [p] if [check] holds, and aborts otherwise.

    TRUSTED: as for [dyn_cast], [check] must decide [p]. *)
val dyn_require (#p: prop) (check: bool) : DynCheck (squash p)
