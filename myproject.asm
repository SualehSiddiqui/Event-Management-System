.MODEL SMALL
.STACK 100H

.DATA
prices       DW 100, 150, 200
seatsLeft    DB 50, 50, 50
ticketsSold  DB 0, 0, 0

seminarName  DB 'Seminar$'
workshopName DB 'Workshop$'
concertName  DB 'Concert$'

; [0] = Event index, [2] = Number of tickets, [4] = Bill amount
lastBooking  DW 0, 0, 0
billHistory  DW 50 DUP(0)
billCount    DB 0

adminPIN     DB '1','2','3','4'

configuredTotal DW 500
totalRevenue    DW 0

billAmount   DW 0
eventChoice  DB 0
ticketCount  DB 0

mainTitle    DB 13,10,'===== EVENT MANAGEMENT SYSTEM =====$'
mainMenu     DB 13,10,'1. Admin Panel'
             DB 13,10,'2. User Panel'
             DB 13,10,'3. Exit'
             DB 13,10,'Enter choice: $'

adminTitle   DB 13,10,'===== ADMIN PANEL =====$'
adminMenu    DB 13,10,'1. Set Total Price'
             DB 13,10,'2. Set Ticket Price'
             DB 13,10,'3. View Total Tickets Sold'
             DB 13,10,'4. Today', 39,'s Sale'
             DB 13,10,'5. Back'
             DB 13,10,'Enter choice: $'

saleTitle    DB 13,10,'===== TODAY''S SALE =====$'

userTitle    DB 13,10,'===== USER PANEL =====$'
userMenu     DB 13,10,'1. Book Ticket'
             DB 13,10,'2. View Price List'
             DB 13,10,'3. Check Seats Left'
             DB 13,10,'4. Split Last Bill'
             DB 13,10,'5. Generate Receipt'
             DB 13,10,'6. Back'
             DB 13,10,'Enter choice: $'

pinMsg       DB 13,10,'Enter 4-digit Admin PIN: $'
wrongPinMsg  DB 13,10,'Incorrect PIN!$'
lockedMsg    DB 13,10,'Maximum attempts reached!$'

totalMsg     DB 13,10,'Enter daily revenue target (100-999): $'
totalSetMsg  DB 13,10,'Revenue target updated successfully!$'

eventMsg     DB 13,10,'Select Event:'
             DB 13,10,'1. Seminar'
             DB 13,10,'2. Workshop'
             DB 13,10,'3. Concert'
             DB 13,10,'Enter choice: $'

priceMsg     DB 13,10,'Enter new ticket price (100-249): $'
priceSetMsg  DB 13,10,'Ticket price updated successfully!$'

bookQtyMsg   DB 13,10,'Enter number of tickets (1-4): $'

bookingMsg   DB 13,10,'Booking successful!$'
billMsg      DB 13,10,'Your Bill: Rs. $'
discountMsg  DB 13,10,'Rs. 50 discount applied!$'

notEnoughMsg DB 13,10,'Not enough seats available!$'
invalidMsg   DB 13,10,'Invalid choice!$'

priceTitle   DB 13,10,'===== TICKET PRICE LIST =====$'
seminarMsg   DB 13,10,'Seminar: Rs. $'
workshopMsg  DB 13,10,'Workshop: Rs. $'
concertMsg   DB 13,10,'Concert: Rs. $'

seatsTitle   DB 13,10,'===== SEATS LEFT =====$'
seminarSeat  DB 13,10,'Seminar seats: $'
workshopSeat DB 13,10,'Workshop seats: $'
concertSeat  DB 13,10,'Concert seats: $'

soldMsg      DB 13,10,'Total tickets sold: $'

revenueMsg   DB 13,10,'Total Revenue: Rs. $'
targetMsg    DB 13,10,'Daily Target: Rs. $'
remainingMsg DB 13,10,'Remaining Amount: Rs. $'
achievedMsg  DB 13,10,'Daily revenue target achieved!$'
notAchieved  DB 13,10,'Daily revenue target not achieved yet.$'

splitMsg     DB 13,10,'Enter number of people (2-9): $'
shareMsg     DB 13,10,'Each Person Pays: Rs. $'
remainderMsg DB 13,10,'Remaining Amount: Rs. $'
noBookingMsg DB 13,10,'No booking available!$'

receiptTitle DB 13,10,'===== BOOKING RECEIPT =====$'
eventLabel   DB 13,10,'Event: $'
quantityMsg  DB 13,10,'Tickets: $'

historyFull  DB 13,10,'Bill history is full! New bill was not stored.$'
historyMsg   DB 13,10,'Bills stored in history: $'

pressKeyMsg  DB 13,10,13,10,'Press any key to continue...$'
exitMsg      DB 13,10,'Thank you for using the system!$'

.CODE

MAIN PROC

    MOV AX, @DATA
    MOV DS, AX

MAIN_MENU:

    CALL ClearScreen

    LEA DX, mainTitle
    CALL PrintString

    LEA DX, mainMenu
    CALL PrintString

    CALL ReadDigit

    CMP AL, 1
    JE OPEN_ADMIN

    CMP AL, 2
    JE OPEN_USER

    CMP AL, 3
    JE EXIT_PROGRAM

    CALL InvalidChoice
    CALL PauseScreen
    JMP MAIN_MENU

OPEN_ADMIN:
    CALL AdminLogin
    JMP MAIN_MENU

OPEN_USER:
    CALL UserPanel
    JMP MAIN_MENU

EXIT_PROGRAM:

    LEA DX, exitMsg
    CALL PrintString

    MOV AH, 4CH
    INT 21H
MAIN ENDP
    

ClearScreen PROC
    MOV AX, 0600H    ; Scroll entire screen up (clear)
    MOV BH, 07H      ; Normal text attribute
    MOV CX, 0000H    ; Top-left corner (row 0, column 0)
    MOV DX, 184FH    ; Bottom-right corner (row 24, column 79)
    INT 10H

    MOV AH, 02H      ; Set cursor position
    MOV BH, 00H      ; Page 0
    MOV DX, 0000H    ; Row 0, column 0
    INT 10H

    RET
ClearScreen ENDP


PauseScreen PROC
    LEA DX, pressKeyMsg
    CALL PrintString

    MOV AH, 08H      ; Wait for single keystroke without echo
    INT 21H

    RET
PauseScreen ENDP


AdminLogin PROC

    MOV BL, 3

LOGIN_ATTEMPT:

    LEA DX, pinMsg
    CALL PrintString

    MOV SI, 0
    MOV CX, 4
    MOV BH, 1

CHECK_PIN:

    CALL ReadDigit
    ADD AL, '0'

    CMP AL, adminPIN[SI]
    JE PIN_MATCH

    MOV BH, 0

PIN_MATCH:

    INC SI
    LOOP CHECK_PIN

    CMP BH, 1
    JE ADMIN_ACCESS

    LEA DX, wrongPinMsg
    CALL PrintString

    DEC BL
    CMP BL, 0
    JNE LOGIN_ATTEMPT

    LEA DX, lockedMsg
    CALL PrintString
    CALL PauseScreen
    
    RET

ADMIN_ACCESS:

    CALL AdminPanel
    RET

AdminLogin ENDP


AdminPanel PROC
ADMIN_MENU:

    CALL ClearScreen

    LEA DX, adminTitle
    CALL PrintString

    LEA DX, adminMenu
    CALL PrintString

    CALL ReadDigit

    CMP AL, 1
    JE SET_TOTAL

    CMP AL, 2
    JE SET_PRICE

    CMP AL, 3
    JE VIEW_SOLD

    CMP AL, 4
    JE TODAY_SALE

    CMP AL, 5
    JE ADMIN_EXIT

    CALL InvalidChoice
    CALL PauseScreen
    JMP ADMIN_MENU

SET_TOTAL:

    CALL SetTotalPrice
    CALL PauseScreen
    JMP ADMIN_MENU

SET_PRICE:

    CALL SetTicketPrice
    CALL PauseScreen
    JMP ADMIN_MENU

VIEW_SOLD:

    CALL ViewTotalSold
    CALL PauseScreen
    JMP ADMIN_MENU

TODAY_SALE:

    LEA DX, saleTitle
    CALL PrintString

    CALL ShowRevenueStatus
    CALL PauseScreen
    JMP ADMIN_MENU

ADMIN_EXIT:

    RET

AdminPanel ENDP
 
 
SetTotalPrice PROC

    LEA DX, totalMsg
    CALL PrintString

    CALL ReadThreeDigits

    CMP BX, 100
    JB INVALID_TOTAL

    CMP BX, 999
    JA INVALID_TOTAL

    MOV configuredTotal, BX

    LEA DX, totalSetMsg
    CALL PrintString

    CALL ShowRevenueStatus
    RET

INVALID_TOTAL:

    CALL InvalidChoice
    RET

SetTotalPrice ENDP


SetTicketPrice PROC

    CALL SelectEvent

    CMP AL, 0
    JE PRICE_EXIT

    MOV eventChoice, AL

    LEA DX, priceMsg
    CALL PrintString

    CALL ReadThreeDigits

    CMP BX, 100
    JB INVALID_PRICE

    CMP BX, 249
    JA INVALID_PRICE

    XOR AX, AX
    MOV AL, eventChoice
    DEC AX
    SHL AX, 1
    MOV SI, AX

    MOV prices[SI], BX

    LEA DX, priceSetMsg
    CALL PrintString

    RET

INVALID_PRICE:

    CALL InvalidChoice

PRICE_EXIT:

    RET

SetTicketPrice ENDP


ViewTotalSold PROC

    XOR AX, AX
    MOV SI, 0
    MOV CX, 3

SUM_SOLD:

    XOR BX, BX
    MOV BL, ticketsSold[SI]

    ADD AX, BX

    INC SI
    LOOP SUM_SOLD

    PUSH AX

    LEA DX, soldMsg
    CALL PrintString

    POP AX
    CALL PrintNumber

    RET

ViewTotalSold ENDP


UserPanel PROC

USER_MENU:

    CALL ClearScreen

    LEA DX, userTitle
    CALL PrintString

    LEA DX, userMenu
    CALL PrintString

    CALL ReadDigit

    CMP AL, 1
    JE BOOK_TICKET

    CMP AL, 2
    JE VIEW_PRICE

    CMP AL, 3
    JE CHECK_SEATS

    CMP AL, 4
    JE SPLIT_BILL

    CMP AL, 5
    JE GENERATE_RECEIPT

    CMP AL, 6
    JE USER_EXIT

    CALL InvalidChoice
    CALL PauseScreen
    JMP USER_MENU

BOOK_TICKET:

    CALL BookTicket
    CALL PauseScreen
    JMP USER_MENU

VIEW_PRICE:

    CALL ViewPriceList
    CALL PauseScreen
    JMP USER_MENU

CHECK_SEATS:

    CALL CheckSeats
    CALL PauseScreen
    JMP USER_MENU

SPLIT_BILL:

    CALL SplitLastBill
    CALL PauseScreen
    JMP USER_MENU

GENERATE_RECEIPT:

    CALL GenReceipt
    CALL PauseScreen
    JMP USER_MENU

USER_EXIT:

    RET

UserPanel ENDP


SelectEvent PROC

    LEA DX, eventMsg
    CALL PrintString

    CALL ReadDigit

    CMP AL, 1
    JB INVALID_EVENT

    CMP AL, 3
    JA INVALID_EVENT

    RET

INVALID_EVENT:

    CALL InvalidChoice
    XOR AL, AL

    RET

SelectEvent ENDP


BookTicket PROC

    CALL SelectEvent

    CMP AL, 0
    JE BOOK_EXIT

    MOV eventChoice, AL

    LEA DX, bookQtyMsg
    CALL PrintString

    CALL ReadDigit

    CMP AL, 1
    JB INVALID_QUANTITY

    CMP AL, 4
    JA INVALID_QUANTITY

    MOV ticketCount, AL

    ; Calculate event array index

    XOR BX, BX
    MOV BL, eventChoice
    DEC BX

    ; Check available seats

    XOR AX, AX
    MOV AL, ticketCount

    CMP AL, seatsLeft[BX]
    JA NOT_ENOUGH_SEATS

    ; Get ticket price

    SHL BX, 1
    MOV AX, prices[BX]

    ; Calculate bill

    XOR CX, CX
    MOV CL, ticketCount

    MUL CX

    ; Apply discount for 3 or 4 tickets

    CMP ticketCount, 3
    JB NO_DISCOUNT

    SUB AX, 50

NO_DISCOUNT:

    MOV billAmount, AX

    ; Update seats left

    XOR BX, BX
    MOV BL, eventChoice
    DEC BX

    XOR AX, AX
    MOV AL, ticketCount

    SUB seatsLeft[BX], AL

    ; Update tickets sold

    ADD ticketsSold[BX], AL

    ; Store latest booking details

    XOR AX, AX
    MOV AL, eventChoice
    DEC AX

    MOV lastBooking[0], AX

    XOR AX, AX
    MOV AL, ticketCount

    MOV lastBooking[2], AX

    MOV AX, billAmount
    MOV lastBooking[4], AX

    ; Add bill to total revenue

    ADD totalRevenue, AX

    ; Store bill in bill history array

    CMP billCount, 50
    JAE HISTORY_FULL

    XOR BX, BX
    MOV BL, billCount

    SHL BX, 1

    MOV AX, billAmount
    MOV billHistory[BX], AX

    INC billCount

    JMP DISPLAY_BOOKING

HISTORY_FULL:

    LEA DX, historyFull
    CALL PrintString

DISPLAY_BOOKING:

    LEA DX, bookingMsg
    CALL PrintString

    LEA DX, billMsg
    CALL PrintString

    MOV AX, billAmount
    CALL PrintNumber

    CMP ticketCount, 3
    JB BOOK_EXIT

    LEA DX, discountMsg
    CALL PrintString

    RET

NOT_ENOUGH_SEATS:

    LEA DX, notEnoughMsg
    CALL PrintString

    RET

INVALID_QUANTITY:

    CALL InvalidChoice

BOOK_EXIT:

    RET

BookTicket ENDP


ShowRevenueStatus PROC

    LEA DX, revenueMsg
    CALL PrintString

    MOV AX, totalRevenue
    CALL PrintNumber

    LEA DX, historyMsg
    CALL PrintString

    XOR AX, AX
    MOV AL, billCount
    CALL PrintNumber

    LEA DX, targetMsg
    CALL PrintString

    MOV AX, configuredTotal
    CALL PrintNumber

    MOV AX, totalRevenue
    CMP AX, configuredTotal
    JAE TARGET_ACHIEVED

    MOV BX, configuredTotal
    SUB BX, AX

    LEA DX, remainingMsg
    CALL PrintString

    MOV AX, BX
    CALL PrintNumber

    LEA DX, notAchieved
    CALL PrintString

    RET

TARGET_ACHIEVED:

    LEA DX, achievedMsg
    CALL PrintString

    RET

ShowRevenueStatus ENDP


ViewPriceList PROC

    LEA DX, priceTitle
    CALL PrintString

    LEA DX, seminarMsg
    CALL PrintString

    MOV AX, prices[0]
    CALL PrintNumber

    LEA DX, workshopMsg
    CALL PrintString

    MOV AX, prices[2]
    CALL PrintNumber

    LEA DX, concertMsg
    CALL PrintString

    MOV AX, prices[4]
    CALL PrintNumber

    RET

ViewPriceList ENDP


CheckSeats PROC

    LEA DX, seatsTitle
    CALL PrintString

    LEA DX, seminarSeat
    CALL PrintString

    XOR AX, AX
    MOV AL, seatsLeft[0]
    CALL PrintNumber

    LEA DX, workshopSeat
    CALL PrintString

    XOR AX, AX
    MOV AL, seatsLeft[1]
    CALL PrintNumber

    LEA DX, concertSeat
    CALL PrintString

    XOR AX, AX
    MOV AL, seatsLeft[2]
    CALL PrintNumber

    RET

CheckSeats ENDP


SplitLastBill PROC

    CMP lastBooking[2], 0
    JE NO_LAST_BOOKING

    LEA DX, splitMsg
    CALL PrintString

    CALL ReadDigit

    CMP AL, 2
    JB INVALID_SPLIT

    CMP AL, 9
    JA INVALID_SPLIT

    MOV BL, AL
    XOR BH, BH

    MOV AX, lastBooking[4]
    XOR DX, DX

    DIV BX

    ; Save remainder and quotient

    PUSH DX
    PUSH AX

    LEA DX, shareMsg
    CALL PrintString

    POP AX
    CALL PrintNumber

    ; Display remainder

    LEA DX, remainderMsg
    CALL PrintString

    POP AX
    CALL PrintNumber

    RET

NO_LAST_BOOKING:

    LEA DX, noBookingMsg
    CALL PrintString

    RET

INVALID_SPLIT:

    CALL InvalidChoice

    RET

SplitLastBill ENDP


GenReceipt PROC

    CMP lastBooking[2], 0
    JE NO_RECEIPT

    LEA DX, receiptTitle
    CALL PrintString

    LEA DX, eventLabel
    CALL PrintString

    MOV AX, lastBooking[0]

    CMP AX, 0
    JE RECEIPT_SEMINAR

    CMP AX, 1
    JE RECEIPT_WORKSHOP

    JMP RECEIPT_CONCERT

RECEIPT_SEMINAR:

    LEA DX, seminarName
    CALL PrintString

    JMP RECEIPT_QUANTITY

RECEIPT_WORKSHOP:

    LEA DX, workshopName
    CALL PrintString

    JMP RECEIPT_QUANTITY

RECEIPT_CONCERT:

    LEA DX, concertName
    CALL PrintString

RECEIPT_QUANTITY:

    LEA DX, quantityMsg
    CALL PrintString

    MOV AX, lastBooking[2]
    CALL PrintNumber

    LEA DX, billMsg
    CALL PrintString

    MOV AX, lastBooking[4]
    CALL PrintNumber

    CMP lastBooking[2], 3
    JB RECEIPT_STATUS

    LEA DX, discountMsg
    CALL PrintString

RECEIPT_STATUS:

    RET

NO_RECEIPT:

    LEA DX, noBookingMsg
    CALL PrintString

    RET

GenReceipt ENDP

; ==========================================
; Helper Functions
; ==========================================

ReadDigit PROC

READ_AGAIN:

    MOV AH, 01H
    INT 21H

    ; Check lower limit
    CMP AL, '0'
    JB READ_AGAIN

    ; Check upper limit
    CMP AL, '9'
    JA READ_AGAIN

    ; Convert ASCII to number
    SUB AL, '0'
    XOR AH, AH

    RET

ReadDigit ENDP


ReadThreeDigits PROC

    XOR BX, BX
    MOV CX, 3

READ_THREE:

    CALL ReadDigit

    ; Preserve the new digit
    PUSH AX

    ; Multiply previous number by 10
    MOV AX, BX
    MOV DX, 10
    MUL DX

    MOV BX, AX

    ; Add new digit
    POP DX
    ADD BX, DX

    LOOP READ_THREE

    RET

ReadThreeDigits ENDP


PrintString PROC

    MOV AH, 09H
    INT 21H

    RET

PrintString ENDP


PrintNumber PROC

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CMP AX, 0
    JNE CONVERT_NUMBER

    MOV DL, '0'
    MOV AH, 02H
    INT 21H

    JMP NUMBER_DONE

CONVERT_NUMBER:

    XOR CX, CX
    MOV BX, 10

NUMBER_LOOP:

    XOR DX, DX
    DIV BX

    PUSH DX
    INC CX

    CMP AX, 0
    JNE NUMBER_LOOP

PRINT_DIGITS:

    POP DX

    ADD DL, '0'

    MOV AH, 02H
    INT 21H

    LOOP PRINT_DIGITS

NUMBER_DONE:

    POP DX
    POP CX
    POP BX
    POP AX

    RET

PrintNumber ENDP


InvalidChoice PROC

    LEA DX, invalidMsg
    CALL PrintString

    RET

InvalidChoice ENDP

END MAIN