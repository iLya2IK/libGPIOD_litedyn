program gpiod_1x_input;

uses OGLGPIODWrapper, SysUtils;

const aChipName = 'gpiochip0';
      aLineNum = 24;
      aConsumer = 'Consumer';

var
  aChip  : IGPIODChip;
  aLine  : IGPIODLine;
  aValue : TGPIODValue;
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

    aRet := aLine.RequestInput(aConsumer);
    if (TGPIOD.RESULT_FAIL = aRet) then
    begin
      WriteLn('Request line as input failed');
      Exit;
    end;

    // Read input 20 times
    for i := 1 to 20 do
    begin
      aValue := aLine.GetValue;
      if (gpioValueError = aValue) then
      begin
        WriteLn('Read line input failed');
        Exit;
      end;

      WriteLn(Format('Input %d on line #%d', [Integer(aValue) - 1, aLineNum]));
      sleep(1000);
    end;
  finally
    TGPIOD.LibsUnLoad;
  end;
end.

