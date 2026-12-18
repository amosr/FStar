module VariantRecordProjection

type wrapped (a:Type0) = | Wrap { value : a; flag : bool; _0 : bool }

let project (#a:Type0) (w:wrapped a) : a = w.value

let project_ok (#a:Type0) (w:wrapped a) : Lemma
  (project w == (Wrap?._0 w).value /\ w.flag == (Wrap?._0 w).flag)
= ()

let project_zero (#a:Type0) (w:wrapped a) : bool = w._0

let project_zero_ok (#a:Type0) (w:wrapped a) : Lemma
  (project_zero w == (Wrap?._0 w)._0)
= ()

type outer = { inner : wrapped int }

let project_nested (o:outer) : int = o.inner.value

type no_zero = | NoZero { present : int }

[@@expect_failure [72]]
let missing_zero (n:no_zero) = n._0

type multiple = | WithRecord { tag : int } | WithoutRecord

[@@expect_failure [189]]
let project_multiple (m:multiple) : int = m.tag

type named_payload = { count : int }
type plain = | Plain of named_payload

let project_named_payload (p:plain) : named_payload = p._0

[@@expect_failure [189]]
let project_plain (p:plain) : int = p.count

type leaf = | Leaf { value : int; keep : bool }
type child = | Child { leaf : leaf; keep : bool }
type parent = | Parent { child : child; keep : bool }

let update_nested_variant (p:parent) : parent =
  Parent { p with child.leaf.value = 42 }

let update_explicit_payload (p:parent) : parent =
  Parent { (Parent?._0 p) with child.leaf.value = 43 }

let update_nested_ok (p:parent) : Lemma
  (let a = update_nested_variant p in
   let b = update_explicit_payload p in
   (Leaf?._0 (Child?._0 a.child).leaf).value == 42 /\
   (Leaf?._0 (Child?._0 a.child).leaf).keep == (Leaf?._0 (Child?._0 p.child).leaf).keep /\
   (Child?._0 a.child).keep == (Child?._0 p.child).keep /\
   (Leaf?._0 (Child?._0 b.child).leaf).value == 43 /\
   (Leaf?._0 (Child?._0 b.child).leaf).keep == (Leaf?._0 (Child?._0 p.child).leaf).keep /\
   (Child?._0 b.child).keep == (Child?._0 p.child).keep)
= ()
