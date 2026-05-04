
.MODEL SMALL        
.STACK 100H         

.DATA               
    ; --- METIN DEGISKENLERI ---
    header_str  DB 'MINI BOWLING', '$' 
    atis_str    DB 'Kalan Atis: $'                              
    skor_str    DB 'Skor: $'                                    
    guc_str     DB 'Guc: $'                                     
    final_skor  DB 'OYUN BITTI! Toplam Skorunuz: $'             
    
    ; --- OYUN DURUM DEGISKENLERI ---
    kalan_atis  DB 5        
    skor        DB 0        
    guc_seviyesi DB 1       
    top_x       DB 40       
    top_y       DB 22       
    
    ; --- PIN (LABUT) KOORDINATLARI VE DURUMLARI ---
    ; 10 adet pin icin X ve Y koordinat dizileri (Piramit seklinde dizilmistir)
    pin_x       DB 40,   39,41,   38,40,42,   37,39,41,43   
    pin_y       DB 10,    9, 9,    8, 8, 8,    7, 7, 7, 7   
    pin_durum   DB 1, 1, 1, 1, 1, 1, 1, 1, 1, 1             
    toplam_pin  EQU 10                                      

.CODE               
MAIN PROC           
    ; Veri segmentini (Data Segment) baslatma islemi
    MOV AX, @DATA   
    MOV DS, AX      

ANA_DONGU:          
    ; Atis hakki bitip bitmedigini kontrol eder
    CMP kalan_atis, 0   
    JE OYUNU_BITIR      
    
    ; Her atis turunda sahne ve dekor bastan cizilir
    CALL EKRANI_TEMIZLE 
    CALL ARAYUZ_CIZ     
    CALL PINLERI_CIZ    
    
    ; Oyuncu etkilesim (Input) asamalari
    CALL YON_SECIMI     
    CALL GUC_SECIMI     
    
    ; Arka plan fizigi ve carpisma
    CALL ATIS_YAP       
    
    DEC kalan_atis      
    JMP ANA_DONGU       

OYUNU_BITIR:        
    ; Oyun sonunda ekrani temizleyip final skorunu basar
    CALL EKRANI_TEMIZLE 
    MOV DH, 12          
    MOV DL, 20          
    CALL IMLEC_KONUMLA  
    
    LEA DX, final_skor  
    MOV AH, 09H         ; INT 21H / AH=09H -> String (Metin) basma kesmesi
    INT 21H             
    
    MOV DL, skor        
    ADD DL, '0'         ; Rakam degeri ASCII formata ('0'=48) donusturulur
    MOV AH, 02H         ; INT 21H / AH=02H -> Tek karakter basma kesmesi
    INT 21H             
    
    MOV AH, 4CH         ; Programi sonlandirip DOS'a donme islemi
    INT 21H             
MAIN ENDP           

; ---------------------------------------------------------
; ALT PROGRAMLAR
; ---------------------------------------------------------

EKRANI_TEMIZLE PROC     
    ; INT 10H / AH=00H BIOS video kesmesi ile ekrani temizler
    MOV AH, 00H         
    MOV AL, 03H         
    INT 10H             
    RET                 
EKRANI_TEMIZLE ENDP

ARAYUZ_CIZ PROC         
    ; Sabit metinler ve sayaclar belirlenen koordinatlara cizilir
    MOV DH, 0           
    MOV DL, 33          ; "MINI BOWLING" yazisini ortalamak icin sutun kaydirildi
    CALL IMLEC_KONUMLA  
    LEA DX, header_str  
    MOV AH, 09H         
    INT 21H             
    
    MOV DH, 1           
    MOV DL, 2           
    CALL IMLEC_KONUMLA  
    LEA DX, atis_str    
    MOV AH, 09H
    INT 21H
    
    MOV DL, kalan_atis  
    ADD DL, '0'         
    MOV AH, 02H         
    INT 21H             
    
    CALL SKOR_YAZDIR    
    RET
ARAYUZ_CIZ ENDP

SKOR_YAZDIR PROC        
    ; Skor anlik guncellenecegi icin, islem sirasinda kullanilan 
    ; AX ve DX yazmaclari yigina (Stack) atilarak koruma altina alinir.
    PUSH AX             
    PUSH DX             
    
    MOV DH, 1           
    MOV DL, 65          
    CALL IMLEC_KONUMLA  
    LEA DX, skor_str    
    MOV AH, 09H
    INT 21H
    
    MOV DL, skor        
    ADD DL, '0'         
    MOV AH, 02H
    INT 21H             
    
    POP DX              
    POP AX              
    RET
SKOR_YAZDIR ENDP

PINLERI_CIZ PROC        
    ; 10 elemanli pin_durum dizisi SI (Source Index) ile taranir.
    ; Sadece durumu 1 (ayakta) olan pinler ekrana cizilir.
    MOV SI, 0           
    MOV CX, toplam_pin  
P_CIZ_LOOP:             
    CMP pin_durum[SI], 1
    JNE P_CIZ_NEXT      ; Pin vurulmussa cizmeden siradakine gec
    
    MOV DH, pin_y[SI]   
    MOV DL, pin_x[SI]   
    CALL IMLEC_KONUMLA  
    MOV DL, 'I'         
    MOV AH, 02H
    INT 21H             
P_CIZ_NEXT:
    INC SI              
    LOOP P_CIZ_LOOP     
    RET
PINLERI_CIZ ENDP

YON_SECIMI PROC         
    ; Top ekranin alt kisminda (X: 30-50 arasi) surekli gidip gelir.
    MOV top_x, 30       
    MOV BL, 1           ; BL: Hareket yonu carpanidir (+1 Saga, -1 Sola)
YON_L:                  
    MOV DH, 22          
    MOV DL, top_x       
    CALL IMLEC_KONUMLA  
    MOV DL, ' '         
    MOV AH, 02H
    INT 21H             ; Topun eski izini siler
    
    ADD top_x, BL       
    CMP top_x, 50       ; Sag sinir kontrolu
    JE Y_T              
    CMP top_x, 30       ; Sol sinir kontrolu
    JE Y_T              
    JMP Y_D             
Y_T: NEG BL             ; Sinira carparsa BL'nin yonunu tersine cevir
Y_D:
    MOV DH, 22          
    MOV DL, top_x       
    CALL IMLEC_KONUMLA
    MOV DL, 'O'         
    MOV AH, 02H
    INT 21H             ; Yeni konuma topu cizer
    
    CALL GECIKME        
    
    ; INT 16H ile programi durdurmadan (non-blocking) tus dinlemesi yapilir.
    MOV AH, 01H         
    INT 16H             
    JZ YON_L            ; Tusa basilmadiysa harekete devam et
    
    MOV AH, 00H         
    INT 16H
    CMP AL, 20H         ; Basilan tus 'Space' (Hex: 20H) mi?
    JNE YON_L           
    RET                 ; Space ise X koordinatini kilitler ve cikar
YON_SECIMI ENDP

GUC_SECIMI PROC         
    ; Guc seviyesi 1 ile 9 arasinda gidip gelir, Space tusu ile sabitlenir.
    MOV guc_seviyesi, 1 
    MOV BL, 1           
GUC_L:
    MOV DH, 2           
    MOV DL, 35          
    CALL IMLEC_KONUMLA
    LEA DX, guc_str     
    MOV AH, 09H
    INT 21H
    MOV DL, guc_seviyesi
    ADD DL, '0'         
    MOV AH, 02H
    INT 21H             
    
    ADD guc_seviyesi, BL
    CMP guc_seviyesi, 9 
    JE G_T              
    CMP guc_seviyesi, 1 
    JE G_T              
    JMP G_D
G_T: NEG BL             
G_D:
    CALL GECIKME        
    MOV AH, 01H         
    INT 16H
    JZ GUC_L            
    MOV AH, 00H         
    INT 16H
    CMP AL, 20H         
    JNE GUC_L           
    RET                 
GUC_SECIMI ENDP

ATIS_YAP PROC           
    ; Secilen guc seviyesine 15 taban deger eklenerek topun menzili belirlenir.
    MOV CX, 0           
    MOV CL, guc_seviyesi
    ADD CX, 15          

A_DONGU:                
    ; Top yukari dogru (Y ekseni azaltilarak) hareket ettirilir
    MOV DH, top_y       
    MOV DL, top_x       
    CALL IMLEC_KONUMLA
    MOV DL, ' '         
    MOV AH, 02H
    INT 21H
    
    DEC top_y           
    
    ; --- CARPISMA (COLLISION) KONTROLU ---
    PUSH CX             ; Dis dongu olan firlatma sayaci (CX) korumaya alinir
    MOV SI, 0           
    MOV CX, toplam_pin  
C_KONTROL:
    CMP pin_durum[SI], 1; Pin devrilmisse kontrol etme
    JNE C_ATLA          
    
    ; Topun X ve Y koordinatlari ile mevcut pinin koordinatlari kiyaslanir
    MOV AL, top_x       
    CMP AL, pin_x[SI]   
    JNE C_ATLA          
    MOV AL, top_y       
    CMP AL, pin_y[SI]   
    JNE C_ATLA          
    
    ; Eger X ve Y eslesirse vurma islemi gerceklesir
    MOV pin_durum[SI], 0  ; Pin bellekten devrilmis olarak isaretlenir
    INC skor              ; Skor artirilir
    CALL SKOR_YAZDIR      ; Skor ekranda aninda guncellenir
    
    ; Patlama Efekti (Carpisma hissi icin)
    MOV DH, top_y       
    MOV DL, top_x       
    CALL IMLEC_KONUMLA
    MOV DL, '*'         
    MOV AH, 02H
    INT 21H             
    
    CALL GECIKME        
    CALL GECIKME
    
    POP CX              ; Dis dongu sayaci geri cagirilir
    JMP A_BITTI         ; Top carpismada durur, delip gecmez
    
C_ATLA:
    INC SI              
    LOOP C_KONTROL      ; 10 pin taranana kadar devam eder
    POP CX              
    
    ; Carpisma yoksa top yeni koordinatinda cizilir
    MOV DH, top_y       
    MOV DL, top_x
    CALL IMLEC_KONUMLA
    MOV DL, 'O'         
    MOV AH, 02H
    INT 21H
    
    LOOP A_DONGU        ; Menzil bitene kadar atis dongusu devam eder
    
A_BITTI:                
    ; Atis bitince top ekrandan silinir ve yeni tur icin baslangic pozisyonuna alinir
    MOV DH, top_y       
    MOV DL, top_x
    CALL IMLEC_KONUMLA
    MOV DL, ' '         
    MOV AH, 02H
    INT 21H
    MOV top_y, 22       
    RET                 
ATIS_YAP ENDP

IMLEC_KONUMLA PROC      
    ; INT 10H / AH=02H ile gonderilen DH(Satir) ve DL(Sutun) degerine gore imleci goturur
    MOV AH, 02H         
    MOV BH, 00H         
    INT 10H             
    RET
IMLEC_KONUMLA ENDP

GECIKME PROC            
    ; INT 15H / AH=86H donanimsal bekleme (delay) kesmesidir.
    ; CX ve DX yazmaclarinda belirtilen mikrosaniye kadar islemciyi duraklatir.
    PUSH AX             
    PUSH CX
    PUSH DX
    
    MOV CX, 0001H       
    MOV DX, 86A0H       
    MOV AH, 86H         
    INT 15H             
    
    POP DX              
    POP CX
    POP AX
    RET
GECIKME ENDP

END MAIN