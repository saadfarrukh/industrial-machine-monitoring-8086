#make_COM#
org 100h
jmp start

; ==================================================
; DATA SECTION
; ==================================================

titleMsg db 13,10,'==========================================',13,10
         db ' ADVANCED INDUSTRIAL MACHINE MONITORING',13,10
         db ' FAULT DETECTION & MAINTENANCE SYSTEM',13,10
         db '==========================================',13,10,'$'

menuMsg db 13,10,'1. Monitor a Machine',13,10
        db '2. Machine Performance Report',13,10
        db '3. Fault Frequency Analysis',13,10
        db '4. Reset Stopped Machine',13,10
        db '5. Exit',13,10
        db 'Enter choice: $'

machinePrompt db 13,10,'Select Machine (1-3): $'
tempPrompt db 13,10,'Enter temperature (0-150): $'
pressPrompt db 13,10,'Enter pressure (0-100): $'

invalidMsg db 13,10,'Invalid input. Enter up to 3 digits.',13,10,'$'
choiceError db 13,10,'Invalid menu choice.',13,10,'$'
machineError db 13,10,'Select machine 1, 2, or 3.',13,10,'$'
tempError db 13,10,'Temperature must be 0-150.',13,10,'$'
pressError db 13,10,'Pressure must be 0-100.',13,10,'$'

stoppedMsg db 13,10,'MACHINE IS STOPPED! Reset it before monitoring.',13,10,'$'
resetPrompt db 13,10,'Enter machine number to reset (1-3): $'
resetDone db 13,10,'Machine reset successfully.',13,10,'$'
notStoppedMsg db 13,10,'This machine is not stopped.',13,10,'$'

tempLabel db 13,10,'Temperature status: $'
pressLabel db 13,10,'Pressure status: $'
overallLabel db 13,10,'Overall machine status: $'

normalMsg db 'NORMAL',13,10,'$'
warningMsg db 'WARNING - Check machine condition!',13,10,'$'
criticalMsg db 'CRITICAL FAULT - Immediate attention!',13,10,'$'

shutdownMsg db 13,10,'*** EMERGENCY SHUTDOWN SIMULATED ***',13,10,'$'
maintenanceMsg db 13,10,'*** MAINTENANCE ALERT: Repeated faults detected! ***',13,10,'$'

reportTitle db 13,10,'========== MACHINE PERFORMANCE REPORT ==========',13,10,'$'
machineLabel db 13,10,'Machine number: $'
tempValueLabel db ' | Temperature: $'
pressureValueLabel db ' | Pressure: $'
statusValueLabel db ' | Status: $'
faultValueLabel db ' | Faults: $'
criticalValueLabel db ' | Critical faults: $'
inspectionLabel db ' | Inspections: $'
stoppedLabel db ' | Machine state: STOPPED$'
runningLabel db ' | Machine state: RUNNING$'

analysisTitle db 13,10,'========== FAULT FREQUENCY ANALYSIS ==========',13,10,'$'
machine1Fault db 13,10,'Machine 1 faults: $'
machine2Fault db 13,10,'Machine 2 faults: $'
machine3Fault db 13,10,'Machine 3 faults: $'
highestMsg db 13,10,'Machine with highest fault count: $'

exitMsg db 13,10,'System closed successfully.',13,10,'$'
lineMsg db 13,10,'----------------------------------------------',13,10,'$'

; Three machines: each word takes 2 bytes

tempValues dw 0,0,0
pressureValues dw 0,0,0

totalInspections dw 0,0,0
faultCounts dw 0,0,0
criticalCounts dw 0,0,0

; Status: 0 = Normal, 1 = Warning, 2 = Critical

statusValues db 0,0,0
machineStopped db 0,0,0

tempStatus db 0
pressureStatus db 0
overallStatus db 0

machineIndex db 0
highestIndex db 1
highestValue dw 0

; ==================================================
; MAIN PROGRAM
; ==================================================

start:
    push cs
    pop ds

    lea dx,titleMsg
    mov ah,09h
    int 21h

mainMenu:
    lea dx,menuMsg
    mov ah,09h
    int 21h

    call readNumber
    jc badChoice

    cmp ax,1
    je monitorMachine

    cmp ax,2
    je performanceReport

    cmp ax,3
    je faultAnalysis

    cmp ax,4
    je resetMachine

    cmp ax,5
    je exitProgram

badChoice:
    lea dx,choiceError
    mov ah,09h
    int 21h
    jmp mainMenu

; ==================================================
; MACHINE SELECTION AND MONITORING
; ==================================================

monitorMachine:
selectMachine:
    lea dx,machinePrompt
    mov ah,09h
    int 21h

    call readNumber
    jc invalidMachine

    cmp ax,1
    jb invalidMachine

    cmp ax,3
    ja invalidMachine

    dec ax
    mov bx,ax
    mov machineIndex,al

    mov si,ax
    shl si,1

    ; Check whether machine is stopped

    cmp byte ptr [machineStopped+bx],1
    je machineIsStopped

    jmp getTemperature

invalidMachine:
    lea dx,machineError
    mov ah,09h
    int 21h
    jmp selectMachine

machineIsStopped:
    lea dx,stoppedMsg
    mov ah,09h
    int 21h
    jmp mainMenu

; ==================================================
; TEMPERATURE INPUT
; ==================================================

getTemperature:
    lea dx,tempPrompt
    mov ah,09h
    int 21h

    call readNumber
    jc invalidTemperature

    cmp ax,150
    ja temperatureOut

    mov [tempValues+si],ax
    jmp checkTemperature

invalidTemperature:
    lea dx,invalidMsg
    mov ah,09h
    int 21h
    jmp getTemperature

temperatureOut:
    lea dx,tempError
    mov ah,09h
    int 21h
    jmp getTemperature

; ==================================================
; TEMPERATURE CLASSIFICATION
; ==================================================

checkTemperature:
    cmp ax,70
    jbe tempNormal

    cmp ax,90
    jbe tempWarning

    mov tempStatus,2
    jmp getPressure

tempNormal:
    mov tempStatus,0
    jmp getPressure

tempWarning:
    mov tempStatus,1

; ==================================================
; PRESSURE INPUT
; ==================================================

getPressure:
    lea dx,pressPrompt
    mov ah,09h
    int 21h

    call readNumber
    jc invalidPressure

    cmp ax,100
    ja pressureOut

    mov [pressureValues+si],ax
    jmp checkPressure

invalidPressure:
    lea dx,invalidMsg
    mov ah,09h
    int 21h
    jmp getPressure

pressureOut:
    lea dx,pressError
    mov ah,09h
    int 21h
    jmp getPressure

; ==================================================
; PRESSURE CLASSIFICATION
; ==================================================

checkPressure:
    cmp ax,50
    jbe pressureNormal

    cmp ax,70
    jbe pressureWarning

    mov pressureStatus,2
    jmp calculateOverall

pressureNormal:
    mov pressureStatus,0
    jmp calculateOverall

pressureWarning:
    mov pressureStatus,1

; ==================================================
; OVERALL MACHINE STATUS
; ==================================================

calculateOverall:
    mov al,tempStatus

    cmp al,pressureStatus
    jae saveStatus

    mov al,pressureStatus

saveStatus:
    mov overallStatus,al
    mov [statusValues+bx],al

    ; Update inspection count

    inc word ptr [totalInspections+si]

    ; Update fault count if status is not normal

    cmp al,0
    je displayMachineResults

    inc word ptr [faultCounts+si]

    ; Update critical fault count

    cmp al,2
    jne displayMachineResults

    inc word ptr [criticalCounts+si]

    ; Critical fault causes simulated shutdown

    mov byte ptr [machineStopped+bx],1

; ==================================================
; DISPLAY MONITORING RESULTS
; ==================================================

displayMachineResults:
    lea dx,tempLabel
    mov ah,09h
    int 21h

    mov al,tempStatus
    call printStatus

    lea dx,pressLabel
    mov ah,09h
    int 21h

    mov al,pressureStatus
    call printStatus

    lea dx,overallLabel
    mov ah,09h
    int 21h

    mov al,overallStatus
    call printStatus

    ; Show shutdown message for critical fault

    cmp overallStatus,2
    jne checkMaintenance

    lea dx,shutdownMsg
    mov ah,09h
    int 21h

; ==================================================
; MAINTENANCE ALERT
; ==================================================

checkMaintenance:
    cmp word ptr [faultCounts+si],3
    jb monitoringFinished

    lea dx,maintenanceMsg
    mov ah,09h
    int 21h

monitoringFinished:
    jmp mainMenu

; ==================================================
; PERFORMANCE REPORT
; ==================================================

performanceReport:
    lea dx,reportTitle
    mov ah,09h
    int 21h

    mov bx,0
    mov si,0
    mov cx,3

reportLoop:
    lea dx,machineLabel
    mov ah,09h
    int 21h

    mov ax,bx
    inc ax
    call printNumber

    lea dx,tempValueLabel
    mov ah,09h
    int 21h

    mov ax,[tempValues+si]
    call printNumber

    lea dx,pressureValueLabel
    mov ah,09h
    int 21h

    mov ax,[pressureValues+si]
    call printNumber

    lea dx,statusValueLabel
    mov ah,09h
    int 21h

    mov al,[statusValues+bx]
    call printStatus

    lea dx,inspectionLabel
    mov ah,09h
    int 21h

    mov ax,[totalInspections+si]
    call printNumber

    lea dx,faultValueLabel
    mov ah,09h
    int 21h

    mov ax,[faultCounts+si]
    call printNumber

    lea dx,criticalValueLabel
    mov ah,09h
    int 21h

    mov ax,[criticalCounts+si]
    call printNumber

    ; Display machine running/stopped state

    cmp byte ptr [machineStopped+bx],1
    je showStopped

    lea dx,runningLabel
    mov ah,09h
    int 21h
    jmp reportNext

showStopped:
    lea dx,stoppedLabel
    mov ah,09h
    int 21h

reportNext:
    ; Maintenance status in report

    cmp word ptr [faultCounts+si],3
    jb noMaintenanceReport

    lea dx,maintenanceMsg
    mov ah,09h
    int 21h

noMaintenanceReport:
    lea dx,lineMsg
    mov ah,09h
    int 21h

    add si,2
    inc bx
    loop reportLoop

    jmp mainMenu

; ==================================================
; FAULT FREQUENCY ANALYSIS
; ==================================================

faultAnalysis:
    lea dx,analysisTitle
    mov ah,09h
    int 21h

    lea dx,machine1Fault
    mov ah,09h
    int 21h

    mov ax,[faultCounts]
    call printNumber

    lea dx,machine2Fault
    mov ah,09h
    int 21h

    mov ax,[faultCounts+2]
    call printNumber

    lea dx,machine3Fault
    mov ah,09h
    int 21h

    mov ax,[faultCounts+4]
    call printNumber

    ; Find machine with highest fault count

    mov ax,[faultCounts]
    mov highestValue,ax
    mov highestIndex,1

    mov ax,[faultCounts+2]
    cmp ax,highestValue
    jbe checkMachineThree

    mov highestValue,ax
    mov highestIndex,2

checkMachineThree:
    mov ax,[faultCounts+4]
    cmp ax,highestValue
    jbe displayHighest

    mov highestValue,ax
    mov highestIndex,3

displayHighest:
    lea dx,highestMsg
    mov ah,09h
    int 21h

    xor ax,ax
    mov al,highestIndex
    call printNumber

    jmp mainMenu

; ==================================================
; RESET STOPPED MACHINE
; ==================================================

resetMachine:
selectResetMachine:
    lea dx,resetPrompt
    mov ah,09h
    int 21h

    call readNumber
    jc invalidReset

    cmp ax,1
    jb invalidReset

    cmp ax,3
    ja invalidReset

    dec ax
    mov bx,ax

    cmp byte ptr [machineStopped+bx],1
    jne machineNotStopped

    mov byte ptr [machineStopped+bx],0

    lea dx,resetDone
    mov ah,09h
    int 21h

    jmp mainMenu

invalidReset:
    lea dx,machineError
    mov ah,09h
    int 21h
    jmp selectResetMachine

machineNotStopped:
    lea dx,notStoppedMsg
    mov ah,09h
    int 21h
    jmp mainMenu

; ==================================================
; STATUS DISPLAY PROCEDURE
; AL = 0 Normal, 1 Warning, 2 Critical
; ==================================================

printStatus:
    cmp al,0
    je showNormal

    cmp al,1
    je showWarning

    lea dx,criticalMsg
    mov ah,09h
    int 21h
    ret

showNormal:
    lea dx,normalMsg
    mov ah,09h
    int 21h
    ret

showWarning:
    lea dx,warningMsg
    mov ah,09h
    int 21h
    ret

; ==================================================
; NUMBER INPUT PROCEDURE
; Returns AX = number
; CF = 1 if invalid
; Accepts maximum 3 digits
; ==================================================

readNumber:
    push bx
    push cx
    push dx
    push si
    push di

    xor bx,bx
    xor cx,cx
    xor di,di

readCharacter:
    mov ah,01h
    int 21h

    cmp al,13
    je finishInput

    cmp al,'0'
    jb invalidCharacter

    cmp al,'9'
    ja invalidCharacter

    inc cx
    cmp cx,3
    ja invalidCharacter

    cmp di,0
    jne readCharacter

    sub al,'0'
    xor ah,ah
    mov si,ax

    mov ax,bx
    mov dx,10
    mul dx
    add ax,si
    mov bx,ax

    jmp readCharacter

invalidCharacter:
    mov di,1
    jmp readCharacter

finishInput:
    cmp cx,0
    jne checkInput

    mov di,1

checkInput:
    cmp di,0
    jne inputError

    mov ax,bx

    pop di
    pop si
    pop dx
    pop cx
    pop bx

    clc
    ret

inputError:
    pop di
    pop si
    pop dx
    pop cx
    pop bx

    stc
    ret

; ==================================================
; NUMBER OUTPUT PROCEDURE
; AX = number to display
; ==================================================

printNumber:
    push ax
    push bx
    push cx
    push dx

    cmp ax,0
    jne convertNumber

    mov dl,'0'
    mov ah,02h
    int 21h
    jmp finishNumber

convertNumber:
    mov bx,10
    xor cx,cx

divideLoop:
    xor dx,dx
    div bx
    push dx
    inc cx

    cmp ax,0
    jne divideLoop

displayDigits:
    pop dx
    add dl,'0'

    mov ah,02h
    int 21h

    loop displayDigits

finishNumber:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; ==================================================
; EXIT
; ==================================================

exitProgram:
    lea dx,exitMsg
    mov ah,09h
    int 21h

    mov ax,4C00h
    int 21h