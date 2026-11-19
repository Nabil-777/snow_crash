(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "proc_exit"
    (func $proc_exit (param i32)))

  (memory (export "memory") 1)

  (data (i32.const 0) "Metaverse online. Signal integrity: 91%\n")

  (func $compute_integrity (export "compute_integrity") (result i32)
    i32.const 91
  )

  (func $validate_signal (export "validate_signal") (param i32) (result i32)
    local.get 0
    i32.const 0
    i32.gt_s
    if (result i32)
      i32.const 1
    else
      i32.const 0
    end
  )

  (func $_start (export "_start")
    i32.const 64
    i32.const 0
    i32.store

    i32.const 68
    i32.const 41
    i32.store

    i32.const 1
    i32.const 64
    i32.const 1
    i32.const 72
    call $fd_write
    drop

    i32.const 0
    call $proc_exit
  )
)
