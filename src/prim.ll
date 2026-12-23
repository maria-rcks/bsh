; What Blood 0.0.20 has no words for: memory by its address, and variables that outlive a call. Each function always
; inlines, so it costs its instructions. The C names of the allocator in alloc.blood stand at the end.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@bsh_heap_words = internal global [512 x i8] zeroinitializer, align 64
@bsh_first_chunk = internal global [65536 x i8] zeroinitializer, align 64

define i64 @bsh_heap() #0 { ret i64 ptrtoint (ptr @bsh_heap_words to i64) }
define i64 @bsh_first() #0 { ret i64 ptrtoint (ptr @bsh_first_chunk to i64) }
define i64 @bsh_ld64(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load i64, ptr %q, align 8
  ret i64 %v
}
define void @bsh_st64(i64 %p, i64 %v) #0 {
  %q = inttoptr i64 %p to ptr
  store i64 %v, ptr %q, align 8
  ret void
}
define i8 @bsh_ld8(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load i8, ptr %q, align 1
  ret i8 %v
}
; For the checked heap: the blocks that wait, and the end when one is damaged. 1 no block, 2 freed twice, 3 its words
; are damaged, 4 written beyond its end, 5 to 7 written after it was freed.
@bsh_waiting = internal global [8208 x i8] zeroinitializer, align 64
define i64 @bsh_ring() #0 { ret i64 ptrtoint (ptr @bsh_waiting to i64) }
@bsh_words = internal global [22 x i8] c"bsh: heap damaged, 0\0A\00", align 1
declare void @abort()
define void @bsh_broken(i32 %w) noinline nounwind {
  %c = trunc i32 %w to i8
  %d = add i8 %c, 48
  %p = getelementptr i8, ptr @bsh_words, i64 19
  store i8 %d, ptr %p, align 1
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},~{rcx},~{r11},~{memory}"(i64 1, i64 2, i64 ptrtoint (ptr @bsh_words to i64), i64 21)
  call void @abort()
  unreachable
}
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
define void @bsh_copy(i64 %d, i64 %s, i64 %n) #0 {
  %a = inttoptr i64 %d to ptr
  %b = inttoptr i64 %s to ptr
  call void @llvm.memcpy.p0.p0.i64(ptr %a, ptr %b, i64 %n, i1 false)
  ret void
}
define void @bsh_fill(i64 %d, i8 %c, i64 %n) #0 {
  %a = inttoptr i64 %d to ptr
  call void @llvm.memset.p0.i64(ptr %a, i8 %c, i64 %n, i1 false)
  ret void
}
declare ptr @__errno_location()
define void @bsh_set_errno(i32 %e) #0 {
  %p = call ptr @__errno_location()
  store i32 %e, ptr %p, align 4
  ret void
}
; mmap, munmap and mremap as the kernel has them. 0 when there is no memory.
define i64 @bsh_map(i64 %n) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},{r10},{r8},{r9},~{rcx},~{r11},~{memory}"(i64 9, i64 0, i64 %n, i64 3, i64 34, i64 -1, i64 0)
  %e = icmp ugt i64 %r, -4096
  %v = select i1 %e, i64 0, i64 %r
  ret i64 %v
}
define void @bsh_unmap(i64 %p, i64 %n) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},~{rcx},~{r11},~{memory}"(i64 11, i64 %p, i64 %n)
  ret void
}
define i64 @bsh_remap(i64 %p, i64 %o, i64 %n) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},{r10},~{rcx},~{r11},~{memory}"(i64 25, i64 %p, i64 %o, i64 %n, i64 1)
  %e = icmp ugt i64 %r, -4096
  %v = select i1 %e, i64 0, i64 %r
  ret i64 %v
}
attributes #0 = { alwaysinline nounwind }

; The C library's names. Whoever asks for memory in this program, Blood's runtime or the C library, asks alloc.blood.
declare ptr @bsh_malloc(i64)
declare void @bsh_free(ptr)
declare ptr @bsh_calloc(i64, i64)
declare ptr @bsh_realloc(ptr, i64)
declare i32 @bsh_memalign(ptr, i64, i64)
declare i64 @bsh_usable(ptr)
define ptr @malloc(i64 %n) #1 {
  %p = tail call ptr @bsh_malloc(i64 %n)
  ret ptr %p
}
define void @free(ptr %p) #1 {
  tail call void @bsh_free(ptr %p)
  ret void
}
define ptr @calloc(i64 %a, i64 %b) #1 {
  %p = tail call ptr @bsh_calloc(i64 %a, i64 %b)
  ret ptr %p
}
define ptr @realloc(ptr %p, i64 %n) #1 {
  %q = tail call ptr @bsh_realloc(ptr %p, i64 %n)
  ret ptr %q
}
define i32 @posix_memalign(ptr %o, i64 %a, i64 %n) #1 {
  %r = tail call i32 @bsh_memalign(ptr %o, i64 %a, i64 %n)
  ret i32 %r
}
define i64 @malloc_usable_size(ptr %p) #1 {
  %n = tail call i64 @bsh_usable(ptr %p)
  ret i64 %n
}
define ptr @aligned_alloc(i64 %a, i64 %n) #1 {
  %o = alloca ptr, align 8
  store ptr null, ptr %o, align 8
  %s = icmp ult i64 %a, 8
  %b = select i1 %s, i64 8, i64 %a
  %e = call i32 @bsh_memalign(ptr %o, i64 %b, i64 %n)
  %p = load ptr, ptr %o, align 8
  ret ptr %p
}
define ptr @memalign(i64 %a, i64 %n) #1 {
  %p = tail call ptr @aligned_alloc(i64 %a, i64 %n)
  ret ptr %p
}
attributes #1 = { nounwind "no-builtins" }
