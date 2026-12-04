# Metro Rail Automated Ticketing System

A group academic project developed using 8086 Assembly Language to simulate an automated metro rail ticketing system. The system includes balance management, destination-based fare calculation, passenger discounts, bulk ticket purchasing, and revenue tracking.

## Features

- **Balance Recharge:** Allows users to recharge and view their stored balance. XOR-based encoding is used to encode and decode the stored balance.
- **Destination-Based Fare Calculation:** Calculates ticket fares based on the distance between selected stations, using a fixed fare unit.
- **Bulk Ticket Purchase:** Supports purchasing tickets for up to five passengers. Stack operations (PUSH and POP) are used to calculate the combined fare.
- **Peak-Hour Surcharge:** Applies a 20% surcharge during configured peak hours (8 AM–10 AM).
- **Student/Senior Discounts:** Provides a 50% discount for students and a 30% discount for senior passengers through a separate discount procedure.
- **Revenue Summary:** Tracks total ticket revenue and passenger count during the current program session and displays the summary through the main menu.

## My Individual Contributions

This was a collaborative group academic project. My individual contributions included:

- **Student/Senior Discount Logic:** Implemented the discount calculation procedure using 8086 Assembly instructions. The logic applies a 50% discount for student passengers and a 30% discount for senior passengers using arithmetic operations and conditional branching.

- **Transaction Summary:** Implemented the functionality to track total ticket revenue and the number of passengers during a program session. Also worked on displaying the summary using a decimal conversion procedure.

- **Independent Debugging:** - **Independent Debugging and Input Validation:** Independently debugged the program and improved input validation by modifying the `read_decimal` procedure to detect inputs containing no valid digits and return an error value. Added validation checks for user inputs, including hours, station numbers, passenger roles, passenger counts, recharge amounts, and menu choices. Also improved retry behavior so users are prompted again after entering invalid hours, passenger counts, roles, or recharge amounts. Restricted passenger roles to valid options (0, 1, and 2) and added an error message for invalid menu selections.

## Technologies Used

- 8086 Assembly Language
- EMU8086
- DOS Interrupts

## How to Run

1. Open the `.asm` source file in EMU8086.
2. Assemble the program.
3. Run the program and follow the on-screen menu instructions.

## Project Status

Academic group project with scope for further improvements, including complete transaction logging, persistent daily records, and additional input validation.
