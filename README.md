# Cinema Ticket Booking System

A console-based x86 MASM project using the Irvine32 library. It implements the
features in the COAL proposal and stores booking records in `bookings.txt` in
the program's current working directory. This is a plain-text file database,
not a separate SQL server; it allows the project to remain self-contained in
MASM while preserving bookings between runs.

## Features

- Password-gated startup (`1234`, change `loginPassword` in the `.asm` file).
- Three sample movies and three show times; each performance has 20 seats.
- Seats 1-15 are Regular (Rs. 500); seats 16-20 are VIP (Rs. 1,000).
- Multiple-seat booking, availability checks, duplicate prevention, and
  booking receipts.
- Sequential booking IDs starting at 1001 and a 10% discount for 5 or more
  tickets in one booking.
- Booking cancellation and full refund. Cancelled records remain in the file
  for history, but no longer occupy seats or count toward revenue.
- PIN-protected admin panel (`2468`) for viewing records, resetting all active
  bookings, and checking revenue.
- The database is loaded at startup and rewritten after bookings, cancellations,
  and admin resets. A malformed, oversized, or unreadable database prevents
  startup so that it is not silently overwritten.

The login and admin PINs are demonstration credentials stored in source code;
they are not suitable for protecting a real service.

## Build

Install Visual Studio's x86 C++ build tools and Windows SDK, and install the
Irvine32 library. Open an **x86 Native Tools Command Prompt for Visual Studio**
in this folder and run:

```bat
build.bat
```

By default, `build.bat` expects Irvine32 files in `C:\Irvine\Lib32`. Edit the
`IRVINE` variable in the script if your Irvine32 installation is elsewhere.
The output is `CinemaTicketBooking.exe`.

Run the executable from the folder where you want `bookings.txt` to be kept.
The source uses Irvine32 console input, so it should be run in a normal
interactive Windows console.

## Persistent record format

`bookings.txt` contains one fixed-width text line per booking. Each line stores
the booking ID, movie and show numbers, a 20-character seat bitmap, ticket
count, subtotal, discount, final amount, and active/cancelled status. The
program reconstructs seat availability and revenue from active records when
it starts. The file is maintained by the program; do not edit it manually.
