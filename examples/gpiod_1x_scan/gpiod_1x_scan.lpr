program gpiod_1x_scan;

uses OGLGPIODWrapper, SysUtils;

const MAX_DEVICES_TO_SCAN = 32;

var
  aChip  : IGPIODChip;
  aLines : IGPIODLineBulk;
  aLine  : IGPIODLine;
  i, j   : integer;
begin
  if TGPIOD.LibsLoadDefault then
  try
    for i := 0 to MAX_DEVICES_TO_SCAN-1 do
    begin
      aChip := TGPIOD.OpenChipByNum(i);
      if not aChip.IsComplete then
      begin
        WriteLn(Format('Open chip num%d failed', [i]));
        Continue;
      end;

      WriteLn(Format('Chip %d - %s; label: %s', [i, aChip.Name, aChip.ChipLabel]));

      aLines := aChip.GetAllLines();
      if aLines.IsComplete then
      begin
        for j := 0 to aLines.Count-1 do
        begin
          aLine := aLines.GetLine(j);
          if aLine.IsComplete then
            WriteLn(Format('  line %d - %s; consumer: %s', [j, aLine.Name, aLine.Consumer]));
        end;
      end;

      WriteLn;
    end;
  finally
    TGPIOD.LibsUnLoad;
  end;
end.

