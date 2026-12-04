org 100h
;  Metro Rail Automated Ticketing System
.MODEL SMALL
.STACK 100h
.DATA
    crlf            DB  0Dh, 0Ah, '$'
    banner          DB  "=========================================", 0Dh, 0Ah
                    DB  "   Metro Rail Automated Ticketing System  ", 0Dh, 0Ah
                    DB  "=========================================", 0Dh, 0Ah, '$'
    welcome_msg     DB  0Dh, 0Ah, "Welcome to Metro Rail Automated Ticketing System!", 0Dh, 0Ah, '$'
    instr_msg       DB  "Instructions:", 0Dh, 0Ah
                    DB  "- Use menu to select actions.", 0Dh, 0Ah
                    DB  "- Enter station numbers as prompted.", 0Dh, 0Ah
                    DB  "- Student: 50% off, Senior: 30% off.", 0Dh, 0Ah
                    DB  "- Peak hour (8-10): 20% surcharge.", 0Dh, 0Ah, '$'
    menu_str        DB  0Dh, 0Ah, "========= MAIN MENU =========", 0Dh, 0Ah
                    DB  "1. Recharge Balance", 0Dh, 0Ah
                    DB  "2. Buy Single Ticket", 0Dh, 0Ah
                    DB  "3. Bulk Purchase (Stack)", 0Dh, 0Ah
                    DB  "4. View Balance", 0Dh, 0Ah
                    DB  "5. Daily Summary", 0Dh, 0Ah
                    DB  "6. Exit", 0Dh, 0Ah
                    DB  "============================", 0Dh, 0Ah
                    DB  "Select option (1-6): $"
    prompt_amount   DB  "Enter amount (0-9999): $"
    prompt_src      DB  "Enter source station (1-6): $"
    prompt_dst      DB  "Enter destination station (1-6): $"
    prompt_pax      DB  "Enter number of passengers (1-5): $"
    prompt_role     DB  "Role? (0=Normal 1=Student 2=Senior): $"
    prompt_hour     DB  "Enter current hour (0-23): $"
    msg_recharged   DB  "Balance recharged successfully.", 0Dh, 0Ah, '$'
    msg_ticket_ok   DB  "Ticket purchased successfully!", 0Dh, 0Ah, '$'
    msg_bulk_ok     DB  "Bulk tickets purchased!", 0Dh, 0Ah, '$'
    msg_insuf       DB  "Insufficient balance!", 0Dh, 0Ah, '$'
    msg_balance     DB  "Current Balance: $"
    msg_surge       DB  "[PEAK HOUR] 20% surcharge applied.", 0Dh, 0Ah, '$'
    msg_total_rev   DB  "Total Revenue: $"
    msg_total_pax   DB  "Total Passengers: $"
    msg_invalid     DB  "Invalid input. Try again.", 0Dh, 0Ah, '$'
    wait_key_msg    DB  "Press any key to continue...", 0Dh, 0Ah, '$'
    station_list    DB  "Stations:", 0Dh, 0Ah
                    DB  "1. Uttara", 0Dh, 0Ah
                    DB  "2. Pallabi", 0Dh, 0Ah
                    DB  "3. Mirpur", 0Dh, 0Ah
                    DB  "4. Agargaon", 0Dh, 0Ah
                    DB  "5. Farmgate", 0Dh, 0Ah
                    DB  "6. Motijheel", 0Dh, 0Ah, '$'
    msg_invalid_station DB "Invalid station number. Try again.", 0Dh, 0Ah, '$'
    msg_same_station DB "Source and destination cannot be the same. Try again.", 0Dh, 0Ah, '$'
    exit_msg        DB  "========================================", 0Dh, 0Ah
                    DB  "  Your session has ended.               ", 0Dh, 0Ah
                    DB  "  Thank you for using Metro Rail!       ", 0Dh, 0Ah
                    DB  "  Contact: metro@rail.gov.bd            ", 0Dh, 0Ah
                    DB  "========================================", 0Dh, 0Ah, '$'
    XOR_KEY         EQU 0A5h
    stored_balance  DW  00A5h
    BASE_FARE_UNIT  EQU 20
    log_count       DW  0
    total_revenue   DW  0
    total_passengers DW 0
    fare_word       DW  0
    current_hour    DW  0
    msg_invalid_time DB "Invalid Time! Please enter 0-23 only.", 0Dh, 0Ah, '$'

CHECK_PEAK_HOUR MACRO reg_hour
    LOCAL not_peak, done
    MOV AL, 0
    CMP reg_hour, 8
    JL not_peak
    CMP reg_hour, 10
    JG not_peak
    MOV AL, 1
    JMP done
not_peak:
    MOV AL, 0
done:
ENDM

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

main_start:
    CALL clear_screen
    LEA DX, banner
    MOV AH, 09H
    INT 21H
    LEA DX, welcome_msg
    MOV AH, 09H
    INT 21H
    LEA DX, instr_msg
    MOV AH, 09H
    INT 21H
    CALL wait_key

main_loop:
    CALL clear_screen
    LEA DX, menu_str
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    MOV BL, AL
    MOV AH, 02H
    MOV DL, 0DH
    INT 21H
    MOV DL, 0AH
    INT 21H
    CMP BL, '1'
    JE  do_recharge
    CMP BL, '2'
    JE  do_single
    CMP BL, '3'
    JE  do_bulk
    CMP BL, '4'
    JE  do_view
    CMP BL, '5'
    JE  do_summary
    CMP BL, '6'
    JE  do_exit
    LEA DX, msg_invalid
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP main_loop

; =====================
; RECHARGE
; =====================
do_recharge:
    CALL clear_screen
    LEA DX, prompt_amount
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE recharge_invalid
    MOV BX, stored_balance
    XOR BX, XOR_KEY
    ADD BX, AX
    XOR BX, XOR_KEY
    MOV stored_balance, BX
    LEA DX, msg_recharged
    MOV AH, 09H
    INT 21H
    CALL show_balance
    CALL wait_key
    JMP main_loop

recharge_invalid:
    LEA DX, msg_invalid
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP do_recharge

; =====================
; SINGLE TICKET
; =====================
do_single:
    CALL clear_screen
    LEA DX, prompt_hour
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE invalid_hour
    CMP AX, 23
    JG invalid_hour
    MOV current_hour, AX
    JMP hour_ok

invalid_hour:
    LEA DX, msg_invalid_time
    MOV AH, 09H
    INT 21H
    JMP do_single

hour_ok:
    LEA DX, station_list
    MOV AH, 09H
    INT 21H

single_src_retry:
    LEA DX, prompt_src
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE single_src_inv
    CMP AX, 1
    JL single_src_inv
    CMP AX, 6
    JG single_src_inv
    MOV CX, AX
    JMP single_dst

single_src_inv:
    LEA DX, msg_invalid_station
    MOV AH, 09H
    INT 21H
    JMP single_src_retry

single_dst:
single_dst_retry:
    LEA DX, prompt_dst
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE single_dst_inv
    CMP AX, 1
    JL single_dst_inv
    CMP AX, 6
    JG single_dst_inv
    JMP single_dist_calc

single_dst_inv:
    LEA DX, msg_invalid_station
    MOV AH, 09H
    INT 21H
    JMP single_dst_retry

single_dist_calc:
    CMP AX, CX
    JE single_same_station
    SUB AX, CX
    JNS dist_ok
    NEG AX

dist_ok:
    MOV DX, BASE_FARE_UNIT
    MUL DX
    MOV fare_word, AX
    MOV BX, current_hour
    CHECK_PEAK_HOUR BL
    CMP AL, 1
    JNE no_surge
    MOV AX, fare_word
    MOV DX, 0
    MOV CX, 5
    DIV CX
    ADD fare_word, AX
    LEA DX, msg_surge
    MOV AH, 09H
    INT 21H

no_surge:
single_role_retry:
    LEA DX, prompt_role
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE single_role_inv
    CMP AX, 2
    JG single_role_inv
    MOV BX, AX
    CALL apply_discount
    JMP single_deduct

single_role_inv:
    LEA DX, msg_invalid
    MOV AH, 09H
    INT 21H
    JMP single_role_retry

single_deduct:
    MOV AX, stored_balance
    XOR AX, XOR_KEY
    CMP AX, fare_word
    JB insuf
    SUB AX, fare_word
    XOR AX, XOR_KEY
    MOV stored_balance, AX
    MOV AX, fare_word
    CALL log_transaction
    INC total_passengers
    LEA DX, msg_ticket_ok
    MOV AH, 09H
    INT 21H
    CALL show_balance
    CALL wait_key
    JMP main_loop

single_same_station:
    LEA DX, msg_same_station
    MOV AH, 09H
    INT 21H
    JMP single_dst_retry

insuf:
    LEA DX, msg_insuf
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP main_loop

; =====================
; BULK TICKETS
; =====================
do_bulk:
    CALL clear_screen
    LEA DX, prompt_hour
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE bulk_invalid_time
    CMP AX, 23
    JG bulk_invalid_time
    MOV current_hour, AX
    JMP bulk_time_ok

bulk_invalid_time:
    LEA DX, msg_invalid_time
    MOV AH, 09H
    INT 21H
    JMP do_bulk

bulk_time_ok:
bulk_src_retry:
    LEA DX, prompt_src
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE bulk_src_inv
    CMP AX, 1
    JL bulk_src_inv
    CMP AX, 6
    JG bulk_src_inv
    MOV CX, AX
    JMP bulk_dst

bulk_src_inv:
    LEA DX, msg_invalid_station
    MOV AH, 09H
    INT 21H
    JMP bulk_src_retry

bulk_dst:
bulk_dst_retry:
    LEA DX, prompt_dst
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE bulk_dst_inv
    CMP AX, 1
    JL bulk_dst_inv
    CMP AX, 6
    JG bulk_dst_inv
    JMP bulk_dist_start

bulk_dst_inv:
    LEA DX, msg_invalid_station
    MOV AH, 09H
    INT 21H
    JMP bulk_dst_retry

bulk_dist_start:
    CMP AX, CX
    JE bulk_same_station
    SUB AX, CX
    JNS bulk_dist_ok
    NEG AX

bulk_dist_ok:
    MOV DX, BASE_FARE_UNIT
    MUL DX
    MOV fare_word, AX
    MOV BX, current_hour
    CHECK_PEAK_HOUR BL
    CMP AL, 1
    JNE no_surge_bulk
    MOV AX, fare_word
    MOV DX, 0
    MOV CX, 5
    DIV CX
    ADD fare_word, AX
    LEA DX, msg_surge
    MOV AH, 09H
    INT 21H

no_surge_bulk:
bulk_role_retry:
    LEA DX, prompt_role
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE bulk_role_inv
    CMP AX, 2
    JG bulk_role_inv
    MOV BX, AX
    CALL apply_discount
    JMP bulk_pax

bulk_role_inv:
    LEA DX, msg_invalid
    MOV AH, 09H
    INT 21H
    JMP bulk_role_retry

bulk_pax:
bulk_pax_retry:
    LEA DX, prompt_pax
    MOV AH, 09H
    INT 21H
    CALL read_decimal
    CMP AX, 0FFFFh
    JE bulk_invalid
    CMP AX, 1
    JL bulk_invalid
    CMP AX, 5
    JG bulk_invalid
    MOV CX, AX
    JMP bulk_stack_loop

bulk_invalid:
    LEA DX, msg_invalid
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP bulk_pax_retry

bulk_stack_loop:
    MOV BX, 0
    MOV SI, CX
bulk_push_loop:
    PUSH fare_word
    DEC SI
    JNZ bulk_push_loop

    MOV SI, CX
sum_loop:
    POP DX
    ADD BX, DX
    DEC SI
    JNZ sum_loop

    MOV AX, stored_balance
    XOR AX, XOR_KEY
    CMP AX, BX
    JB insuf_bulk
    SUB AX, BX
    XOR AX, XOR_KEY
    MOV stored_balance, AX
    ADD total_passengers, CX
    ADD total_revenue, BX
    LEA DX, msg_bulk_ok
    MOV AH, 09H
    INT 21H
    CALL show_balance
    CALL wait_key
    JMP main_loop

bulk_same_station:
    LEA DX, msg_same_station
    MOV AH, 09H
    INT 21H
    JMP bulk_dst_retry

insuf_bulk:
    LEA DX, msg_insuf
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP main_loop

; =====================
; VIEW BALANCE
; =====================
do_view:
    CALL clear_screen
    CALL show_balance
    CALL wait_key
    JMP main_loop

; =====================
; DAILY SUMMARY
; =====================
do_summary:
    CALL clear_screen
    LEA DX, msg_total_rev
    MOV AH, 09H
    INT 21H
    MOV AX, total_revenue
    CALL print_decimal
    LEA DX, crlf
    MOV AH, 09H
    INT 21H
    LEA DX, msg_total_pax
    MOV AH, 09H
    INT 21H
    MOV AX, total_passengers
    CALL print_decimal
    LEA DX, crlf
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP main_loop

; =====================
; EXIT
; =====================
do_exit:
    CALL clear_screen
    LEA DX, banner
    MOV AH, 09H
    INT 21H
    LEA DX, crlf
    MOV AH, 09H
    INT 21H
    LEA DX, exit_msg
    MOV AH, 09H
    INT 21H
    CALL wait_key
    MOV AH, 4CH
    INT 21H

MAIN ENDP

; =====================
; PROCEDURES
; =====================
clear_screen PROC
    MOV AX, 0003H
    INT 10H
    RET
clear_screen ENDP

wait_key PROC
    LEA DX, wait_key_msg
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    RET
wait_key ENDP

show_balance PROC
    LEA DX, msg_balance
    MOV AH, 09H
    INT 21H
    MOV AX, stored_balance
    XOR AX, XOR_KEY
    CALL print_decimal
    LEA DX, crlf
    MOV AH, 09H
    INT 21H
    RET
show_balance ENDP

apply_discount PROC
    CMP BX, 1
    JE d_50
    CMP BX, 2
    JE d_30
    RET
d_50:
    SHR fare_word, 1
    RET
d_30:
    MOV AX, fare_word
    MOV CX, 7
    MUL CX
    MOV CX, 10
    DIV CX
    CMP DX, 5
    JL dont_round
    INC AX
dont_round:
    MOV fare_word, AX
    RET
apply_discount ENDP

log_transaction PROC
    ADD total_revenue, AX
    RET
log_transaction ENDP

read_decimal PROC
    MOV BX, 0
    MOV SI, 0
rd_lp:
    MOV AH, 01H
    INT 21H
    CMP AL, 0DH
    JE rd_dn
    CMP AL, '0'
    JL rd_invalid
    CMP AL, '9'
    JG rd_invalid
    INC SI
    SUB AL, '0'
    MOV AH, 0
    PUSH AX
    MOV AX, BX
    MOV BX, 10
    MUL BX
    POP BX
    ADD AX, BX
    MOV BX, AX
    JMP rd_lp
rd_invalid:
    JMP rd_lp
rd_dn:
    CMP SI, 0
    JE rd_bad
    MOV AX, BX
    PUSH AX
    PUSH DX
    MOV AH, 02H
    MOV DL, 0DH
    INT 21H
    MOV DL, 0AH
    INT 21H
    POP DX
    POP AX
    RET
rd_bad:
    MOV AX, 0FFFFh
    RET
read_decimal ENDP

print_decimal PROC
    MOV CX, 0
    MOV BX, 10
pr_lp1:
    MOV DX, 0
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE pr_lp1
pr_lp2:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    LOOP pr_lp2
    RET
print_decimal ENDP

END MAIN