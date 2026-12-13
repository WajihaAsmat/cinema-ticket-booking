TITLE Cinema Ticket Booking System

.386
option casemap:none

INCLUDE Irvine32.inc
INCLUDE macros.inc

.stack 4096

FormatFixed PROTO, value:DWORD, pDest:PTR BYTE, fieldWidth:DWORD

MAX_BOOKINGS = 500
RECORD_SIZE = 57
DATABASE_BUFFER_SIZE = 30000

.data
loginPassword BYTE "1234",0
adminPIN      BYTE "2468",0
passwordInput BYTE 32 DUP(0)
passwordLength DWORD 0
loginAttempts DWORD 0

databaseFile  BYTE "bookings.txt",0
databaseBuffer BYTE DATABASE_BUFFER_SIZE DUP(0)
recordLine    BYTE RECORD_SIZE DUP(0)
digitBuffer   BYTE 10 DUP(0)
fileHandle    DWORD ?
bytesRead     DWORD 0
databaseError DWORD 0
saveOK        DWORD 0

movie1 BYTE "The Last Frontier",0
movie2 BYTE "City of Dreams",0
movie3 BYTE "The Hidden Kingdom",0
moviePointers DWORD OFFSET movie1, OFFSET movie2, OFFSET movie3
show1 BYTE "10:00 AM",0
show2 BYTE "02:00 PM",0
show3 BYTE "07:00 PM",0
showPointers DWORD OFFSET show1, OFFSET show2, OFFSET show3

seatStatus BYTE 180 DUP(0)
bookingIDs DWORD MAX_BOOKINGS DUP(0)
bookingMovies DWORD MAX_BOOKINGS DUP(0)
bookingShows DWORD MAX_BOOKINGS DUP(0)
bookingSeatMasks BYTE (MAX_BOOKINGS * 20) DUP(0)
bookingTicketCounts DWORD MAX_BOOKINGS DUP(0)
bookingSubtotals DWORD MAX_BOOKINGS DUP(0)
bookingDiscounts DWORD MAX_BOOKINGS DUP(0)
bookingTotals DWORD MAX_BOOKINGS DUP(0)
bookingActive BYTE MAX_BOOKINGS DUP(0)

bookingCount DWORD 0
nextBookingID DWORD 1001
totalRevenue DWORD 0
selectedMovie DWORD 0
selectedShow DWORD 0
performanceOffset DWORD 0
seatNumber DWORD 0
tempMask BYTE 20 DUP(0)
regularCount DWORD 0
vipCount DWORD 0
ticketCount DWORD 0
subtotal DWORD 0
discount DWORD 0
finalAmount DWORD 0
recordIndex DWORD 0
loopIndex DWORD 0
lineOffset DWORD 0
lineCount DWORD 0
fieldValue DWORD 0
movieIndex DWORD 0
showIndex DWORD 0
baseOffset DWORD 0
currentBookingID DWORD 0
inputValue DWORD 0

mainTitle BYTE "========================================",0dh,0ah
          BYTE "       CINEMA TICKET BOOKING SYSTEM",0dh,0ah
          BYTE "========================================",0
loginPrompt BYTE "Enter your password: ",0
loginDenied BYTE "Incorrect password.",0dh,0ah,0
loginLocked BYTE "Too many failed attempts. Exiting.",0dh,0ah,0
loginAccepted BYTE "Login successful.",0dh,0ah,0
noDatabase BYTE "No saved database found; starting with an empty booking list.",0dh,0ah,0
loadErrorText BYTE "Could not safely load bookings.txt. The program will exit to protect saved data.",0dh,0ah,0
saveErrorText BYTE "ERROR: The database could not be saved. Your latest change is only in memory.",0dh,0ah,0
saveSuccessText BYTE "Database saved.",0dh,0ah,0
invalidChoice BYTE "Invalid choice. Please try again.",0dh,0ah,0
invalidSelection BYTE "Enter a number in the displayed range.",0dh,0ah,0
notAvailable BYTE "That seat is already booked or was selected twice.",0dh,0ah,0
noSeatsSelected BYTE "No seats were selected; booking cancelled.",0dh,0ah,0
bookingLimitText BYTE "Booking record limit reached. Cancelled records are retained for history.",0dh,0ah,0
noActiveBookings BYTE "There are no active bookings to cancel.",0dh,0ah,0
bookingNotFound BYTE "No active booking has that ID.",0dh,0ah,0
cancelledText BYTE "Booking cancelled. The full ticket amount has been refunded.",0dh,0ah,0
resetPrompt BYTE "Reset all seats and cancel all active bookings? Enter 1 for yes, 0 for no: ",0
resetDone BYTE "All active bookings were cancelled and seats are available.",0dh,0ah,0
adminPrompt BYTE "Enter administrator PIN: ",0
adminDenied BYTE "Incorrect administrator PIN.",0dh,0ah,0
adminTitle BYTE 0dh,0ah,"--- ADMIN PANEL ---",0dh,0ah
             BYTE "1. View booking records",0dh,0ah
             BYTE "2. Reset seats / cancel all active bookings",0dh,0ah
             BYTE "3. View revenue summary",0dh,0ah
             BYTE "4. Return to main menu",0dh,0ah
             BYTE "Choice: ",0
mainMenuText BYTE 0dh,0ah,"--- MAIN MENU ---",0dh,0ah
              BYTE "1. Book tickets",0dh,0ah
              BYTE "2. Cancel booking",0dh,0ah
              BYTE "3. View seat availability",0dh,0ah
              BYTE "4. Administrator",0dh,0ah
              BYTE "5. Exit",0dh,0ah
              BYTE "Choice: ",0
movieMenuText BYTE 0dh,0ah,"Movies:",0dh,0ah
               BYTE "1. The Last Frontier",0dh,0ah
               BYTE "2. City of Dreams",0dh,0ah
               BYTE "3. The Hidden Kingdom",0dh,0ah
               BYTE "Select movie (1-3): ",0
showMenuText BYTE 0dh,0ah,"Show times:",0dh,0ah
              BYTE "1. 10:00 AM",0dh,0ah
              BYTE "2. 02:00 PM",0dh,0ah
              BYTE "3. 07:00 PM",0dh,0ah
              BYTE "Select show (1-3): ",0
seatLegend BYTE "Seats 1-15: Regular (Rs. 500) | Seats 16-20: VIP (Rs. 1,000)",0dh,0ah,0
seatPrompt BYTE "Enter a seat number (1-20), or 0 when finished: ",0
seatHeader BYTE 0dh,0ah,"Seat availability (A=available, B=booked):",0dh,0ah,0
availableText BYTE " [A] ",0
bookedText BYTE " [B] ",0
regularText BYTE " Regular",0
vipText BYTE " VIP",0
receiptTitle BYTE 0dh,0ah,"========== BOOKING RECEIPT ==========",0dh,0ah,0
bookingIdLabel BYTE "Booking ID: ",0
movieLabel BYTE "Movie: ",0
showLabel BYTE "Show: ",0
seatsLabel BYTE "Seats: ",0
regularCountLabel BYTE "Regular tickets: ",0
vipCountLabel BYTE "VIP tickets: ",0
ticketCountLabel BYTE "Total tickets: ",0
subtotalLabel BYTE "Subtotal (Rs.): ",0
discountLabel BYTE "Discount (Rs.): ",0
totalLabel BYTE "Amount payable (Rs.): ",0
bookingDone BYTE "Booking created.",0dh,0ah,0
noDiscount BYTE " (no discount)",0
cancelPrompt BYTE "Enter booking ID to cancel: ",0
bookingListTitle BYTE 0dh,0ah,"--- BOOKING RECORDS ---",0dh,0ah,0
activeLabel BYTE "ACTIVE",0
cancelledLabel BYTE "CANCELLED / REFUNDED",0
revenueTitle BYTE 0dh,0ah,"--- REVENUE SUMMARY ---",0dh,0ah,0
revenueLabel BYTE "Revenue from active bookings (Rs.): ",0
activeBookingsLabel BYTE "Active bookings: ",0
noRecordsText BYTE "No booking records.",0dh,0ah,0
pressKeyText BYTE 0dh,0ah,"Press any key to continue...",0
byeText BYTE 0dh,0ah,"Thank you for using the Cinema Ticket Booking System.",0dh,0ah,0

.code

main PROC
    call Clrscr
    mov edx,OFFSET mainTitle
    call WriteString
    call Crlf
    call LoginScreen
    cmp eax,1
    jne programExit

    call LoadDatabase
    cmp eax,1
    jne programExit

mainMenu:
    mov edx,OFFSET mainMenuText
    call WriteString
    call ReadInt
    cmp eax,1
    je menuBook
    cmp eax,2
    je menuCancel
    cmp eax,3
    je menuSeats
    cmp eax,4
    je menuAdmin
    cmp eax,5
    je programExit
    mov edx,OFFSET invalidChoice
    call WriteString
    jmp mainMenu

menuBook:
    call BookTickets
    jmp mainMenu
menuCancel:
    call CancelBooking
    jmp mainMenu
menuSeats:
    call ChoosePerformance
    cmp eax,1
    jne mainMenu
    call DisplaySeats
    jmp mainMenu
menuAdmin:
    call AdminLogin
    cmp eax,1
    jne mainMenu
    call AdminMenu
    jmp mainMenu

programExit:
    mov edx,OFFSET byeText
    call WriteString
    exit
main ENDP

LoginScreen PROC
    mov loginAttempts,0
loginTry:
    mov edx,OFFSET loginPrompt
    call WriteString
    call ReadPassword
    mov edx,OFFSET passwordInput
    mov eax,OFFSET loginPassword
    invoke Str_compare, eax, edx
    je loginOK
    mov edx,OFFSET loginDenied
    call WriteString
    inc loginAttempts
    cmp loginAttempts,3
    jb loginTry
    mov edx,OFFSET loginLocked
    call WriteString
    xor eax,eax
    ret
loginOK:
    mov edx,OFFSET loginAccepted
    call WriteString
    mov eax,1
    ret
LoginScreen ENDP

AdminLogin PROC
    mov edx,OFFSET adminPrompt
    call WriteString
    call ReadPassword
    mov edx,OFFSET passwordInput
    mov eax,OFFSET adminPIN
    invoke Str_compare, eax, edx
    je adminLoginOK
    mov edx,OFFSET adminDenied
    call WriteString
    xor eax,eax
    ret
adminLoginOK:
    mov eax,1
    ret
AdminLogin ENDP

ReadPassword PROC USES ecx edi
    mov passwordLength,0
    mov BYTE PTR passwordInput,0
readPasswordChar:
    call ReadChar
    cmp al,13
    je readPasswordDone
    cmp al,8
    je readPasswordBackspace
    cmp passwordLength,30
    jae readPasswordChar
    mov edi,passwordLength
    mov passwordInput[edi],al
    inc passwordLength
    mov BYTE PTR passwordInput[edi+1],0
    mov al,'*'
    call WriteChar
    jmp readPasswordChar
readPasswordBackspace:
    cmp passwordLength,0
    je readPasswordChar
    dec passwordLength
    mov edi,passwordLength
    mov BYTE PTR passwordInput[edi],0
    mov al,8
    call WriteChar
    mov al,' '
    call WriteChar
    mov al,8
    call WriteChar
    jmp readPasswordChar
readPasswordDone:
    call Crlf
    ret
ReadPassword ENDP

LoadDatabase PROC USES ebx ecx edx esi edi
    mov edx,OFFSET databaseFile
    call OpenInputFile
    cmp eax,INVALID_HANDLE_VALUE
    jne loadFileOpened
    call GetLastError
    cmp eax,2
    je loadFirstRun
    cmp eax,3
    je loadFirstRun
    mov edx,OFFSET loadErrorText
    call WriteString
    call WriteWindowsMsg
    xor eax,eax
    ret

loadFirstRun:
    mov edx,OFFSET noDatabase
    call WriteString
    mov eax,1
    ret

loadFileOpened:
    mov fileHandle,eax
    mov eax,fileHandle
    mov edx,OFFSET databaseBuffer
    mov ecx,DATABASE_BUFFER_SIZE
    call ReadFromFile
    jc loadReadFailed
    mov bytesRead,eax
    mov eax,fileHandle
    call CloseFile
    mov fileHandle,INVALID_HANDLE_VALUE
    cmp bytesRead,DATABASE_BUFFER_SIZE
    jae loadInvalid
    mov eax,bytesRead
    xor edx,edx
    mov ebx,RECORD_SIZE
    div ebx
    cmp edx,0
    jne loadInvalid
    cmp eax,MAX_BOOKINGS
    ja loadInvalid
    mov lineCount,eax
    mov lineOffset,0
    mov bookingCount,0
    mov totalRevenue,0
    mov nextBookingID,1001

loadRecordLoop:
    mov eax,lineCount
    cmp lineOffset,eax
    jae loadDone
    mov databaseError,0
    mov eax,lineOffset
    imul eax,RECORD_SIZE
    mov baseOffset,eax
    mov esi,OFFSET databaseBuffer
    add esi,eax

    mov al,[esi+4]
    cmp al,'|'
    jne loadInvalid
    mov al,[esi+6]
    cmp al,'|'
    jne loadInvalid
    mov al,[esi+8]
    cmp al,'|'
    jne loadInvalid
    mov al,[esi+29]
    cmp al,'|'
    jne loadInvalid
    mov al,[esi+32]
    cmp al,'|'
    jne loadInvalid
    mov al,[esi+39]
    cmp al,'|'
    jne loadInvalid
    mov al,[esi+46]
    cmp al,'|'
    jne loadInvalid
    mov al,[esi+53]
    cmp al,'|'
    jne loadInvalid
    cmp BYTE PTR [esi+55],0dh
    jne loadInvalid
    cmp BYTE PTR [esi+56],0ah
    jne loadInvalid

    mov ecx,4
    call ParseDecimal
    mov currentBookingID,eax
    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,5
    mov ecx,1
    call ParseDecimal
    mov movieIndex,eax
    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,7
    mov ecx,1
    call ParseDecimal
    mov showIndex,eax
    cmp movieIndex,1
    jb loadInvalid
    cmp movieIndex,3
    ja loadInvalid
    cmp showIndex,1
    jb loadInvalid
    cmp showIndex,3
    ja loadInvalid
    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    cmp BYTE PTR [esi+54],'0'
    je loadActiveValid
    cmp BYTE PTR [esi+54],'1'
    jne loadInvalid
loadActiveValid:

    mov eax,bookingCount
    cmp eax,MAX_BOOKINGS
    jae loadInvalid
    mov recordIndex,eax
    mov edi,eax
    mov ebx,currentBookingID
    mov bookingIDs[edi*4],ebx
    mov ebx,movieIndex
    mov bookingMovies[edi*4],ebx
    mov ebx,showIndex
    mov bookingShows[edi*4],ebx

    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,9
    mov eax,recordIndex
    imul eax,20
    mov edi,eax
    mov ecx,20
    mov fieldValue,0
loadSeatBits:
    mov al,[esi]
    cmp al,'0'
    je loadSeatZero
    cmp al,'1'
    jne loadInvalid
    mov BYTE PTR bookingSeatMasks[edi],1
    inc fieldValue
    jmp loadSeatNext
loadSeatZero:
    mov BYTE PTR bookingSeatMasks[edi],0
loadSeatNext:
    inc esi
    inc edi
    loop loadSeatBits

    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,30
    mov ecx,2
    call ParseDecimal
    mov edi,recordIndex
    mov bookingTicketCounts[edi*4],eax
    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,33
    mov ecx,6
    call ParseDecimal
    mov edi,recordIndex
    mov bookingSubtotals[edi*4],eax
    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,40
    mov ecx,6
    call ParseDecimal
    mov edi,recordIndex
    mov bookingDiscounts[edi*4],eax
    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,47
    mov ecx,6
    call ParseDecimal
    mov edi,recordIndex
    mov bookingTotals[edi*4],eax
    mov esi,OFFSET databaseBuffer
    add esi,baseOffset
    add esi,54
    mov ecx,1
    call ParseDecimal
    cmp eax,1
    ja loadInvalid
    cmp databaseError,0
    jne loadInvalid
    mov edi,recordIndex
    mov bookingActive[edi],al
    mov eax,bookingTicketCounts[edi*4]
    cmp eax,1
    jb loadInvalid
    cmp eax,20
    ja loadInvalid
    cmp eax,fieldValue
    jne loadInvalid
    mov eax,bookingSubtotals[edi*4]
    sub eax,bookingDiscounts[edi*4]
    jc loadInvalid
    cmp eax,bookingTotals[edi*4]
    jne loadInvalid
    cmp bookingTicketCounts[edi*4],5
    jb loadNoDiscountExpected
    mov eax,bookingSubtotals[edi*4]
    xor edx,edx
    mov ebx,10
    div ebx
    cmp eax,bookingDiscounts[edi*4]
    jne loadInvalid
    jmp loadDiscountChecked
loadNoDiscountExpected:
    cmp bookingDiscounts[edi*4],0
    jne loadInvalid
loadDiscountChecked:

    mov eax,currentBookingID
    cmp eax,nextBookingID
    jb loadIDChecked
    inc eax
    mov nextBookingID,eax
loadIDChecked:
    cmp BYTE PTR bookingActive[edi],0
    je loadRecordStored
    mov eax,bookingMovies[edi*4]
    dec eax
    imul eax,60
    mov ebx,bookingShows[edi*4]
    dec ebx
    imul ebx,20
    add eax,ebx
    mov baseOffset,eax
    mov eax,edi
    imul eax,20
    mov esi,eax
    mov ecx,20
    xor ebx,ebx
loadOccupancy:
    cmp BYTE PTR bookingSeatMasks[esi],0
    je loadOccupancyNext
    mov eax,baseOffset
    add eax,ebx
    cmp BYTE PTR seatStatus[eax],0
    jne loadInvalid
    mov BYTE PTR seatStatus[eax],1
loadOccupancyNext:
    inc esi
    inc ebx
    loop loadOccupancy
    mov eax,bookingTotals[edi*4]
    add totalRevenue,eax

loadRecordStored:
    inc lineOffset
    inc bookingCount
    jmp loadRecordLoop

loadDone:
    mov eax,1
    ret

loadReadFailed:
    mov eax,fileHandle
    call CloseFile
    mov edx,OFFSET loadErrorText
    call WriteString
    call WriteWindowsMsg
    xor eax,eax
    ret

loadInvalid:
    cmp fileHandle,INVALID_HANDLE_VALUE
    je loadInvalidMessage
    mov eax,fileHandle
    call CloseFile
    mov fileHandle,INVALID_HANDLE_VALUE
loadInvalidMessage:
    mov edx,OFFSET loadErrorText
    call WriteString
    mov edx,OFFSET databaseFile
    call WriteString
    call Crlf
    xor eax,eax
    ret
LoadDatabase ENDP

ParseDecimal PROC USES ebx ecx esi edx
    xor eax,eax
parseDecimalLoop:
    cmp ecx,0
    je parseDecimalDone
    movzx ebx,BYTE PTR [esi]
    cmp ebx,'0'
    jb parseDecimalInvalid
    cmp ebx,'9'
    ja parseDecimalInvalid
    sub ebx,'0'
    imul eax,10
    add eax,ebx
    inc esi
    dec ecx
    jmp parseDecimalLoop
parseDecimalInvalid:
    mov databaseError,1
    mov eax,0
parseDecimalDone:
    ret
ParseDecimal ENDP

ChoosePerformance PROC
chooseMovie:
    mov edx,OFFSET movieMenuText
    call WriteString
    call ReadInt
    cmp eax,1
    jb chooseMovieInvalid
    cmp eax,3
    ja chooseMovieInvalid
    mov selectedMovie,eax
    jmp chooseShow
chooseMovieInvalid:
    mov edx,OFFSET invalidSelection
    call WriteString
    jmp chooseMovie

chooseShow:
    mov edx,OFFSET showMenuText
    call WriteString
    call ReadInt
    cmp eax,1
    jb chooseShowInvalid
    cmp eax,3
    ja chooseShowInvalid
    mov selectedShow,eax
    call GetPerformanceOffset
    mov performanceOffset,eax
    mov eax,1
    ret
chooseShowInvalid:
    mov edx,OFFSET invalidSelection
    call WriteString
    jmp chooseShow
ChoosePerformance ENDP

GetPerformanceOffset PROC
    mov eax,selectedMovie
    dec eax
    imul eax,60
    mov edx,selectedShow
    dec edx
    imul edx,20
    add eax,edx
    ret
GetPerformanceOffset ENDP

DisplaySeats PROC USES eax ecx edx esi
    mov edx,OFFSET movieLabel
    call WriteString
    mov eax,selectedMovie
    dec eax
    mov edx,moviePointers[eax*4]
    call WriteString
    call Crlf
    mov edx,OFFSET showLabel
    call WriteString
    mov eax,selectedShow
    dec eax
    mov edx,showPointers[eax*4]
    call WriteString
    call Crlf
    mov edx,OFFSET seatLegend
    call WriteString
    mov edx,OFFSET seatHeader
    call WriteString
    xor esi,esi
displaySeatLoop:
    mov eax,esi
    inc eax
    call WriteDec
    cmp esi,15
    jae displayVipType
    mov edx,OFFSET regularText
    jmp displaySeatType
displayVipType:
    mov edx,OFFSET vipText
displaySeatType:
    call WriteString
    mov eax,performanceOffset
    add eax,esi
    cmp BYTE PTR seatStatus[eax],0
    jne displayBooked
    mov edx,OFFSET availableText
    jmp displaySeatState
displayBooked:
    mov edx,OFFSET bookedText
displaySeatState:
    call WriteString
    inc esi
    mov eax,esi
    xor edx,edx
    mov ecx,5
    div ecx
    cmp edx,0
    jne displayNoNewline
    call Crlf
    jmp displaySeatNext
displayNoNewline:
    mov al,' '
    call WriteChar
displaySeatNext:
    cmp esi,20
    jb displaySeatLoop
    call Crlf
    ret
DisplaySeats ENDP

BookTickets PROC USES eax ebx ecx edx esi edi
    cmp bookingCount,MAX_BOOKINGS
    jb bookingHasCapacity
    mov edx,OFFSET bookingLimitText
    call WriteString
    ret
bookingHasCapacity:
    call ChoosePerformance
    call DisplaySeats
    mov edx,OFFSET seatLegend
    call WriteString
    mov regularCount,0
    mov vipCount,0
    mov ticketCount,0
    mov edi,0
    mov ecx,20
clearTempMask:
    mov BYTE PTR tempMask[edi],0
    inc edi
    loop clearTempMask

bookSeatPrompt:
    mov edx,OFFSET seatPrompt
    call WriteString
    call ReadInt
    cmp eax,0
    je bookSeatsDone
    cmp eax,1
    jb bookSeatInvalid
    cmp eax,20
    ja bookSeatInvalid
    mov seatNumber,eax
    dec eax
    mov edi,eax
    cmp BYTE PTR tempMask[edi],0
    jne bookSeatTaken
    mov eax,performanceOffset
    add eax,edi
    cmp BYTE PTR seatStatus[eax],0
    jne bookSeatTaken
    mov BYTE PTR tempMask[edi],1
    cmp edi,15
    jae bookedVIPSeat
    inc regularCount
    jmp bookSeatCounted
bookedVIPSeat:
    inc vipCount
bookSeatCounted:
    inc ticketCount
    jmp bookSeatPrompt
bookSeatInvalid:
    mov edx,OFFSET invalidSelection
    call WriteString
    jmp bookSeatPrompt
bookSeatTaken:
    mov edx,OFFSET notAvailable
    call WriteString
    jmp bookSeatPrompt

bookSeatsDone:
    cmp ticketCount,0
    jne calculateBookingBill
    mov edx,OFFSET noSeatsSelected
    call WriteString
    ret

calculateBookingBill:
    mov eax,regularCount
    imul eax,500
    mov ebx,vipCount
    imul ebx,1000
    add eax,ebx
    mov subtotal,eax
    mov discount,0
    cmp ticketCount,5
    jb bookingNoDiscount
    xor edx,edx
    mov ebx,10
    div ebx
    mov discount,eax
bookingNoDiscount:
    mov eax,subtotal
    sub eax,discount
    mov finalAmount,eax
    mov eax,bookingCount
    mov recordIndex,eax
    mov eax,nextBookingID
    mov currentBookingID,eax
    inc nextBookingID
    mov edi,recordIndex
    mov bookingIDs[edi*4],eax
    mov eax,selectedMovie
    mov bookingMovies[edi*4],eax
    mov eax,selectedShow
    mov bookingShows[edi*4],eax
    mov eax,ticketCount
    mov bookingTicketCounts[edi*4],eax
    mov eax,subtotal
    mov bookingSubtotals[edi*4],eax
    mov eax,discount
    mov bookingDiscounts[edi*4],eax
    mov eax,finalAmount
    mov bookingTotals[edi*4],eax
    mov BYTE PTR bookingActive[edi],1
    mov eax,recordIndex
    imul eax,20
    mov esi,eax
    xor edi,edi
storeBookingSeats:
    mov al,tempMask[edi]
    mov bookingSeatMasks[esi],al
    cmp al,0
    je storeSeatNext
    mov eax,performanceOffset
    add eax,edi
    mov BYTE PTR seatStatus[eax],1
storeSeatNext:
    inc esi
    inc edi
    cmp edi,20
    jb storeBookingSeats
    inc bookingCount
    mov eax,finalAmount
    add totalRevenue,eax
    call SaveDatabase
    mov edx,OFFSET bookingDone
    call WriteString
    cmp saveOK,1
    je printBookingReceipt
    mov edx,OFFSET saveErrorText
    call WriteString
    call WriteWindowsMsg
printBookingReceipt:
    call PrintReceipt
    ret
BookTickets ENDP

PrintReceipt PROC USES eax edx esi edi
    mov edx,OFFSET receiptTitle
    call WriteString
    mov edx,OFFSET bookingIdLabel
    call WriteString
    mov eax,currentBookingID
    call WriteDec
    call Crlf
    mov edx,OFFSET movieLabel
    call WriteString
    mov eax,selectedMovie
    dec eax
    mov edx,moviePointers[eax*4]
    call WriteString
    call Crlf
    mov edx,OFFSET showLabel
    call WriteString
    mov eax,selectedShow
    dec eax
    mov edx,showPointers[eax*4]
    call WriteString
    call Crlf
    mov edx,OFFSET seatsLabel
    call WriteString
    xor esi,esi
receiptSeatLoop:
    cmp tempMask[esi],0
    je receiptSeatNext
    mov eax,esi
    inc eax
    call WriteDec
    mov al,' '
    call WriteChar
receiptSeatNext:
    inc esi
    cmp esi,20
    jb receiptSeatLoop
    call Crlf
    mov edx,OFFSET regularCountLabel
    call WriteString
    mov eax,regularCount
    call WriteDec
    call Crlf
    mov edx,OFFSET vipCountLabel
    call WriteString
    mov eax,vipCount
    call WriteDec
    call Crlf
    mov edx,OFFSET ticketCountLabel
    call WriteString
    mov eax,ticketCount
    call WriteDec
    call Crlf
    mov edx,OFFSET subtotalLabel
    call WriteString
    mov eax,subtotal
    call WriteDec
    call Crlf
    mov edx,OFFSET discountLabel
    call WriteString
    mov eax,discount
    call WriteDec
    call Crlf
    mov edx,OFFSET totalLabel
    call WriteString
    mov eax,finalAmount
    call WriteDec
    call Crlf
    ret
PrintReceipt ENDP

CancelBooking PROC USES eax ebx ecx edx esi edi
    cmp bookingCount,0
    jne cancelHasRecords
    mov edx,OFFSET noActiveBookings
    call WriteString
    ret
cancelHasRecords:
    mov edx,OFFSET cancelPrompt
    call WriteString
    call ReadInt
    mov currentBookingID,eax
    mov recordIndex,0
cancelFindLoop:
    mov edi,recordIndex
    cmp edi,bookingCount
    jae cancelNotFound
    mov eax,bookingIDs[edi*4]
    cmp eax,currentBookingID
    jne cancelFindNext
    cmp BYTE PTR bookingActive[edi],1
    je cancelFound
cancelFindNext:
    inc recordIndex
    jmp cancelFindLoop
cancelFound:
    mov BYTE PTR bookingActive[edi],0
    mov eax,bookingTotals[edi*4]
    sub totalRevenue,eax
    mov eax,bookingMovies[edi*4]
    dec eax
    imul eax,60
    mov ebx,bookingShows[edi*4]
    dec ebx
    imul ebx,20
    add eax,ebx
    mov baseOffset,eax
    mov eax,recordIndex
    imul eax,20
    mov esi,eax
    xor ebx,ebx
cancelSeatLoop:
    cmp bookingSeatMasks[esi],0
    je cancelSeatNext
    mov eax,baseOffset
    add eax,ebx
    mov BYTE PTR seatStatus[eax],0
cancelSeatNext:
    inc esi
    inc ebx
    cmp ebx,20
    jb cancelSeatLoop
    call SaveDatabase
    mov edx,OFFSET cancelledText
    call WriteString
    cmp saveOK,1
    je cancelDone
    mov edx,OFFSET saveErrorText
    call WriteString
    call WriteWindowsMsg
cancelDone:
    ret
cancelNotFound:
    mov edx,OFFSET bookingNotFound
    call WriteString
    ret
CancelBooking ENDP

AdminMenu PROC USES eax edx
adminMenuLoop:
    mov edx,OFFSET adminTitle
    call WriteString
    call ReadInt
    cmp eax,1
    je adminViewRecords
    cmp eax,2
    je adminReset
    cmp eax,3
    je adminRevenue
    cmp eax,4
    ret
    mov edx,OFFSET invalidChoice
    call WriteString
    jmp adminMenuLoop
adminViewRecords:
    call ViewBookingRecords
    jmp adminMenuLoop
adminReset:
    call ResetSeats
    jmp adminMenuLoop
adminRevenue:
    call ShowRevenue
    jmp adminMenuLoop
AdminMenu ENDP

ViewBookingRecords PROC USES eax ebx ecx edx esi edi
    mov edx,OFFSET bookingListTitle
    call WriteString
    cmp bookingCount,0
    jne viewRecordStart
    mov edx,OFFSET noRecordsText
    call WriteString
    ret
viewRecordStart:
    mov recordIndex,0
viewRecordLoop:
    mov edi,recordIndex
    cmp edi,bookingCount
    jae viewRecordDone
    call PrintStoredRecord
    inc recordIndex
    jmp viewRecordLoop
viewRecordDone:
    call WaitForKey
    ret
ViewBookingRecords ENDP

PrintStoredRecord PROC USES eax ebx ecx edx esi edi
    mov edi,recordIndex
    mov edx,OFFSET bookingIdLabel
    call WriteString
    mov eax,bookingIDs[edi*4]
    call WriteDec
    mov al,' '
    call WriteChar
    cmp BYTE PTR bookingActive[edi],1
    jne storedCancelled
    mov edx,OFFSET activeLabel
    jmp storedStatusReady
storedCancelled:
    mov edx,OFFSET cancelledLabel
storedStatusReady:
    call WriteString
    call Crlf
    mov edx,OFFSET movieLabel
    call WriteString
    mov eax,bookingMovies[edi*4]
    dec eax
    mov edx,moviePointers[eax*4]
    call WriteString
    call Crlf
    mov edx,OFFSET showLabel
    call WriteString
    mov eax,bookingShows[edi*4]
    dec eax
    mov edx,showPointers[eax*4]
    call WriteString
    call Crlf
    mov edx,OFFSET seatsLabel
    call WriteString
    mov eax,recordIndex
    imul eax,20
    mov esi,eax
    xor ebx,ebx
storedSeatLoop:
    cmp bookingSeatMasks[esi],0
    je storedSeatNext
    mov eax,ebx
    inc eax
    call WriteDec
    cmp ebx,15
    jae storedSeatVIP
    mov edx,OFFSET regularText
    jmp storedSeatType
storedSeatVIP:
    mov edx,OFFSET vipText
storedSeatType:
    call WriteString
    mov al,' '
    call WriteChar
storedSeatNext:
    inc esi
    inc ebx
    cmp ebx,20
    jb storedSeatLoop
    call Crlf
    mov edx,OFFSET ticketCountLabel
    call WriteString
    mov eax,bookingTicketCounts[edi*4]
    call WriteDec
    call Crlf
    mov edx,OFFSET subtotalLabel
    call WriteString
    mov eax,bookingSubtotals[edi*4]
    call WriteDec
    call Crlf
    mov edx,OFFSET discountLabel
    call WriteString
    mov eax,bookingDiscounts[edi*4]
    call WriteDec
    call Crlf
    mov edx,OFFSET totalLabel
    call WriteString
    mov eax,bookingTotals[edi*4]
    call WriteDec
    call Crlf
    mov al,'-'
    call WriteChar
    call Crlf
    ret
PrintStoredRecord ENDP

ShowRevenue PROC USES eax edx
    mov edx,OFFSET revenueTitle
    call WriteString
    mov edx,OFFSET revenueLabel
    call WriteString
    mov eax,totalRevenue
    call WriteDec
    call Crlf
    mov edx,OFFSET activeBookingsLabel
    call WriteString
    xor eax,eax
    mov loopIndex,0
revenueCountLoop:
    mov ecx,loopIndex
    cmp ecx,bookingCount
    jae revenueCountDone
    cmp BYTE PTR bookingActive[ecx],0
    je revenueCountNext
    inc eax
revenueCountNext:
    inc loopIndex
    jmp revenueCountLoop
revenueCountDone:
    call WriteDec
    call Crlf
    call WaitForKey
    ret
ShowRevenue ENDP

ResetSeats PROC USES eax ecx edx edi
    mov edx,OFFSET resetPrompt
    call WriteString
    call ReadInt
    cmp eax,1
    jne resetCancelled
    mov edi,0
resetRecordsLoop:
    cmp edi,bookingCount
    jae resetSeatsArray
    mov BYTE PTR bookingActive[edi],0
    inc edi
    jmp resetRecordsLoop
resetSeatsArray:
    mov edi,0
    mov ecx,180
resetSeatsLoop:
    mov BYTE PTR seatStatus[edi],0
    inc edi
    loop resetSeatsLoop
    mov totalRevenue,0
    call SaveDatabase
    mov edx,OFFSET resetDone
    call WriteString
    cmp saveOK,1
    je resetFinished
    mov edx,OFFSET saveErrorText
    call WriteString
    call WriteWindowsMsg
resetFinished:
    ret
resetCancelled:
    ret
ResetSeats ENDP

WaitForKey PROC USES eax edx
    mov edx,OFFSET pressKeyText
    call WriteString
    call ReadChar
    call Crlf
    ret
WaitForKey ENDP

SaveDatabase PROC USES eax ebx ecx edx esi edi
    mov edx,OFFSET databaseFile
    call CreateOutputFile
    cmp eax,INVALID_HANDLE_VALUE
    jne saveOpened
    mov saveOK,0
    ret
saveOpened:
    mov fileHandle,eax
    mov loopIndex,0
saveRecordLoop:
    mov eax,loopIndex
    cmp eax,bookingCount
    jae saveClose
    mov edi,OFFSET recordLine
    mov eax,bookingIDs[eax*4]
    mov ecx,4
    invoke FormatFixed, eax, edi, ecx
    mov BYTE PTR recordLine[4],'|'
    mov eax,loopIndex
    mov eax,bookingMovies[eax*4]
    mov BYTE PTR recordLine[5],'0'
    add al,'0'
    mov BYTE PTR recordLine[5],al
    mov BYTE PTR recordLine[6],'|'
    mov eax,loopIndex
    mov eax,bookingShows[eax*4]
    add al,'0'
    mov BYTE PTR recordLine[7],al
    mov BYTE PTR recordLine[8],'|'

    mov eax,loopIndex
    imul eax,20
    mov esi,eax
    mov edi,9
saveSeatMaskLoop:
    mov al,bookingSeatMasks[esi]
    add al,'0'
    mov recordLine[edi],al
    inc esi
    inc edi
    cmp edi,29
    jb saveSeatMaskLoop
    mov BYTE PTR recordLine[29],'|'

    mov eax,loopIndex
    mov eax,bookingTicketCounts[eax*4]
    mov edi,OFFSET recordLine
    add edi,30
    mov ecx,2
    invoke FormatFixed, eax, edi, ecx
    mov BYTE PTR recordLine[32],'|'
    mov eax,loopIndex
    mov eax,bookingSubtotals[eax*4]
    mov edi,OFFSET recordLine
    add edi,33
    mov ecx,6
    invoke FormatFixed, eax, edi, ecx
    mov BYTE PTR recordLine[39],'|'
    mov eax,loopIndex
    mov eax,bookingDiscounts[eax*4]
    mov edi,OFFSET recordLine
    add edi,40
    mov ecx,6
    invoke FormatFixed, eax, edi, ecx
    mov BYTE PTR recordLine[46],'|'
    mov eax,loopIndex
    mov eax,bookingTotals[eax*4]
    mov edi,OFFSET recordLine
    add edi,47
    mov ecx,6
    invoke FormatFixed, eax, edi, ecx
    mov BYTE PTR recordLine[53],'|'
    mov eax,loopIndex
    mov al,bookingActive[eax]
    add al,'0'
    mov recordLine[54],al
    mov BYTE PTR recordLine[55],0dh
    mov BYTE PTR recordLine[56],0ah

    mov eax,fileHandle
    mov edx,OFFSET recordLine
    mov ecx,RECORD_SIZE
    call WriteToFile
    jc saveWriteFailed
    cmp eax,RECORD_SIZE
    jne saveWriteFailed
    inc loopIndex
    jmp saveRecordLoop
saveClose:
    mov eax,fileHandle
    call CloseFile
    mov saveOK,1
    ret
saveWriteFailed:
    mov eax,fileHandle
    call CloseFile
    mov saveOK,0
    ret
SaveDatabase ENDP

FormatFixed PROC USES ebx ecx edx esi edi, value:DWORD, pDest:PTR BYTE, fieldWidth:DWORD
    mov eax,value
    mov edi,pDest
    mov ecx,fieldWidth
    mov ebx,10
    xor esi,esi
formatDigits:
    xor edx,edx
    div ebx
    add dl,'0'
    mov digitBuffer[esi],dl
    inc esi
    cmp eax,0
    jne formatDigits
    mov ecx,fieldWidth
    sub ecx,esi
formatLeadingZeroes:
    cmp ecx,0
    je formatReverseDigits
    mov BYTE PTR [edi],'0'
    inc edi
    dec ecx
    jmp formatLeadingZeroes
formatReverseDigits:
    dec esi
    mov al,digitBuffer[esi]
    mov BYTE PTR [edi],al
    inc edi
    cmp esi,0
    jne formatReverseDigits
    ret
FormatFixed ENDP

END main
