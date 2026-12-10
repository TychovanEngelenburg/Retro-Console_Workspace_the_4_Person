; ==========================================
; Defines the interrupt vectors. These are basically built in system "events"
;
; Contributors: 
; Aslan Poturak, Georgi Georgiev, Tim Strobbe, Tycho van E. 
; =============================

.ifndef VECTORS_S
VECTORS_S = 1



; Basically important internal events
.segment "VECTORS"
  .addr nmi     ; When an NMI happens (once per frame if enabled) the label nmi:
  .addr reset_handler   ; When the processor first turns on or is reset, it will jump to the label reset
  .addr 0       ; External interrupt IRQ (unused)
;              

.endif ; VECTORS_S