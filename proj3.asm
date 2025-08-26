; Christian A. Wilkins (cwilkin2@umbc.edu/va96371@umbc.edu)
; CMSC 313 Project 3
; Program takes in a number and string, checks that both are valid,
; and edits the string based on its number of characters

;nasm -f elf64 proj3.asm
;gcc -m64 -o proj3 proj3.o
;./proj3

    section .data
num_req:    db      "Enter a number between 0 and 255: "
len_num:    equ     $-num_req

str_req:    db      10, "Enter a string: "
len_str:    equ     $-str_req

orig_str:   db      10, "Original string: ",
len_orig:   equ     $-orig_str

edit_str:   db      10, "Edited string: "
len_edit:   equ     $-edit_str

newline:    db      10

    section .bss
user_num:   resb    4
user_str:   resb    20
str_increm: resb    10
sum_digits: resb    4
edited_str: resb    20

    section .text

    global main

main:
    jmp     ask_num

ask_num:                                ; for asking for the number
    mov     rax, 1
    mov     rdi, 1
    mov     rsi, num_req
    mov     rdx, len_num
    syscall

    mov     rax, 0                      ; taking in number
    mov     rdi, 0
    mov     rsi, user_num
    mov     rdx, 4                      ; 3 ints and a newline
    syscall

    xor     rax, rax                    ; rax will hold each index of the string number
    xor     rdi, rdi                    ; rdi will hold the intermediate number and multiplicant
    xor     r10, r10                    ; r10 will hold the final number
    mov     r8, user_num                ; r8 will hold the string version of the number
    xor     r11, r11                    ; r11 will hold the sum of digits
    mov     r11b, 0                     ; r11b will just be the byte version of the number
    jmp     loop_convert_num               

loop_convert_num:
    mov     al, byte [r8]               ; move first byte of r8 into al
    cmp     al, 10                      ; compare to newline
    je      error_correc_num            ; if equal we have converted whole number
    cmp     al, 0                       ; compare to null terminator
    je      error_correc_num            ; if equal, we have converted whole number
 
    sub     al, 48                      ; sub 48 from al to make it into an integer
    add     r11b, al                    ; add integer value of al to r11b
    mov     rdi, 10                     ; mov 10 (bc we will multiply by it) into rdi
    movzx   rbx, al                     ; zero extend al to rbx
    mov     rax, r10                    ; take current sum and put it into rax
    mul     rdi                         ; multiply 10 times current sum (to shift places)
    add     rax, rbx                    ; add curent value in rbx to new sum
    xor     r10, r10                    ; clear out r10
    mov     r10, rax                    ; move final sum to r10
    xor     rax, rax                    ; clear out rax

    inc     r8
    jmp     loop_convert_num

error_correc_num:                       ; to make sure user number is valid   
    cmp     r10, 255                    ; make sure number is not above 255
    ja      ask_num
    cmp     r10, 0                      ; make sure number is not below 0
    jb      ask_num
    mov     [sum_digits], r11b          ; move sum of the digits into the variable for it

    jmp     ask_string

ask_string:                             ; for asking for the string
    mov     rax, 1                      ; printing "enter a string"
    mov     rdi, 1
    mov     rsi, str_req
    mov     rdx, len_str
    syscall

    mov     rax, 0                      ; taking in user string
    mov     rdi, 0
    mov     rsi, user_str
    mov     rdx, 20
    syscall

    xor     rax, rax                    ; clear rax
    xor     al, al                      ; clear al
    mov     byte [str_increm], 0        ; store number 0 in string increm
    mov     r8, user_str                ; move address of first char of str to r8
    jmp     count_str
 
count_str:                              ; to count number of characters in str
    mov     al, byte [r8]               ; move first char of user strin to al
    cmp     al, 0                       ; compare char w null terminator
    je      error_correc_str            ; if equal str is done
    cmp     al, 10                      ; compare char w newline
    je      error_correc_str            ; if equal str is done

    inc     r8                          ; mov to next char
    inc     byte [str_increm]           ; +1 to str_increm
    jmp     count_str                   ; loop

error_correc_str:                       ; to make sure string is valid
    cmp     byte [str_increm], 9        ; compare num of chars to 9
    jb      ask_string                  ; if below 9 (8 or less), ask again
    xor     r8, r8                      ; clear r8
    mov     r8, user_str                ; store string in r8
    xor     al, al                      ; clear al
    jmp     vowel_check         

vowel_check:                            ; check if a vowel is in r8
    mov     al, byte[r8]                ; mov next char in user string (in r8) to al
    cmp     al, 0                       ; compare to null terminator
    je      ask_string                  ; if equal ask again bc no vowel
    cmp     al, 10                      ; compare to newline
    je      ask_string                  ; if equal ask again bc no vowel

    cmp     al, 'a'                     ; compare char w vowels, if any equal jmp to print
    je      print_string
    cmp     al, 'e'
    je      print_string
    cmp     al, 'i'
    je      print_string
    cmp     al, 'o'
    je      print_string
    cmp     al, 'u'
    je      print_string

    inc     r8                          ; move r8 to the next character
    jmp     vowel_check                 ; continue looping

print_string:                           ; to print user's string
    mov     rax, 1                      ; printing "original string"
    mov     rdi, 1
    mov     rsi, orig_str
    mov     rdx, len_orig
    syscall
    
    mov     rax, 1                      ; printing user string
    mov     rdi, 1
    mov     rsi, user_str
    movzx   rdx, byte [str_increm]      ; zero extend str increm into rdx
    syscall

    mov     rax, 1                      ; print a newline so it matches project document
    mov     rdi, 1
    mov     rsi, newline
    mov     rdx, 1
    syscall

    jmp     eval_string


eval_string:                            ; determine number of digits in string
    mov     al, [sum_digits]            ; mov sum of the digits into al
    test    al, 1                       ; and the number w 1 in binary
    jz      even_digit                  ; if zero flag (not equal) go to even digit
    jmp     odd_digit                   ; falls thru to jump to odd digit


odd_digit:                              ; if sum of digits was odd
    xor     r8, r8                      ; clear r8 (will pointer increment)
    mov     r8, user_str                ; move string into r8
    mov     r9, r8                      ; put the first char of r8 into r9 to call later
    xor     al, al                      ; clear al
    jmp     xor_cipher


xor_cipher:                             ; to xor each char w sum_digits
    mov     al, byte [r8]               ; move first char of user strin to al
    cmp     al, ' '                     ; compare char w space
    je      copy_space                  ; if equal copy space
    cmp     al, 10                      ; compare char w newline
    je      print_edit                  ; if equal str is done
    cmp     al, 0                       ; compare char w null terminator
    je      print_edit                  ; if equal str is done

    xor     rbx, rbx                    ; clear rbx
    mov     bl, byte [sum_digits]       ; mov the sum of the digits into bl

    xor     al, bl                      ; xor both 8 bit registers 
    mov     byte [r8], al               ; overwrite the old byte

    inc     r8                          ; mov to next char
    jmp     xor_cipher                  ; loop

copy_space:                             ; copy space as it is
    mov     byte [r8], ' '              ; move a space into r8
    inc     r8                          ; move to next char
    jmp     xor_cipher                  ; back to main loop

even_digit:                             ; if the sum of digits is even
    xor     rax, rax                    ; clear rax
    xor     rcx, rcx
    xor     al, al                      ; clear al
    xor     r8, r8                      ; clear r8
    mov     r8, user_str                ; move address of first char of str to r8
    xor     r9, r9                      ; clear r9
    mov     r9b, byte [str_increm]      ; put the value of str_increm in r9
    xor     r10, r10                    ; clear r10
    mov     r10, edited_str             ; move address of edited str to r10
    movzx   rcx, byte [str_increm]      ; move value of str_increm to rcx
    add     r8, rcx                     ; add it to r8 so we can be just past end of str
    dec     r8                          ; decrement r8 so at the last char of the string
    jmp     reverse_string


reverse_string:
    cmp     r9b, 0                      ; if decremented to 0, str is finished
    je      reset_registers             ; if equal str is done

    mov     al, byte [r8]               ; move next char to al
    mov     byte [r10], al              ; push that char to r10

    inc     r10                         ; increment r10 to the next "slot"
    dec     r8                          ; mov to next char
    dec     r9                          ; dec r9 to keep track of how many loops should execute
    jmp     reverse_string              ; loop

reset_registers:
    xor     r8, r8                      ; clear r8
    mov     r8, edited_str              ; put the address of first char of edited str into r8
    xor     r11, r11                    ; clear r11
    movzx   r11, byte [str_increm]      ; zero value of str_increment into r11
    xor     rax, rax                    ; clear rax
    xor     r10, r10                    ; clear r10
    movzx   r10, byte [sum_digits]      ; have r10 hold sum_digits
    xor     r9, r9                      ; clear r9
    jmp     mod_chars           

mod_chars:
    cmp     r11, 0                      ; compare r11 to 0 to see if the string is complete
    je      finish_edit                 ; if it is zero, jmp to finish editing string

    movzx   rax, byte [r8]              ; mov first char into rax (zero extended)
    cmp     al, 0                       ; see if it is null terminator
    je      mov_next                    ; if it is, go to move to next char
    cmp     al, 10                      ; see if it is newline
    je      mov_next                    ; if it is, go to move to next char
    cmp     al, ' '                     ; see if it is a space
    je      mov_next                    ; if it is, go to move to next char

    xor     rdx, rdx                    ; clear rdx to hold remainder
    div     r10                         ; divide whats in rax by r10 (sum_digits)
    cmp     rdx, 0                      ; check if remainder is equal to 0
    jne     mov_next                    ; if remainder doesnt equal 0 then ascii of char wasnt divisible so move to next char

    mov     r9b, byte [r8]              ; move the same char into r9
    cmp     r9b, 'a'                    ; check if r9 is between lowercase a and z and if not, move to next char
    jb      mov_next
    cmp     r9b, 'z'
    ja      mov_next

    sub     r9b, 32                     ; sub 32 to make ascii into uppercase version
    mov     byte [r8], r9b              ; mov new version of char into old spot in r8
    xor     r9, r9                      ; clear r9
    jmp     mov_next                    ; move to next character

mov_next:                               ; to move to next char in string
    inc     r8                          ; increm r8 to point to next char
    dec     r11                         ; decrement r11 to see how many char we have to go

    jmp     mod_chars                   ; loop back to mod_chars

finish_edit:
    mov     r9, edited_str              ; mov edited_str into r9 for printing
    jmp     print_edit

print_edit:                             ; to print edited string
    mov     rax, 1                      ; printing "edited string"
    mov     rdi, 1
    mov     rsi, edit_str
    mov     rdx, len_edit
    syscall

    mov     rax, 1                      ; printing edited user string
    mov     rdi, 1
    mov     rsi, r9
    movzx   rdx, byte [str_increm]      ; set rdx to len of user str
    syscall

    mov     rax, 1                      ; print newline to match proj format
    mov     rdi, 1
    mov     rsi, newline
    mov     rdx, 1
    syscall

    jmp     exit

exit:
    mov     rax, 60
    xor     rdi, rdi
    syscall