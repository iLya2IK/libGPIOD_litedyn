program gpiod_2x_watch_line_value;

uses OGLGPIOD2Wrapper, SysUtils;

const CHIP_PATH      = '/dev/gpiochip0';
      LINE_OFFSET    = 5;
      EVENT_BUF_SIZE = 1;

// Request a line as input with edge detection.
function RequestInputLine(const chip_path : String;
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
  settings.SetEdgeDetection(gpioEdgeBoth);

  // Assume a button connecting the pin to ground, so pull it up...
  settings.SetBias(gpioBiasPullUp);
  // ... and provide some debounce.
  settings.SetDebouncePeriod(10000);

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

var
  aRequest     : IGPIODLineRequest;
  aEvent       : IGPIODEdgeEvent;
  aEventBuffer : IGPIODEdgeEventBuffer;
  i : Integer;
  aRet : TGPIOResult;
begin
  if TGPIOD.LibsLoadDefault then
  try
    // Example configuration - customize to suit your situation.
    aRequest := RequestInputLine(CHIP_PATH,
                                 LINE_OFFSET,
  			         'watch-line-value');
    if not aRequest.IsComplete then
    begin
      WriteLn('Failed to request line');
      Exit;
    end;

    {
     * A larger buffer is an optimisation for reading bursts of events from
     * the kernel, but that is not necessary in this case, so 1 is fine.
    }
    aEventBuffer := TGPIOD.NewEdgeBuffer(EVENT_BUF_SIZE);
    if not aEventBuffer.IsComplete then
    begin
      WriteLn('failed to create event buffer');
      Exit;
    end;

    while True do
    begin
      // Blocks until at least one event is available.
      aRet := aRequest.ReadEdgeEvents(aEventBuffer, EVENT_BUF_SIZE);
      if (TGPIOD.RESULT_FAIL = aRet) then
      begin
        WriteLn('error reading edge events');
        Exit;
      end;

      for i := 0 to aEventBuffer.Count-1 do
      begin
        aEvent := aEventBuffer.GetEvent(i);
        WriteLn(Format('offset: %d  type: %d  event #%d',
                       [aEvent.LineOffset,
 		        aEvent.EventType,
  		        aEvent.LineSeqno]));
      end;
    end;
  finally
    TGPIOD.LibsUnLoad;
  end;
end.

