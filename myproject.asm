
.model small
.stack 100h

.data

; -------------------------------
; ARRAYS AND DATA
; -------------------------------

prices       DW 100, 150, 200
seatsLeft    DB 50, 50, 50
ticketsSold  DB 0, 0, 0

; Last booking record:
; [0] = Event number
; [2] = Number of tickets
; [4] = Bill amount

lastBooking  DW 0, 0, 0

; Admin PIN = 1234
adminPIN     DB '1', '2', '3', '4'

configuredTotal DW 100

attempts     DB 0
eventChoice  DB 0
ticketCount  DB 0
peopleCount  DB 0
billAmount   DW 0

; -------------------------------
; MAIN MENU STRINGS
; -------------------------------

mainTitle DB 13,10,'===== EVENT MANAGEMENT SYSTEM =====',13,10,'$'
mainMenu  DB 13,10,'1. Admin Panel',13,10
          DB '2. User Panel',13,10
          DB '3. Exit',13,10
          DB 'Enter choice: $'

adminMenu DB 13,10,'===== ADMIN PANEL =====',13,10
          DB '1. Set Total Price',13,10
          DB '2. Set Ticket Price',13,10
          DB '3. View Total Tickets Sold',13,10
          DB '4. Back',13,10
          DB 'Enter choice: $'

userMenu  DB 13,10,'===== USER PANEL =====',13,10
          DB '1. Book Ticket',13,10
          DB '2. View Price List',13,10
          DB '3. Check Seats Left',13,10
          DB '4. Split Last Bill',13,10
          DB '5. Generate Receipt',13,10
          DB '6. Back',13,10
          DB 'Enter choice: $'

; -------------------------------
; GENERAL STRINGS
; -------------------------------

pinMsg    DB 13,10,'Enter 4-digit Admin PIN: $'
pinWrong  DB 13,10,'Incorrect PIN!',13,10,'$'
pinLocked DB 13,10,'Maximum attempts reached!',13,10,'$'

invalidMsg DB 13,10,'Invalid input!',13,10,'$'
successMsg DB 13,10,'Operation successful!',13,10,'$'

totalMsg  DB 13,10,'Enter new total price (100-999): $'
priceMsg  DB 13,10,'Select event (1-3): $'
newPriceMsg DB 13,10,'Enter new ticket price (100-249): $'
priceSaved DB 13,10,'Ticket price updated!',13,10,'$'

eventMsg DB 13,10,'Select Event:',13,10
         DB '1. Seminar',13,10
         DB '2. Workshop',13,10
         DB '3. Concert',13,10
         DB 'Choice: $'

ticketMsg DB 13,10,'Enter number of tickets (1-4): $'

noSeatsMsg DB 13,10,'Not enough seats available!',13,10,'$'
noBookingMsg DB 13,10,'No previous booking found!',13,10,'$'

discountMsg DB 13,10,'Group discount: Rs 50 applied.',13,10,'$'

billMsg DB 13,10,'Your Bill: Rs $'

priceListMsg DB 13,10,'===== TICKET PRICE LIST =====',13,10,'$'
seatListMsg DB 13,10,'===== AVAILABLE SEATS =====',13,10,'$'

seminarMsg DB 13,10,'Seminar: Rs $'
workshopMsg DB 13,10,'Workshop: Rs $'
concertMsg DB 13,10,'Concert: Rs $'

seminarSeat DB 13,10,'Seminar seats: $'
workshopSeat DB 13,10,'Workshop seats: $'
concertSeat DB 13,10,'Concert seats: $'

soldMsg DB 13,10,'Total tickets sold: $'

splitMsg DB 13,10,'Enter number of people (2-9): $'
shareMsg DB 13,10,'Share per person: Rs $'
remainderMsg DB 13,10,'Remaining amount: Rs $'

receiptTitle DB 13,10,'===== BOOKING RECEIPT =====',13,10,'$'
receiptEvent DB 13,10,'Event: $'
receiptTickets DB 13,10,'Tickets: $'
receiptBill DB 13,10,'Total Bill: Rs $'

seminarName DB 'Seminar$'
workshopName DB 'Workshop$'
concertName DB 'Concert$'

newline DB 13,10,'$'
pressMsg DB 13,10,'Returning to menu...',13,10,'$'

.code

; =====================================
; MAIN PROGRAM
; =====================================

MAIN PROC

    mov ax, @data
    mov ds, ax

MAIN_MENU:

    call ClearScreen

    lea dx, mainTitle
    call PrintString

    lea dx, mainMenu
    call PrintString

    call ReadDigit

    cmp al, 1
    je OPEN_ADMIN

    cmp al, 2
    je OPEN_USER

    cmp al, 3
    je EXIT_PROGRAM

    call InvalidInput
    jmp MAIN_MENU

OPEN_ADMIN:
    call AdminPanel
    jmp MAIN_MENU

OPEN_USER:
    call UserPanel
    jmp MAIN_MENU

EXIT_PROGRAM:
    mov ah, 4Ch
    int 21h

MAIN ENDP


; =====================================
; CLEAR SCREEN USING INT 10H
; =====================================

ClearScreen PROC

    mov ax, 0600h
    mov bh, 07h
    mov cx, 0000h
    mov dx, 184Fh
    int 10h

    ; Set cursor position

    mov ah, 02h
    mov bh, 00h
    mov dx, 0000h
    int 10h

    ret

ClearScreen ENDP


; =====================================
; PRINT STRING USING INT 21H
; =====================================

PrintString PROC

    mov ah, 09h
    int 21h

    ret

PrintString ENDP


; =====================================
; READ ONE VALID DIGIT
; Returns number in AL (0-9)
; =====================================

ReadDigit PROC

READ_AGAIN:

    mov ah, 01h
    int 21h

    cmp al, '0'
    jb READ_AGAIN

    cmp al, '9'
    ja READ_AGAIN

    sub al, '0'

    ret

ReadDigit ENDP


; =====================================
; READ EXACTLY THREE DIGITS
; Returns number in AX
; =====================================

ReadThreeDigits PROC

    push bx
    push cx
    push dx
    push si

    xor bx, bx
    mov cx, 3

READ_THREE:

    call ReadDigit

    xor ah, ah
    push ax

    mov ax, bx
    mov si, 10
    mul si

    pop dx
    add ax, dx

    mov bx, ax

    loop READ_THREE

    mov ax, bx

    pop si
    pop dx
    pop cx
    pop bx

    ret

ReadThreeDigits ENDP


; =====================================
; PRINT NUMBER AS THREE DIGITS
; Example: 100, 050, 999
; Input: AX
; =====================================

Print3Digits PROC

    push ax
    push bx
    push cx
    push dx

    mov bx, 10

    ; Separate units

    xor dx, dx
    div bx

    mov cx, dx

    ; Separate tens

    xor dx, dx
    div bx

    mov bx, dx

    ; Print hundreds

    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h

    ; Print tens

    mov dl, bl
    add dl, '0'
    mov ah, 02h
    int 21h

    ; Print units

    mov dl, cl
    add dl, '0'
    mov ah, 02h
    int 21h

    pop dx
    pop cx
    pop bx
    pop ax

    ret

Print3Digits ENDP


; =====================================
; INVALID INPUT MESSAGE
; =====================================

InvalidInput PROC

    lea dx, invalidMsg
    call PrintString

    ret

InvalidInput ENDP


; =====================================
; ADMIN PANEL
; =====================================

AdminPanel PROC

    mov attempts, 0

PIN_ATTEMPT:

    call ClearScreen

    lea dx, pinMsg
    call PrintString

    mov si, 0
    mov cx, 4

    mov bl, 1

CHECK_PIN:

    call ReadDigit

    add al, '0'

    cmp al, adminPIN[si]
    je PIN_MATCH

    mov bl, 0

PIN_MATCH:

    inc si

    loop CHECK_PIN

    cmp bl, 1
    je ADMIN_ACCESS

    inc attempts

    lea dx, pinWrong
    call PrintString

    cmp attempts, 3
    jb PIN_ATTEMPT

    lea dx, pinLocked
    call PrintString

    ret

ADMIN_ACCESS:

ADMIN_MENU:

    call ClearScreen

    lea dx, adminMenu
    call PrintString

    call ReadDigit

    cmp al, 1
    je SET_TOTAL

    cmp al, 2
    je SET_PRICE

    cmp al, 3
    je SHOW_SOLD

    cmp al, 4
    je ADMIN_EXIT

    call InvalidInput
    jmp ADMIN_MENU

SET_TOTAL:

    call SetTotalPrice
    jmp ADMIN_MENU

SET_PRICE:

    call SetTicketPrice
    jmp ADMIN_MENU

SHOW_SOLD:

    call ViewTotalSold
    jmp ADMIN_MENU

ADMIN_EXIT:

    ret

AdminPanel ENDP


; =====================================
; SET TOTAL PRICE
; =====================================

SetTotalPrice PROC

    lea dx, totalMsg
    call PrintString

    call ReadThreeDigits

    cmp ax, 100
    jb TOTAL_INVALID

    cmp ax, 999
    ja TOTAL_INVALID

    mov configuredTotal, ax

    lea dx, successMsg
    call PrintString

    ret

TOTAL_INVALID:

    call InvalidInput

    ret

SetTotalPrice ENDP


; =====================================
; SET TICKET PRICE
; =====================================

SetTicketPrice PROC

    lea dx, eventMsg
    call PrintString

    call ReadDigit

    cmp al, 1
    jb PRICE_INVALID

    cmp al, 3
    ja PRICE_INVALID

    mov eventChoice, al

    lea dx, newPriceMsg
    call PrintString

    call ReadThreeDigits

    cmp ax, 100
    jb PRICE_INVALID

    cmp ax, 249
    ja PRICE_INVALID

    mov bx, ax

    ; Calculate array index
    ; Each price occupies 2 bytes

    mov al, eventChoice
    dec al

    xor ah, ah

    shl ax, 1

    mov si, ax

    mov prices[si], bx

    lea dx, priceSaved
    call PrintString

    ret

PRICE_INVALID:

    call InvalidInput

    ret

SetTicketPrice ENDP


; =====================================
; USER PANEL
; =====================================

UserPanel PROC

USER_MENU:

    call ClearScreen

    lea dx, userMenu
    call PrintString

    call ReadDigit

    cmp al, 1
    je BOOK_TICKET

    cmp al, 2
    je VIEW_PRICES

    cmp al, 3
    je CHECK_SEATS

    cmp al, 4
    je SPLIT_BILL

    cmp al, 5
    je GENERATE_RECEIPT

    cmp al, 6
    je USER_EXIT

    call InvalidInput
    jmp USER_MENU

BOOK_TICKET:

    call BookTicket
    jmp USER_MENU

VIEW_PRICES:

    call ViewPriceList
    jmp USER_MENU

CHECK_SEATS:

    call CheckSeats
    jmp USER_MENU

SPLIT_BILL:

    call SplitLastBill
    jmp USER_MENU

GENERATE_RECEIPT:

    call GenReceipt
    jmp USER_MENU

USER_EXIT:

    ret

UserPanel ENDP


; =====================================
; BOOK TICKET
; =====================================

BookTicket PROC

    ; Select event

    lea dx, eventMsg
    call PrintString

    call ReadDigit

    cmp al, 1
    jb BOOK_INVALID

    cmp al, 3
    ja BOOK_INVALID

    mov eventChoice, al

    ; Enter ticket quantity

    lea dx, ticketMsg
    call PrintString

    call ReadDigit

    cmp al, 1
    jb BOOK_INVALID

    cmp al, 4
    ja BOOK_INVALID

    mov ticketCount, al

    ; Calculate event array index

    mov al, eventChoice
    dec al

    xor ah, ah

    mov si, ax

    ; Check available seats

    mov al, ticketCount

    cmp seatsLeft[si], al
    jb NOT_ENOUGH_SEATS

    ; Get ticket price

    mov bx, si

    shl bx, 1

    mov ax, prices[bx]

    ; Calculate price * tickets

    xor bx, bx

    mov bl, ticketCount

    mul bx

    ; Apply Rs 50 discount
    ; If tickets >= 3

    cmp ticketCount, 3
    jb NO_DISCOUNT

    sub ax, 50

    push ax

    lea dx, discountMsg
    call PrintString

    pop ax

NO_DISCOUNT:

    mov billAmount, ax

    ; Update available seats

    mov al, seatsLeft[si]

    sub al, ticketCount

    mov seatsLeft[si], al

    ; Update tickets sold

    mov al, ticketsSold[si]

    add al, ticketCount

    mov ticketsSold[si], al

    ; Save last booking record

    xor ax, ax

    mov al, eventChoice
    mov lastBooking[0], ax

    xor ax, ax

    mov al, ticketCount
    mov lastBooking[2], ax

    mov ax, billAmount
    mov lastBooking[4], ax

    ; Display bill

    lea dx, billMsg
    call PrintString

    mov ax, billAmount
    call Print3Digits

    lea dx, newline
    call PrintString

    ret

NOT_ENOUGH_SEATS:

    lea dx, noSeatsMsg
    call PrintString

    ret

BOOK_INVALID:

    call InvalidInput

    ret

BookTicket ENDP


; =====================================
; VIEW PRICE LIST
; =====================================

ViewPriceList PROC

    lea dx, priceListMsg
    call PrintString

    lea dx, seminarMsg
    call PrintString

    mov ax, prices[0]
    call Print3Digits

    lea dx, workshopMsg
    call PrintString

    mov ax, prices[2]
    call Print3Digits

    lea dx, concertMsg
    call PrintString

    mov ax, prices[4]
    call Print3Digits

    lea dx, newline
    call PrintString

    ret

ViewPriceList ENDP


; =====================================
; CHECK AVAILABLE SEATS
; =====================================

CheckSeats PROC

    lea dx, seatListMsg
    call PrintString

    lea dx, seminarSeat
    call PrintString

    xor ax, ax
    mov al, seatsLeft[0]
    call Print3Digits

    lea dx, workshopSeat
    call PrintString

    xor ax, ax
    mov al, seatsLeft[1]
    call Print3Digits

    lea dx, concertSeat
    call PrintString

    xor ax, ax
    mov al, seatsLeft[2]
    call Print3Digits

    lea dx, newline
    call PrintString

    ret

CheckSeats ENDP


; =====================================
; SPLIT LAST BILL
; =====================================

SplitLastBill PROC

    mov ax, lastBooking[4]

    cmp ax, 0
    je NO_LAST_BILL

    lea dx, splitMsg
    call PrintString

    call ReadDigit

    cmp al, 2
    jb SPLIT_INVALID

    cmp al, 9
    ja SPLIT_INVALID

    mov peopleCount, al

    ; Divide bill by people

    mov ax, lastBooking[4]

    xor bx, bx

    mov bl, peopleCount

    xor dx, dx

    div bx

    ; AX = share
    ; DX = remainder

    push dx

    lea dx, shareMsg
    call PrintString

    call Print3Digits

    lea dx, remainderMsg
    call PrintString

    pop ax

    call Print3Digits

    lea dx, newline
    call PrintString

    ret

NO_LAST_BILL:

    lea dx, noBookingMsg
    call PrintString

    ret

SPLIT_INVALID:

    call InvalidInput

    ret

SplitLastBill ENDP


; =====================================
; GENERATE RECEIPT
; =====================================

GenReceipt PROC

    mov ax, lastBooking[4]

    cmp ax, 0
    je NO_RECEIPT

    lea dx, receiptTitle
    call PrintString

    ; Display event name

    lea dx, receiptEvent
    call PrintString

    mov ax, lastBooking[0]

    cmp ax, 1
    je RECEIPT_SEMINAR

    cmp ax, 2
    je RECEIPT_WORKSHOP

    cmp ax, 3
    je RECEIPT_CONCERT

    jmp RECEIPT_END

RECEIPT_SEMINAR:

    lea dx, seminarName
    call PrintString

    jmp PRINT_TICKET_COUNT

RECEIPT_WORKSHOP:

    lea dx, workshopName
    call PrintString

    jmp PRINT_TICKET_COUNT

RECEIPT_CONCERT:

    lea dx, concertName
    call PrintString

PRINT_TICKET_COUNT:

    lea dx, receiptTickets
    call PrintString

    mov ax, lastBooking[2]
    call Print3Digits

    lea dx, receiptBill
    call PrintString

    mov ax, lastBooking[4]
    call Print3Digits

    lea dx, newline
    call PrintString

    ret

NO_RECEIPT:

    lea dx, noBookingMsg
    call PrintString

RECEIPT_END:

    ret

GenReceipt ENDP


; =====================================
; VIEW TOTAL TICKETS SOLD
; EXTRA FUNCTIONALITY
; =====================================

ViewTotalSold PROC

    xor bx, bx

    mov si, 0
    mov cx, 3

SUM_SOLD:

    xor ax, ax

    mov al, ticketsSold[si]

    add bx, ax

    inc si

    loop SUM_SOLD

    lea dx, soldMsg
    call PrintString

    mov ax, bx

    call Print3Digits

    lea dx, newline
    call PrintString

    ret

ViewTotalSold ENDP


END MAIN