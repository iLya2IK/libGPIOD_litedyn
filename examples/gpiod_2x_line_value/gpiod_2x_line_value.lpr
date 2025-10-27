program gpiod_2x_line_value;

uses OGLGPIOD2Wrapper, SysUtils;

const CHIP_PATH      = '/dev/gpiochip0';
      LINE_OFFSET    = 5;

// Request a line as input with edge detection.
function RequestLine(const chip_path : String;
                     offset : Cardinal;
                     const consumer : String) : IGPIODLineRequest;
var
  req_cfg  : IGPIODRequestConfig;
  settings : IGPIODLineSettings;
  line_cfg : IGPIODLineConfig;
  chip     : IGPIODChip;
  ret      : TGPIOResult;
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

  ret := line_cfg.AddLineSettings([offset], settings);

  if (TGPIOD.RESULT_FAIL = ret) then
     Exit;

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

procedure PrintValue(offset : Cardinal;
                     aValue : TGPIODValue);
begin
  case aValue of
  gpioValueError    : WriteLn(Format('Error reading value %d', [offset]));
  gpioValueActive   : WriteLn(Format('%d=Active', [offset]));
  gpioValueInactive : WriteLn(Format('%d=Inactive', [offset]));
  end;
end;

var
  aRequest : IGPIODLineRequest;
  aValue   : TGPIODValue;
begin
  if TGPIOD.LibsLoadDefault then
  try
    // Example configuration - customize to suit your situation.
    aRequest := RequestLine(CHIP_PATH,
                            LINE_OFFSET,
  			    'get-line-value');
    if not aRequest.IsComplete then
    begin
      WriteLn('Failed to request line');
      Exit;
    end;

    aValue := aRequest.GetValue(LINE_OFFSET);

    PrintValue(LINE_OFFSET, aValue);
  finally
    TGPIOD.LibsUnLoad;
  end;
end.

