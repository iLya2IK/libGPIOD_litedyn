program gpiod_2x_line_values;

uses OGLGPIOD2Wrapper, SysUtils;

const CHIP_PATH      = '/dev/gpiochip0';
      LINE_CNT       = 3;
      LINE_OFFSET_0  = 5;
      LINE_OFFSET_1  = 3;
      LINE_OFFSET_2  = 7;

// Request a line as input with edge detection.
function RequestLines(const chip_path : String;
                      const offsets : Array of Cardinal;
                      const consumer : String) : IGPIODLineRequest;
var
  req_cfg  : IGPIODRequestConfig;
  settings : IGPIODLineSettings;
  line_cfg : IGPIODLineConfig;
  chip     : IGPIODChip;
  ret      : TGPIOResult;
  i        : integer;
begin
  Result := TGPIOD.EmptyLineRequest;

  chip := TGPIOD.OpenChip(chip_path);
  if not chip.IsComplete then
     Exit;

  settings := TGPIOD.NewLineSettings();
  if not settings.IsComplete then
     Exit;

  settings.SetDirection(gpioDirInput);

  line_cfg := TGPIOD.NewLineConfig();
  if not line_cfg.IsComplete then
     Exit;

  for i := 0 to High(offsets) do
  begin
    ret := line_cfg.AddLineSettings([offsets[i]], settings);

    if (TGPIOD.RESULT_FAIL = ret) then
       Exit;
  end;

  if Length(consumer) > 0 then
  begin
    req_cfg := TGPIOD.NewRequestConfig();
    if not req_cfg.IsComplete then
       Exit;

     req_cfg.SetConsumer(consumer);
  end else
     req_cfg := TGPIOD.EmptyRequestConfig;

  Result := chip.RequestLines(req_cfg, line_cfg);
end;

procedure PrintValues(const offsets : Array of Cardinal;
                      const aValues : TGPIODValues);
var
  i : integer;
begin
  for i := 0 to High(aValues) do
  begin
    case aValues[i] of
    gpioValueError    : WriteLn(Format('Error reading value %d', [offsets[i]]));
    gpioValueActive   : WriteLn(Format('%d=Active', [offsets[i]]));
    gpioValueInactive : WriteLn(Format('%d=Inactive', [offsets[i]]));
    end;
  end;
  WriteLn;
end;

var
  aRequest : IGPIODLineRequest;
  aValues  : TGPIODValues;
  aOffsets : TGPIODOffests;
  aRet     : TGPIOResult;
begin
  if TGPIOD.LibsLoadDefault then
  try
    SetLength(aOffsets, LINE_CNT);
    aOffsets[0] :=  LINE_OFFSET_0;
    aOffsets[1] :=  LINE_OFFSET_1;
    aOffsets[2] :=  LINE_OFFSET_2;
    // Example configuration - customize to suit your situation.
    aRequest := RequestLines(CHIP_PATH,
                             aOffsets,
  			     'get-line-values');
    if not aRequest.IsComplete then
    begin
      WriteLn('Failed to request line');
      Exit;
    end;

    SetLength(aValues, LINE_CNT);
    aRet := aRequest.GetValues(aOffsets, aValues);

    if (TGPIOD.RESULT_FAIL = aRet) then
    begin
      WriteLn('Failed to get values');
      Exit;
    end;

    PrintValues(aOffsets, aValues);
  finally
    TGPIOD.LibsUnLoad;
  end;
end.

