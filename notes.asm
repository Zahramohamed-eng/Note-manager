
DATA_SEG SEGMENT
MSGWELCOME DB "===Notes Manager===",13,10,"$"
MENUMSG  DB "===MENU===",13,10,"1-Add Note",13,10,"2-Show Notes",13,10,"3-Clear Note",13,10,"4-Clear All Notes",13,10,"5-Exit",13,10,"Choice: $"
MAX_NOTES  EQU 10
NOTE_SIZE EQU  80
NOTES DB 800 DUP('$')
NOTESCOUNT DB 0
DELETIND DB 0
NEWL DB 13,10,'$'
nonotesmsg DB 13,10,"NO Notes Found.$"
fullmsg DB 13,10 ,"Notes Are Full. $"
EnternoteMSG DB 13,10,"Enter Note:  $"
enternumMsg DB 13,10,"Enter Note Number: $"
invchMsg    DB 13,10,"Invalid Choice. $"
INVALIDNOTEMSG DB 13,10,"Invalid Note Number. $"
deleteMSG DB 13,10,"Note Deleted.  $"
deleteallMSG DB 13,10,"All Notes Deleted.  $"
DATA_SEG ENDS

CODE_SEG SEGMENT
ASSUME CS:CODE_SEG, DS:DATA_SEG

print_string proc near
 MOV AH,09H
 INT 21H
 RET
print_string ENDP

READ_CHAR proc near
 MOV AH,01H
 INT 21H
 RET
READ_CHAR ENDP  

 clear_screen proc near
  mov ax,0600h
  mov bh,07h
  mov cx,0000h
  mov dx,184fh
  int 10h  
  mov ah,02h
  mov bh,0
  mov dx,0000h
  int 10h
 RET
 clear_screen ENDP

MAIN PROC FAR
 MOV AX,DATA_SEG
 MOV DS,AX
MAIN_MENU:
 LEA DX,MENUMSG  
   
 CALL print_string
 CALL READ_CHAR 
 MOV BL,AL
 LEA DX,NEWL
 CALL print_string
 MOV AL,BL
 CMP AL,'1'
 JE ADD_NOTE
 CMP AL,'2'
 JE SHOW_NOTES
 CMP AL,'3'
 JE DELETE_NOTE
 CMP AL,'4'
 JE DELETE_ALL
 CMP AL,'5'
 JE EXIT_PROGRAM
 LEA DX,invchMsg
 CALL print_string 
  CALL READ_CHAR 
 JMP MAIN_MENU

ADD_NOTE:
 MOV AL,NOTESCOUNT
 CMP AL,MAX_NOTES
 JGE NOTES_FULL
 MOV AH,0
 MOV BL,NOTE_SIZE
 MUL BL
 LEA SI,NOTES
 ADD SI,AX
 LEA DX,EnternoteMSG
 CALL print_string
 MOV CX,NOTE_SIZE-1
READ_NOTE:
 CALL READ_CHAR
 CMP AL,13
 JE END_READNOTE
 MOV [SI],AL
 INC SI
 LOOP READ_NOTE
END_READNOTE:
 MOV [SI],'$'
 INC NOTESCOUNT
  LEA DX,NEWL
 CALL print_string 
 call clear_screen 
    
 JMP MAIN_MENU

NOTES_FULL:
 LEA DX,fullmsg
 CALL print_string 
 call clear_screen  
  
 JMP MAIN_MENU

SHOW_NOTES:
 MOV AL,NOTESCOUNT
 CMP AL,0
 JG NOTES_EXIST
 LEA DX,nonotesmsg
 CALL print_string  
 call clear_screen
  CALL READ_CHAR 
 JMP MAIN_MENU

NOTES_EXIST:
 MOV CL,NOTESCOUNT
 MOV CH,0
 MOV SI,0
show_existnotes:
 LEA DX,NEWL
 CALL print_string
 MOV AX,SI
 INC AL
 ADD AL,30H
 MOV DL,AL
 MOV AH,02H
 INT 21H
 MOV DL,'-'
 MOV AH,02H
 INT 21H
 MOV DL,' '
 MOV AH,02H
 INT 21H
 MOV AX,SI
 MOV AH,0
 MOV BL,NOTE_SIZE
 MUL BL
 LEA BX,NOTES
 ADD BX,AX
 MOV DX,BX
 CALL print_string
 INC SI
 CMP SI,CX
 JL show_existnotes 
  LEA DX,NEWL
 CALL print_string 
 call clear_screen 
  CALL READ_CHAR 
 JMP MAIN_MENU

DELETE_NOTE:
 MOV AL,NOTESCOUNT
 CMP AL,0
 JG NOTE_NUM
 LEA DX,nonotesmsg
 CALL print_string  
  LEA DX,NEWL
 CALL print_string  
 call clear_screen 
  CALL READ_CHAR 
 JMP MAIN_MENU

NOTE_NUM:
 LEA DX,enternumMsg
 CALL print_string
 CALL READ_CHAR
 SUB AL,30H
 CMP AL,1
 JL INVALID_NOTENUM
 MOV BL,NOTESCOUNT
 CMP AL,BL
 JG INVALID_NOTENUM
 DEC AL
 MOV AH,0
 MOV BL,NOTE_SIZE
 MUL BL
 LEA BX,NOTES
 ADD BX,AX
 MOV [BX],'$'
 LEA DX,deleteMSG
 CALL print_string 
  LEA DX,NEWL
 CALL print_string 
 call clear_screen
  CALL READ_CHAR 
 JMP MAIN_MENU

INVALID_NOTENUM:
 LEA DX,INVALIDNOTEMSG
 CALL print_string
  LEA DX,NEWL
 CALL print_string 
 call clear_screen 
  CALL READ_CHAR 
 JMP MAIN_MENU

DELETE_ALL:
 MOV NOTESCOUNT,0
 LEA DX,deleteallMSG
 CALL print_string 
  LEA DX,NEWL
 CALL print_string 
 call clear_screen 
  CALL READ_CHAR 
 JMP MAIN_MENU

EXIT_PROGRAM:
 MOV AX,4C00H
 INT 21H
MAIN ENDP

CODE_SEG ENDS
END MAIN