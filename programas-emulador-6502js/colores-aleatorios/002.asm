; Dibuja colores aleatorios en un loop infinito

; Random byte provisto por el emulador
define SYS_RANDOM $fe

; Mapeo de pixels en pantalla a memoria
define SCREEN_LO_BYTE_MAX $ff
define SCREEN_PAGE_START $02
define SCREEN_PAGE_END $06

; Almacena el byte bajo del pixel actual
define CUR_PX_PTR_LO_ADDR $00

; Almacena el byte alto del pixel actual
define CUR_PX_PTR_HI_ADDR $01

; Permite hacer mod 16 a un valor usando un AND
define MOD_16 $0F

; Inicializa los punteros antes de recorrer las páginas
; de memoria asociadas a la pantalla.
; Nota: Dado que solo LDA tiene el modo de direccionamiento
; (PTR),Y (indirecto indexado), se usa el registro X para
; realizar la inicialización.
LDX #$00
STX CUR_PX_PTR_LO_ADDR
LDX #SCREEN_PAGE_START
STX CUR_PX_PTR_HI_ADDR

LDX #$00 ; Limpia X
LDY #$00 ; Requerido por el direccionamiento (PTR),Y

; Recorre el rango 00..ff en el byte bajo
lo_byte_loop:

 ; Pinta el pixel actual con un color aleatorio
 LDA SYS_RANDOM
 AND #MOD_16
 STA (CUR_PX_PTR_LO_ADDR),Y
 
 ; Verifica si se alcanza el máximo de pag
 LDA CUR_PX_PTR_LO_ADDR
 CMP #SCREEN_LO_BYTE_MAX
 BEQ hi_byte_inc_loop

 INC CUR_PX_PTR_LO_ADDR ; Incrementa el byte bajo
 JMP lo_byte_loop ; Reinicia el loop

; Incrementa el byte alto y resetea el byte bajo
hi_byte_inc_loop:
 ; Resetea el byte bajo
 LDA #$00
 STA CUR_PX_PTR_LO_ADDR

 ; Gestiona el incremento del byte alto
 INC CUR_PX_PTR_HI_ADDR
 LDA CUR_PX_PTR_HI_ADDR
 CMP #SCREEN_PAGE_END
 BNE lo_byte_loop

 ; Resetea el dibujado
 LDA #SCREEN_PAGE_START
 STA CUR_PX_PTR_HI_ADDR

 JMP lo_byte_loop
