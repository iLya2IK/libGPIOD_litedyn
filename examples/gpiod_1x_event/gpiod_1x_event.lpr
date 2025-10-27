program gpiod_1x_event;

uses OGLGPIODWrapper, SysUtils;

const aChipName = 'gpiochip0';
      aLineNum  = 25;
      aConsumer = 'Consumer';

var
  aChip  : IGPIODChip;
  aLine  : IGPIODLine;
  aEvent : IGPIODLineEdgeEvent;
  aRet   : TGPIOResult;
  i : integer;
begin
  if TGPIOD.LibsLoadDefault then
  try
    aChip := TGPIOD.OpenChipByName(aChipName);
    if not aChip.IsComplete then
    begin
      WriteLn('Open chip failed');
      Exit;
    end;

    aLine := aChip.GetLine(aLineNum);
    if not aLine.IsComplete then
    begin
      WriteLn('Get line failed');
      Exit;
    end;

    aRet := aLine.RequestRisingEdgeEvents(aConsumer);
    if (TGPIOD.RESULT_FAIL = aRet) then
    begin
      WriteLn('Request event notification failed');
      Exit;
    end;

    // Notify event up to 20 times
    i := 0;
    while (i <= 20) do
    begin
      aRet := aLine.EventWait(TGPIOD.GetTimeSpec(1, 0));
      if (TGPIOD.RESULT_FAIL = aRet) then
      begin
        WriteLn('Wait event notification failed');
        Exit;
      end else
      if (TGPIOD.RESULT_TIMEOUT = aRet) then
      begin
        WriteLn(Format('Wait event notification on line #%d timeout', [aLineNum]));
        Continue;
      end;

      aEvent := aLine.EventRead();
      WriteLn(Format('Get event notification on line #%d %d times', [aLineNum, i]));
      if not aEvent.IsComplete then
      begin
        WriteLn('Read last event notification failed');
        Exit;
      end;
      Sleep(1);

      Inc(i);
    end;
  finally
    TGPIOD.LibsUnLoad;
  end;
end.

