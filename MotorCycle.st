PROGRAM MotorCycle
VAR
    (* Вхідні сигнали *)
    startButton     : BOOL := FALSE;
    stopButton      : BOOL := FALSE;
    (* Вихідні сигнали *)
    motorRunning    : BOOL := FALSE;
    signalLamp      : BOOL := FALSE;
    (* Внутрішні стани *)
    processActive   : BOOL := FALSE;   (* Цикл активний *)
    startButtonPrev : BOOL := FALSE;   (* Попередній стан кнопки Пуск *)
    blinkPrevQ      : BOOL := FALSE;   (* Попередній стан blinkTimer.Q *)
    (* Таймери (функціональні блоки IEC 61131-3) *)
    startDelay      : TON1s;
    runTimer        : TON1s;
    blinkTimer      : TON100ms;
END_VAR

(* ========================================================= *)
(* Таймери та часові алгоритми                               *)
(* ========================================================= *)
IF startButton AND NOT startButtonPrev AND NOT processActive THEN
    processActive := TRUE;
END_IF;
startButtonPrev := startButton;

(* Stop the cycle *)
IF stopButton THEN
    processActive := FALSE;
    motorRunning := FALSE;
    signalLamp := FALSE;
END_IF;

(* Start delay: 3 seconds *)
startDelay(processActive, 3);

(* Run duration: 10 seconds after the start delay *)
runTimer(startDelay.Q, 10);

(* End the cycle after the 10-second run period *)
IF runTimer.Q THEN
    processActive := FALSE;
END_IF;

(* Run the motor after the start delay *)
motorRunning := processActive AND startDelay.Q AND NOT runTimer.Q;

(* Toggle the lamp every 500 ms *)
blinkTimer(processActive AND NOT blinkTimer.Q, 5);
IF NOT processActive THEN
    signalLamp := FALSE;
    blinkPrevQ := FALSE;
ELSIF blinkTimer.Q AND NOT blinkPrevQ THEN
    signalLamp := NOT signalLamp;
END_IF;
blinkPrevQ := blinkTimer.Q;
