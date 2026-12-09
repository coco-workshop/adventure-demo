* Disk BASIC's own disk routine (DSKCON): whatever drive it can use, we can
CHROUT  equ     $A002           BASIC: print A (an address to call)
DCOPC   equ     $EA             DSKCON: 2 = read, 3 = write
DCDRV   equ     $EB             drive
DCTRK   equ     $EC             track, sector
DCBPT   equ     $EE             buffer
DCSTA   equ     $F0             error if not 0
DSKCON  equ     $C004           its address is here
DEFDRV  equ     $095A           BASIC's default drive
DRGRAM  equ     $0986           what BASIC last put in...
DSKREG  equ     $FF40           ...the drive control register
STATS   equ     89              bytes of stats, from day on (see disk.asm)
VERID   equ     1280               set by tools/build.py: which version this is
NLAND   equ     4               lands there are
