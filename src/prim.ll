; What Blood has no words for: memory by its address, and variables that outlive a call. Each function always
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
; How often this process has been copied, counted by `bsh_fork` in glue.c.
@bsh_copied = external global i32, align 4
define i32 @bsh_copies() #0 {
  %n = load i32, ptr @bsh_copied, align 4
  ret i32 %n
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

; memcpy, memmove and memset. musl's begin a `rep movsq` for every length, which costs more than a short word is worth,
; and most of what a shell copies is short words. Up to 64 bytes everything is read before anything is written.
define internal void @bsh_short(ptr %d, ptr %s, i64 %n) alwaysinline nounwind "no-builtins" {
  %b16 = icmp ugt i64 %n, 16
  br i1 %b16, label %over16, label %upto16
upto16:
  %b8 = icmp uge i64 %n, 8
  br i1 %b8, label %two8, label %under8
two8:
  %o8 = sub i64 %n, 8
  %s8 = getelementptr i8, ptr %s, i64 %o8
  %d8 = getelementptr i8, ptr %d, i64 %o8
  %x8 = load i64, ptr %s, align 1
  %y8 = load i64, ptr %s8, align 1
  store i64 %x8, ptr %d, align 1
  store i64 %y8, ptr %d8, align 1
  ret void
under8:
  %b4 = icmp uge i64 %n, 4
  br i1 %b4, label %two4, label %under4
two4:
  %o4 = sub i64 %n, 4
  %s4 = getelementptr i8, ptr %s, i64 %o4
  %d4 = getelementptr i8, ptr %d, i64 %o4
  %x4 = load i32, ptr %s, align 1
  %y4 = load i32, ptr %s4, align 1
  store i32 %x4, ptr %d, align 1
  store i32 %y4, ptr %d4, align 1
  ret void
under4:
  %b0 = icmp eq i64 %n, 0
  br i1 %b0, label %none, label %some
none:
  ret void
some:
  %half = lshr i64 %n, 1
  %last = sub i64 %n, 1
  %sh = getelementptr i8, ptr %s, i64 %half
  %dh = getelementptr i8, ptr %d, i64 %half
  %sl = getelementptr i8, ptr %s, i64 %last
  %dl = getelementptr i8, ptr %d, i64 %last
  %x1 = load i8, ptr %s, align 1
  %y1 = load i8, ptr %sh, align 1
  %z1 = load i8, ptr %sl, align 1
  store i8 %x1, ptr %d, align 1
  store i8 %y1, ptr %dh, align 1
  store i8 %z1, ptr %dl, align 1
  ret void
over16:
  %b32 = icmp ugt i64 %n, 32
  br i1 %b32, label %four16, label %two16
two16:
  %o16 = sub i64 %n, 16
  %s16 = getelementptr i8, ptr %s, i64 %o16
  %d16 = getelementptr i8, ptr %d, i64 %o16
  %x16 = load <16 x i8>, ptr %s, align 1
  %y16 = load <16 x i8>, ptr %s16, align 1
  store <16 x i8> %x16, ptr %d, align 1
  store <16 x i8> %y16, ptr %d16, align 1
  ret void
four16:
  %o32 = sub i64 %n, 32
  %s32 = getelementptr i8, ptr %s, i64 %o32
  %d32 = getelementptr i8, ptr %d, i64 %o32
  %x32 = load <32 x i8>, ptr %s, align 1
  %y32 = load <32 x i8>, ptr %s32, align 1
  store <32 x i8> %x32, ptr %d, align 1
  store <32 x i8> %y32, ptr %d32, align 1
  ret void
}
; From the first byte to the last, for more than 64 bytes. Also right when `d` lies inside of what is copied, before `s`.
define internal void @bsh_long(ptr %d, ptr %s, i64 %n) noinline nounwind "no-builtins" {
  %big = icmp uge i64 %n, 4096
  br i1 %big, label %rep, label %begin
rep:
  %r = call { ptr, ptr, i64 } asm sideeffect "rep movsb", "={rdi},={rsi},={rcx},0,1,2,~{memory},~{dirflag},~{fpsr},~{flags}"(ptr %d, ptr %s, i64 %n)
  ret void
begin:
  %e = sub i64 %n, 32
  %se = getelementptr i8, ptr %s, i64 %e
  %de = getelementptr i8, ptr %d, i64 %e
  %tail = load <32 x i8>, ptr %se, align 1
  br label %loop
loop:
  %i = phi i64 [ 0, %begin ], [ %j, %loop ]
  %si = getelementptr i8, ptr %s, i64 %i
  %di = getelementptr i8, ptr %d, i64 %i
  %v = load <32 x i8>, ptr %si, align 1
  store <32 x i8> %v, ptr %di, align 1
  %j = add i64 %i, 32
  %more = icmp ult i64 %j, %e
  br i1 %more, label %loop, label %done
done:
  store <32 x i8> %tail, ptr %de, align 1
  ret void
}
define internal void @bsh_long_back(ptr %d, ptr %s, i64 %n) noinline nounwind "no-builtins" {
begin:
  %head = load <32 x i8>, ptr %s, align 1
  br label %loop
loop:
  %i = phi i64 [ %n, %begin ], [ %j, %loop ]
  %j = sub i64 %i, 32
  %si = getelementptr i8, ptr %s, i64 %j
  %di = getelementptr i8, ptr %d, i64 %j
  %v = load <32 x i8>, ptr %si, align 1
  store <32 x i8> %v, ptr %di, align 1
  %more = icmp ugt i64 %j, 32
  br i1 %more, label %loop, label %done
done:
  store <32 x i8> %head, ptr %d, align 1
  ret void
}
define ptr @memcpy(ptr %d, ptr %s, i64 %n) #1 {
  %c = icmp ugt i64 %n, 64
  br i1 %c, label %long, label %short
short:
  call void @bsh_short(ptr %d, ptr %s, i64 %n)
  ret ptr %d
long:
  call void @bsh_long(ptr %d, ptr %s, i64 %n)
  ret ptr %d
}
define ptr @memmove(ptr %d, ptr %s, i64 %n) #1 {
  %c = icmp ugt i64 %n, 64
  br i1 %c, label %long, label %short
short:
  call void @bsh_short(ptr %d, ptr %s, i64 %n)
  ret ptr %d
long:
  %a = ptrtoint ptr %d to i64
  %b = ptrtoint ptr %s to i64
  %gap = sub i64 %a, %b
  %front = icmp uge i64 %gap, %n
  br i1 %front, label %ahead, label %back
ahead:
  call void @bsh_long(ptr %d, ptr %s, i64 %n)
  ret ptr %d
back:
  call void @bsh_long_back(ptr %d, ptr %s, i64 %n)
  ret ptr %d
}
define ptr @memset(ptr %d, i32 %c, i64 %n) #1 {
  %b = trunc i32 %c to i8
  %w = zext i8 %b to i64
  %q = mul i64 %w, 72340172838076673
  %b8 = icmp uge i64 %n, 8
  br i1 %b8, label %over8, label %bytes
bytes:
  %k = phi i64 [ 0, %0 ], [ %k1, %byte ]
  %kc = icmp ult i64 %k, %n
  br i1 %kc, label %byte, label %out
byte:
  %kp = getelementptr i8, ptr %d, i64 %k
  store i8 %b, ptr %kp, align 1
  %k1 = add i64 %k, 1
  br label %bytes
over8:
  %b32 = icmp uge i64 %n, 32
  br i1 %b32, label %over32, label %words
words:
  %o8 = sub i64 %n, 8
  %p8 = getelementptr i8, ptr %d, i64 %o8
  store i64 %q, ptr %d, align 1
  store i64 %q, ptr %p8, align 1
  %half = and i64 %o8, 8
  %ph = getelementptr i8, ptr %d, i64 %half
  store i64 %q, ptr %ph, align 1
  %b16 = icmp ugt i64 %n, 16
  br i1 %b16, label %mid, label %out
mid:
  %p2 = getelementptr i8, ptr %d, i64 8
  store i64 %q, ptr %p2, align 1
  %o16 = sub i64 %n, 16
  %p16 = getelementptr i8, ptr %d, i64 %o16
  store i64 %q, ptr %p16, align 1
  br label %out
over32:
  %big = icmp uge i64 %n, 2048
  br i1 %big, label %rep, label %wide
rep:
  %r = call { ptr, i64 } asm sideeffect "rep stosb", "={rdi},={rcx},0,1,{al},~{memory},~{dirflag},~{fpsr},~{flags}"(ptr %d, i64 %n, i8 %b)
  ret ptr %d
wide:
  %v0 = insertelement <4 x i64> poison, i64 %q, i64 0
  %v = shufflevector <4 x i64> %v0, <4 x i64> poison, <4 x i32> zeroinitializer
  %e = sub i64 %n, 32
  br label %loop
loop:
  %i = phi i64 [ 0, %wide ], [ %j, %loop ]
  %di = getelementptr i8, ptr %d, i64 %i
  store <4 x i64> %v, ptr %di, align 1
  %j = add i64 %i, 32
  %more = icmp ult i64 %j, %e
  br i1 %more, label %loop, label %done
done:
  %de = getelementptr i8, ptr %d, i64 %e
  store <4 x i64> %v, ptr %de, align 1
  br label %out
out:
  ret ptr %d
}
