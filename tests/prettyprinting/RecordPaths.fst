module RecordPaths

let f b = { b with x = 1 }
let g b = { b with x.y.z = 10; w = 2 }
let h b = { b with M.x.N.y.z = 10 }
let i x = { x; y.z = 3 }
