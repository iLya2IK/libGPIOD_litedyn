{
 OGLGPIODWrapper:
   Wrapper for GPIOD library v.1.x.x

   Copyright (c) 2025 by Ilya Medvedkov

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
}

unit OGLGPIODWrapper;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, libgpiod1x_dyn;

type
  TGPIODLineDirection = (gpioDirAsIs, gpioDirInput, gpioDirOutput);
  
  TGPIODLineActiveState = (gpioActiveError, gpioActiveHigh, gpioActiveLow);

  TGPIODLineBias = (gpioBiasAsIs, gpioBiasUnknown,
                    gpioBiasDisabled, gpioBiasPullUp,
                    gpioBiasPullDown);
  
  TGPIODRequest = (gpioRequestUnknown, gpioRequestDirAsIs, gpioRequestDirInput,
                   gpioRequestDirOutput, gpioRequestEventFalling,
                   gpioRequestEventRising, gpioRequestEventBoth);
  
  TGPIODRequestFlag = (gpioFlagOpenDrain, gpioFlagOpenSource,
                       gpioFlagActiveLow, gpioFlagBiasDisable,
                       gpioFlagBiasPullDown, gpioFlagBiasPullUp);
  TGPIODRequestFlags = set of TGPIODRequestFlag;

  TGPIODValue = (gpioValueError, gpioValueInactive, gpioValueActive);

  TGPIODEdgeEventType = (gpioEdgeEventUnknown,
                         gpioEdgeEventRising,
                         gpioEdgeEventFalling);

  TGPIODOffests   = Array of Cardinal;
  TGPIODValues    = Array of TGPIODValue;
  TGPIODLineNames = Array of String;

  TGPIOResult     = LongInt;

  { IGPIODLineEdgeEvent }

  IGPIODLineEdgeEvent = interface
  ['{a5a59957-5623-4495-8456-1a8771d06f94}']
  function Ref : Pgpiod_line_event;

  function IsComplete : Boolean;

  function GetTimeStamp : QWord;
  function GetType : TGPIODEdgeEventType;
  end;

  { IGPIODLineEdgeEvents }

  IGPIODLineEdgeEvents = interface
  ['{8ea93277-0630-40af-b050-c4b720932986}']
  function Ref : Pgpiod_line_event;

  procedure Shrink(aNewCount : Integer);

  function GetEvent(index : integer) : IGPIODLineEdgeEvent;
  function Count : Integer;
  end;

  { IGPIODRequestConfig }

  IGPIODRequestConfig = interface
  ['{ecb6127f-a3d9-4c1d-970a-12ab65907850}']
  function Ref : pgpiod_line_request_config;
  function IsComplete : Boolean;

  function GetConsumer : String;
  function GetRequestType : TGPIODRequest;
  function GetFlags : TGPIODRequestFlags;

  procedure SetConsumer(const AValue: String);
  procedure SetFlags(aValue : TGPIODRequestFlags);
  procedure SetRequestType(AValue: TGPIODRequest);

  property Consumer : String read GetConsumer write SetConsumer;
  property RequestType : TGPIODRequest read GetRequestType write SetRequestType;
  property Flags : TGPIODRequestFlags read GetFlags write SetFlags;
  end;

  { IGPIODLine }

  IGPIODLine = interface
  ['{876c40a7-0826-4b08-bb01-df831b5de4e1}']
  function Ref : Pgpiod_line;
  function IsComplete : Boolean;

  procedure Done;
  function Update : TGPIOResult;

  procedure SetValue(aValue : TGPIODValue);
  procedure SetDirectionInput;
  procedure SetDirectionOutput(const aValue : TGPIODValue);
  procedure SetFlags(aValues : TGPIODRequestFlags);
  procedure SetConfig(aDir : TGPIODLineDirection;
                      aFlags : TGPIODRequestFlags;
                      aValue : TGPIODValue);

  function GetValue : TGPIODValue;

  function GetOffset : Cardinal;
  function Name : String;
  function Consumer : String;
  function Direction : TGPIODLineDirection;
  function ActiveState : TGPIODLineActiveState;
  function Bias : TGPIODLineBias;
  function IsUsed : Boolean;
  function IsOpenDrain : Boolean;
  function IsOpenSource : Boolean;
  function NeedsUpdate : Boolean;
  function IsRequested : Boolean;
  function IsFree : Boolean;

  function Request(conf : IGPIODRequestConfig;
                   aDefault : TGPIODValue) : TGPIOResult;
  function RequestInput(const aConsumer : String;
                        aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestOutput(const aConsumer : String;
                         aDefault : TGPIODValue;
                         aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestRisingEdgeEvents(const aConsumer : String;
                                   aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestFallingEdgeEvents(const aConsumer : String;
                                    aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestBothEdgesEvents(const aConsumer : String;
                                  aFlags : TGPIODRequestFlags = []) : TGPIOResult;

  function EventWait(timeout_ns : QWord) : TGPIOResult;
  function EventRead : IGPIODLineEdgeEvent;
  function EventReadMultiply(aCount : Integer) : IGPIODLineEdgeEvents;

  property Value : TGPIODValue read GetValue write SetValue;
  end;

  { IGPIODLineBulk }

  IGPIODLineBulk = interface
  ['{71b2fd22-3337-49ec-9423-fda70e101104}']
  function Ref : Pgpiod_line_bulk;
  function IsComplete : Boolean;

  procedure Done;

  procedure SetValues(const aValues : TGPIODValues);
  procedure SetDirectionInput;
  procedure SetDirectionOutput(const aValues : TGPIODValues);
  procedure SetFlags(aValues : TGPIODRequestFlags);
  procedure SetConfig(aDir : TGPIODLineDirection;
                      aFlags : TGPIODRequestFlags;
                      const aValues : TGPIODValues);

  procedure GetValues(var aValues : TGPIODValues);

  function Count : Integer;
  function GetLine(aIndex : Integer) : IGPIODLine;
  function Request(conf : IGPIODRequestConfig;
                   const aDefaultValues : TGPIODValues) : TGPIOResult;
  function RequestInput(const aConsumer : String;
                        aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestOutput(const aConsumer : String;
                         const aDefaultValues : TGPIODValues;
                         aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestRisingEdgeEvents(const aConsumer : String;
                                   aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestFallingEdgeEvents(const aConsumer : String;
                                    aFlags : TGPIODRequestFlags = []) : TGPIOResult;
  function RequestBothEdgesEvents(const aConsumer : String;
                                  aFlags : TGPIODRequestFlags = []) : TGPIOResult;

  function EventsWait(timeout_ns : QWord) : IGPIODLineBulk;
  end;

  { IGPIODChip }

  IGPIODChip = interface
  ['{606cd5e2-2675-4266-bec8-df84fca898c3}']
  function Ref : Pgpiod_chip;
  function IsComplete : Boolean;

  procedure Open(const aPath : String);
  procedure OpenByName(const aName : String);
  procedure OpenByNum(aNumber : Cardinal);
  procedure OpenByLabel(const aLabel : String);
  procedure OpenLookup(const aDescr : String);
  procedure Done;

  function Name : String;
  function ChipLabel : String;
  function NumOfLines : Cardinal;
  function GetLine(offset : Cardinal) : IGPIODLine;
  function GetLines(const offsets : TGPIODOffests) : IGPIODLineBulk;
  function GetAllLines() : IGPIODLineBulk;
  function FindLine(const aName : String) : IGPIODLine;
  function FindLines(const names : TGPIODLineNames) : IGPIODLineBulk;
  end;

  { TGPIODRefLineEdgeEvent }

  TGPIODRefLineEdgeEvent = class(TInterfacedObject, IGPIODLineEdgeEvent)
  private
    FRef : pgpiod_line_event;
  public
    constructor Create(aRef : pgpiod_line_event);
    destructor Destroy; override;

    function IsComplete : Boolean;
    procedure Done; virtual;

    function Ref : Pgpiod_line_event;

    function GetTimeStamp : QWord;
    function GetType : TGPIODEdgeEventType;
  end;

  { TGPIODUniqLineEdgeEvent }

  TGPIODUniqLineEdgeEvent = class(TGPIODRefLineEdgeEvent)
  public
    constructor CreateReadFromLine(aLine: IGPIODLine);

    procedure Done; override;
  end;

  { TGPIODLineEdgeEvents }

  TGPIODLineEdgeEvents = class(TInterfacedObject, IGPIODLineEdgeEvents)
  private
    FRef : Pgpiod_line_event;
    FCount : integer;
  public
    constructor Create(aCount : Integer);
    destructor Destroy; override;

    function Ref : Pgpiod_line_event;

    procedure Shrink(aNewCount : Integer);

    function GetEvent(index : integer) : IGPIODLineEdgeEvent;
    function Count : Integer;
  end;

  { TGPIODRequestConfig }

  TGPIODRequestConfig = class(TInterfacedObject, IGPIODRequestConfig)
  private
    fRef : gpiod_line_request_config;
  public
    constructor Create;
    constructor CreateParams(const aConsumer : String;
                             aRequestType : TGPIODRequest;
                             aRequestFlags : TGPIODRequestFlags);
    destructor Destroy; override;

    function Ref : pgpiod_line_request_config;
    function IsComplete : Boolean;

    function GetConsumer : String;
    function GetRequestType : TGPIODRequest;
    function GetFlags : TGPIODRequestFlags;

    procedure SetConsumer(const AValue: String);
    procedure SetFlags(aValue : TGPIODRequestFlags);
    procedure SetRequestType(AValue: TGPIODRequest);
  end;

  { TGPIODRefChip }

  TGPIODRefChip = class(TInterfacedObject, IGPIODChip)
  private
    fRef : Pgpiod_chip;
  public
    constructor Create(aRef : Pgpiod_chip);
    destructor Destroy(); override;

    function Ref : Pgpiod_chip;
    function IsComplete : Boolean;

    procedure Open(const aPath : String);
    procedure OpenByName(const aName : String);
    procedure OpenByNum(aNumber : Cardinal);
    procedure OpenByLabel(const aLabel : String);
    procedure OpenLookup(const aDescr : String);
    procedure Done; virtual;

    function Name : String;
    function ChipLabel : String;
    function NumOfLines : Cardinal;
    function GetLine(offset : Cardinal) : IGPIODLine;
    function GetLines(const offsets : TGPIODOffests) : IGPIODLineBulk;
    function GetAllLines() : IGPIODLineBulk;
    function FindLine(const aName : String) : IGPIODLine;
    function FindLines(const names : TGPIODLineNames) : IGPIODLineBulk;
  end;

  { TGPIODUniqChip }

  TGPIODUniqChip = class(TGPIODRefChip)
  public
    constructor CreateOpen(const aPath : String);
    constructor CreateOpenByName(const aName : String);
    constructor CreateOpenByNum(aNumber : Cardinal);
    constructor CreateOpenByLabel(const aLabel : String);
    constructor CreateOpenLookup(const aDescr : String);
    procedure Done; override;
  end;

  { TGPIODRefLine }

  TGPIODRefLine = class(TInterfacedObject, IGPIODLine)
  private
    fRef : Pgpiod_line;
  public
    constructor Create(aRef : Pgpiod_line);
    destructor Destroy; override;

    function Ref : Pgpiod_line;
    function IsComplete : Boolean;

    procedure Done; virtual;
    function Update : TGPIOResult;

    procedure SetValue(aValue : TGPIODValue);
    procedure SetDirectionInput;
    procedure SetDirectionOutput(const aValue : TGPIODValue);
    procedure SetFlags(aValues : TGPIODRequestFlags);
    procedure SetConfig(aDir : TGPIODLineDirection;
                        aFlags : TGPIODRequestFlags;
                        aValue : TGPIODValue);

    function GetValue : TGPIODValue;

    function GetOffset : Cardinal;
    function Name : String;
    function Consumer : String;
    function Direction : TGPIODLineDirection;
    function ActiveState : TGPIODLineActiveState;
    function Bias : TGPIODLineBias;
    function IsUsed : Boolean;
    function IsOpenDrain : Boolean;
    function IsOpenSource : Boolean;
    function NeedsUpdate : Boolean;
    function IsRequested : Boolean;
    function IsFree : Boolean;

    function Request(conf : IGPIODRequestConfig;
                     aDefault : TGPIODValue) : TGPIOResult;
    function RequestInput(const aConsumer : String;
                          aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestOutput(const aConsumer : String;
                           aDefault : TGPIODValue;
                           aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestRisingEdgeEvents(const aConsumer : String;
                                     aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestFallingEdgeEvents(const aConsumer : String;
                                      aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestBothEdgesEvents(const aConsumer : String;
                                    aFlags : TGPIODRequestFlags) : TGPIOResult;

    function EventWait(timeout_ns : QWord) : TGPIOResult;
    function EventRead : IGPIODLineEdgeEvent;
    function EventReadMultiply(aCount : Integer) : IGPIODLineEdgeEvents;
  end;

  TGPIODUniqLine = class(TGPIODRefLine)
  public
    constructor CreateByOffset(aChip: IGPIODChip; aOffset: Cardinal);
    constructor CreateByName(aChip: IGPIODChip; const aName: String);

    procedure Done; override;
  end;

  { TGPIODRefLineBulk }

  TGPIODRefLineBulk = class(TInterfacedObject, IGPIODLineBulk)
  private
    fRef : Pgpiod_line_bulk;
  public
    constructor Create(aRef : Pgpiod_line_bulk);
    destructor Destroy; override;

    function Ref : Pgpiod_line_bulk;
    function IsComplete : Boolean;

    procedure Done; virtual;

    procedure SetValues(const aValues : TGPIODValues);
    procedure SetDirectionInput;
    procedure SetDirectionOutput(const aValues : TGPIODValues);
    procedure SetFlags(aValues : TGPIODRequestFlags);
    procedure SetConfig(aDir : TGPIODLineDirection;
                        aFlags : TGPIODRequestFlags;
                        const aValues : TGPIODValues);

    procedure GetValues(var aValues : TGPIODValues);

    function Count : Integer;
    function GetLine(aIndex : Integer) : IGPIODLine;
    function Request(conf : IGPIODRequestConfig;
                     const aDefaultValues : TGPIODValues) : TGPIOResult;
    function RequestInput(const aConsumer : String;
                          aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestOutput(const aConsumer : String;
                           const aDefaultValues : TGPIODValues;
                           aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestRisingEdgeEvents(const aConsumer : String;
                                     aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestFallingEdgeEvents(const aConsumer : String;
                                      aFlags : TGPIODRequestFlags) : TGPIOResult;
    function RequestBothEdgesEvents(const aConsumer : String;
                                    aFlags : TGPIODRequestFlags) : TGPIOResult;

    function EventsWait(timeout_ns : QWord) : IGPIODLineBulk;
  end;

  { TGPIODRequestedLineBulk }

  TGPIODRequestedLineBulk = class(TGPIODRefLineBulk)
  private
    fInstance : gpiod_line_bulk;
  public
    constructor CreateByOffsets(aChip : IGPIODChip;
                                const offsets : TGPIODOffests);
    constructor CreateByNames(aChip : IGPIODChip;
                              const anames : TGPIODLineNames);
    constructor CreateAll(aChip : IGPIODChip);

    procedure Done; override;
  end;

  { TGPIODEventsLineBulk }

  TGPIODEventsLineBulk = class(TGPIODRefLineBulk)
  private
    fInstance : gpiod_line_bulk;
  public
    constructor CreateEvents(aBulk : IGPIODLineBulk;
                             timeout_ns : QWord);
  end;

  { TGPIOD }

  TGPIOD = class
  public
    class function OpenChip(const aPath : String) : IGPIODChip;
    class function OpenChipByName(const aName : String) : IGPIODChip;
    class function OpenChipByNum(aNumber : Cardinal) : IGPIODChip;
    class function OpenChipByLabel(const aLabel : String) : IGPIODChip;
    class function OpenChipLookup(const aDescr : String) : IGPIODChip;    
    class function RefChip(achip : IGPIODChip) : IGPIODChip;

    class function GetTimeSpec(nSec : Cardinal;
                               nNanoSec : Cardinal) : QWord;

    class function EmptyChip : IGPIODChip;

    class function APIVersionString : String;

    class function LibsLoad(const aGPIODLibs : array of String) : Boolean;
    class function LibsLoadDefault : Boolean;
    class function IsLibsLoaded : Boolean;
    class function LibsUnLoad : Boolean;

    const RESULT_FAIL      = -1;
    const RESULT_OK        = 0;
    const RESULT_TIMEOUT   = 0;
  end;


implementation

const
  GPIOD_SEC_TO_NS = 1000000000;

function GPIORequestToWrapperType(adir : integer) : TGPIODRequest;
begin
  case adir of
  GPIOD_LINE_REQUEST_DIRECTION_AS_IS    : Result := gpioRequestDirAsIs;
  GPIOD_LINE_REQUEST_DIRECTION_INPUT    : Result := gpioRequestDirInput;
  GPIOD_LINE_REQUEST_DIRECTION_OUTPUT   : Result := gpioRequestDirOutput;
  GPIOD_LINE_REQUEST_EVENT_FALLING_EDGE : Result := gpioRequestEventFalling;
  GPIOD_LINE_REQUEST_EVENT_RISING_EDGE  : Result := gpioRequestEventRising;
  GPIOD_LINE_REQUEST_EVENT_BOTH_EDGES   : Result := gpioRequestEventBoth;
  else
  Result := gpioRequestUnknown;
  end;
end;

function WrapperTypeToGPIORequest(adir : TGPIODRequest) : integer;
begin
  case adir of
  gpioRequestDirAsIs      : Result := GPIOD_LINE_REQUEST_DIRECTION_AS_IS;
  gpioRequestDirInput     : Result := GPIOD_LINE_REQUEST_DIRECTION_INPUT;
  gpioRequestDirOutput    : Result := GPIOD_LINE_REQUEST_DIRECTION_OUTPUT;
  gpioRequestEventFalling : Result := GPIOD_LINE_REQUEST_EVENT_FALLING_EDGE;
  gpioRequestEventRising  : Result := GPIOD_LINE_REQUEST_EVENT_RISING_EDGE;
  gpioRequestEventBoth    : Result := GPIOD_LINE_REQUEST_EVENT_BOTH_EDGES;  
  else
  Result := 0;
  end;
end;

function GPIOActiveStateToWrapperType(adir : integer) : TGPIODLineActiveState;
begin
  case adir of  
  GPIOD_LINE_ACTIVE_STATE_HIGH : Result := gpioActiveHigh;
  GPIOD_LINE_ACTIVE_STATE_LOW  : Result := gpioActiveLow;
  else
  Result := gpioActiveError;
  end;
end;

function WrapperTypeToGPIOActiveState(adir : TGPIODLineActiveState) : integer;
begin
  case adir of  
  gpioActiveHigh  : Result := GPIOD_LINE_ACTIVE_STATE_HIGH;
  gpioActiveLow   : Result := GPIOD_LINE_ACTIVE_STATE_LOW;
  else
  Result := 0;
  end;
end;

function GPIOValueToWrapperType(adir : integer) : TGPIODValue;
begin
  case adir of  
  0 : Result := gpioValueInactive;
  1 : Result := gpioValueActive;
  else
  Result := gpioValueError;
  end;
end;

function WrapperTypeToGPIOValue(adir : TGPIODValue) : integer;
begin
  case adir of
  gpioValueError    : Result := -1;
  gpioValueInactive : Result := 0;
  gpioValueActive   : Result := 1;
  end;
end;

function GPIODirToWrapperType(adir : integer) : TGPIODLineDirection;
begin
  case adir of  
  GPIOD_LINE_DIRECTION_INPUT  : Result := gpioDirInput;
  GPIOD_LINE_DIRECTION_OUTPUT : Result := gpioDirOutput;
  else
  Result := gpioDirAsIs;
  end;
end;

function WrapperTypeToGPIODir(adir : TGPIODLineDirection) : integer;
begin
  case adir of  
  gpioDirInput  : Result := GPIOD_LINE_DIRECTION_INPUT;
  gpioDirOutput : Result := GPIOD_LINE_DIRECTION_OUTPUT;
  else
  Result := 0;
  end;
end;

function GPIOBiasToWrapperType(adir : integer) : TGPIODLineBias;
begin
  case adir of
  GPIOD_LINE_BIAS_AS_IS     : Result := gpioBiasAsIs;  
  GPIOD_LINE_BIAS_DISABLE   : Result := gpioBiasDisabled;
  GPIOD_LINE_BIAS_PULL_UP   : Result := gpioBiasPullUp;
  GPIOD_LINE_BIAS_PULL_DOWN : Result := gpioBiasPullDown;
  else
  Result := gpioBiasUnknown;
  end;
end;

function WrapperTypeToGPIOBias(adir : TGPIODLineBias) : integer;
begin
  case adir of
  gpioBiasAsIs     : Result := GPIOD_LINE_BIAS_AS_IS;  
  gpioBiasDisabled : Result := GPIOD_LINE_BIAS_DISABLE;
  gpioBiasPullUp   : Result := GPIOD_LINE_BIAS_PULL_UP;
  gpioBiasPullDown : Result := GPIOD_LINE_BIAS_PULL_DOWN;
  else
  Result := 0;  
  end;
end;

function GPIOEdgeEventToWrapperType(adir : integer) : TGPIODEdgeEventType;
begin
  case adir of
  GPIOD_LINE_EVENT_RISING_EDGE  : Result := gpioEdgeEventRising;
  GPIOD_LINE_EVENT_FALLING_EDGE : Result := gpioEdgeEventFalling;
  else
  Result := gpioEdgeEventUnknown;
  end;
end;

function WrapperTypeToGPIOEdgeEvent(adir : TGPIODEdgeEventType) : integer;
begin
  case adir of
  gpioEdgeEventRising  : Result := GPIOD_LINE_EVENT_RISING_EDGE;
  gpioEdgeEventFalling : Result := GPIOD_LINE_EVENT_FALLING_EDGE;
  else
  Result := 0;
  end;
end;

function GPIOFlagsToWrapperType(avalue : integer) : TGPIODRequestFlags;
begin
  Result := [];
  
  if ((avalue and GPIOD_LINE_REQUEST_FLAG_OPEN_DRAIN) =
              GPIOD_LINE_REQUEST_FLAG_OPEN_DRAIN) then
    Result := Result + [gpioFlagOpenDrain];
    
  if ((avalue and GPIOD_LINE_REQUEST_FLAG_OPEN_SOURCE) =
              GPIOD_LINE_REQUEST_FLAG_OPEN_SOURCE) then
    Result := Result + [gpioFlagOpenSource];

  if ((avalue and GPIOD_LINE_REQUEST_FLAG_ACTIVE_LOW) =
              GPIOD_LINE_REQUEST_FLAG_ACTIVE_LOW) then
    Result := Result + [gpioFlagActiveLow];

  if ((avalue and GPIOD_LINE_REQUEST_FLAG_BIAS_DISABLE) =
              GPIOD_LINE_REQUEST_FLAG_BIAS_DISABLE) then
    Result := Result + [gpioFlagBiasDisable];

  if ((avalue and GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_DOWN) =
              GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_DOWN) then
    Result := Result + [gpioFlagBiasPullDown];

  if ((avalue and GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_UP) =
              GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_UP) then
    Result := Result + [gpioFlagBiasPullUp];   
end;

function WrapperTypeToGPIOFlags(avalue : TGPIODRequestFlags) : integer;
begin
  Result := 0;
  
  if (gpioFlagOpenDrain in avalue) then
    Result := GPIOD_LINE_REQUEST_FLAG_OPEN_DRAIN;
  if (gpioFlagOpenSource in avalue) then
    Result := Result or GPIOD_LINE_REQUEST_FLAG_OPEN_SOURCE;  
  if (gpioFlagActiveLow in avalue) then
    Result := Result or GPIOD_LINE_REQUEST_FLAG_ACTIVE_LOW;    
  if (gpioFlagBiasDisable in avalue) then
    Result := Result or GPIOD_LINE_REQUEST_FLAG_BIAS_DISABLE;        
  if (gpioFlagBiasPullDown in avalue) then
    Result := Result or GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_DOWN;
  if (gpioFlagBiasPullUp in avalue) then
    Result := Result or GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_UP;        
end;

{ TGPIODRefLineEdgeEvent }

constructor TGPIODRefLineEdgeEvent.Create(aRef : pgpiod_line_event);
begin
  fRef := aRef;
end;

destructor TGPIODRefLineEdgeEvent.Destroy;
begin
  Done;

  inherited Destroy;
end;

function TGPIODRefLineEdgeEvent.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefLineEdgeEvent.Done;
begin
  fRef := nil;
end;

function TGPIODRefLineEdgeEvent.Ref : Pgpiod_line_event;
begin
  Result := fRef;
end;

function TGPIODRefLineEdgeEvent.GetTimeStamp : QWord;
begin
  if Assigned(fRef) then
    Result := QWord(fRef^.ts.tv_sec) * GPIOD_SEC_TO_NS +
              QWord(fRef^.ts.tv_nsec)
  else
    Result := 0;
end;

function TGPIODRefLineEdgeEvent.GetType : TGPIODEdgeEventType;
begin
  if Assigned(fRef) then
    Result := GPIOEdgeEventToWrapperType(fRef^.event_type)
  else
    Result := gpioEdgeEventUnknown;
end;

{ TGPIODUniqLineEdgeEvent }

constructor TGPIODUniqLineEdgeEvent.CreateReadFromLine(aLine : IGPIODLine);
begin
  inherited Create(pgpiod_line_event(GetMem(Sizeof(gpiod_line_event))));

  if IsComplete and Assigned(aLine) and aLine.IsComplete then
  begin
    gpiod_line_event_read(aLine.Ref, fRef);
  end;
end;

procedure TGPIODUniqLineEdgeEvent.Done;
begin
  if Assigned(fRef) then
    FreeMem(fRef);

  inherited Done;
end;

{ TGPIODLineEdgeEvents }

constructor TGPIODLineEdgeEvents.Create(aCount : Integer);
begin
  if aCount > 0 then
    fRef := pgpiod_line_event(GetMem(aCount * Sizeof(gpiod_line_event)))
  else
    fRef := nil;
  if not Assigned(fRef) then
    FCount := 0
  else
    FCount := aCount;
end;

destructor TGPIODLineEdgeEvents.Destroy;
begin
  if Assigned(fRef) then
    FreeMemAndNil(fRef);

  inherited Destroy;
end;

function TGPIODLineEdgeEvents.Ref : Pgpiod_line_event;
begin
  Result := fRef;
end;

procedure TGPIODLineEdgeEvents.Shrink(aNewCount: Integer);
begin
  if FCount > aNewCount then
  begin
    if aNewCount > 0 then
      FCount := aNewCount
    else
      FCount := 0;
  end;
end;

function TGPIODLineEdgeEvents.GetEvent(index : integer) : IGPIODLineEdgeEvent;
begin
  if Assigned(fRef) and (index >= 0) and (index < FCount) then
  begin
    Result := TGPIODRefLineEdgeEvent.Create(@(fRef[index]))
  end else
    Result := TGPIODRefLineEdgeEvent.Create(nil);
end;

function TGPIODLineEdgeEvents.Count : Integer;
begin
  Result := FCount;
end;

{ TGPIODRequestConfig }

constructor TGPIODRequestConfig.Create;
begin
  fRef.consumer := nil;
  fRef.flags := 0;
  fRef.request_type := 0;
end;

constructor TGPIODRequestConfig.CreateParams(const aConsumer : String;
  aRequestType : TGPIODRequest; aRequestFlags : TGPIODRequestFlags);
begin
  SetConsumer(aConsumer);
  if Assigned(fRef.consumer) then
  begin
    SetRequestType(aRequestType);
    SetFlags(aRequestFlags);
  end;
end;

destructor TGPIODRequestConfig.Destroy;
begin
  if Assigned(fRef.consumer) then
    StrDispose(fRef.consumer);
  inherited Destroy;
end;

function TGPIODRequestConfig.Ref : pgpiod_line_request_config;
begin
  Result := @fRef;
end;

function TGPIODRequestConfig.IsComplete : Boolean;
begin
  Result := Assigned(fRef.consumer) and (fRef.request_type > 0);
end;

function TGPIODRequestConfig.GetConsumer : String;
begin
  Result := StrPas(fRef.consumer);
end;

function TGPIODRequestConfig.GetRequestType : TGPIODRequest;
begin
  Result := GPIORequestToWrapperType(fRef.request_type);
end;

function TGPIODRequestConfig.GetFlags : TGPIODRequestFlags;
begin
  Result := GPIOFlagsToWrapperType(fRef.flags);
end;

procedure TGPIODRequestConfig.SetConsumer(const AValue : String);
begin
  if Assigned(fRef.consumer) then
  begin
    StrDispose(fRef.consumer);
  end;
  fRef.consumer := StrAlloc(Length(AValue) + 1);
  if Assigned(fRef.consumer) then
  begin
    StrCopy(fRef.consumer, PAnsiChar(AValue));
  end;
end;

procedure TGPIODRequestConfig.SetFlags(aValue : TGPIODRequestFlags);
begin
  fRef.flags := WrapperTypeToGPIOFlags(AValue);
end;

procedure TGPIODRequestConfig.SetRequestType(AValue : TGPIODRequest);
begin
  fRef.request_type := WrapperTypeToGPIORequest(AValue);
end;

{ TGPIODRefChip }

constructor TGPIODRefChip.Create(aRef : Pgpiod_chip);
begin
  fRef := aRef;
end;

destructor TGPIODRefChip.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefChip.Ref : Pgpiod_chip;
begin
  Result := fRef;
end;

function TGPIODRefChip.IsComplete : Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefChip.Open(const aPath : String);
begin
  Done;
  fRef := gpiod_chip_open(PAnsiChar(aPath));
end;

procedure TGPIODRefChip.OpenByName(const aName : String);
begin
  Done;
  fRef := gpiod_chip_open_by_name(PAnsiChar(aName));
end;

procedure TGPIODRefChip.OpenByNum(aNumber : Cardinal);
begin
  Done;
  fRef := gpiod_chip_open_by_number(aNumber);
end;

procedure TGPIODRefChip.OpenByLabel(const aLabel : String);
begin
  Done;
  fRef := gpiod_chip_open_by_name(PAnsiChar(aLabel));
end;

procedure TGPIODRefChip.OpenLookup(const aDescr : String);
begin
  Done;
  fRef := gpiod_chip_open_lookup(PAnsiChar(aDescr));
end;

procedure TGPIODRefChip.Done;
begin
  fRef := nil;
end;

function TGPIODRefChip.Name: String;
begin
  if Assigned(fRef) then
    Result := StrPas(gpiod_chip_name(fRef))
  else
    Result := '';
end;

function TGPIODRefChip.ChipLabel: String;
begin
  if Assigned(fRef) then
    Result := StrPas(gpiod_chip_label(fRef))
  else
    Result := '';
end;

function TGPIODRefChip.NumOfLines : Cardinal;
begin
  if Assigned(fRef) then
    Result := gpiod_chip_num_lines(fRef)
  else
    Result := 0;
end;

function TGPIODRefChip.GetLine(offset : Cardinal) : IGPIODLine;
begin
  if Assigned(fRef) then
    Result := TGPIODUniqLine.CreateByOffset(Self, offset)
  else
    Result := TGPIODRefLine.Create(nil);
end;

function TGPIODRefChip.GetLines(const offsets : TGPIODOffests) : IGPIODLineBulk;
begin
  if Assigned(fRef) then
    Result := TGPIODRequestedLineBulk.CreateByOffsets(Self, offsets)
  else
    Result := TGPIODRefLineBulk.Create(nil);
end;

function TGPIODRefChip.GetAllLines() : IGPIODLineBulk;
begin
  if Assigned(fRef) then
    Result := TGPIODRequestedLineBulk.CreateAll(Self)
  else
    Result := TGPIODRefLineBulk.Create(nil);
end;

function TGPIODRefChip.FindLine(const aName : String) : IGPIODLine;
begin
  if Assigned(fRef) then
    Result := TGPIODUniqLine.CreateByName(Self, aName)
  else
    Result := TGPIODRefLine.Create(nil);
end;

function TGPIODRefChip.FindLines(const names : TGPIODLineNames
  ) : IGPIODLineBulk;
begin
  if Assigned(fRef) then
    Result := TGPIODRequestedLineBulk.CreateByNames(Self, names)
  else
    Result := TGPIODRefLineBulk.Create(nil);
end;

{ TGPIODUniqChip }

constructor TGPIODUniqChip.CreateOpen(const aPath : String);
begin
  fRef := nil;
  Open(aPath);
end;

constructor TGPIODUniqChip.CreateOpenByName(const aName : String);
begin
  fRef := nil;
  OpenByName(aName);
end;

constructor TGPIODUniqChip.CreateOpenByNum(aNumber : Cardinal);
begin
  fRef := nil;
  OpenByNum(aNumber);
end;

constructor TGPIODUniqChip.CreateOpenByLabel(const aLabel : String);
begin
  fRef := nil;
  OpenByLabel(aLabel);
end;

constructor TGPIODUniqChip.CreateOpenLookup(const aDescr : String);
begin
  fRef := nil;
  OpenLookup(aDescr);
end;

procedure TGPIODUniqChip.Done;
begin
  if Assigned(fRef) then
    gpiod_chip_close(fRef);
  inherited Done;
end;

{ TGPIODRefLine }

constructor TGPIODRefLine.Create(aRef: Pgpiod_line);
begin
  fRef := aRef;
end;

destructor TGPIODRefLine.Destroy;
begin
  Done;
  inherited Destroy;
end;

function TGPIODRefLine.Ref: Pgpiod_line;
begin
  Result := fRef;
end;

function TGPIODRefLine.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefLine.Done;
begin
  fRef := nil;
end;

function TGPIODRefLine.Update : TGPIOResult;
begin
  if IsComplete then
  begin
    Result := gpiod_line_update(fRef);
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

procedure TGPIODRefLine.SetValue(aValue: TGPIODValue);
begin
  if IsComplete then
  begin
    gpiod_line_set_value(fRef, WrapperTypeToGPIOValue(aValue));
  end;
end;

procedure TGPIODRefLine.SetDirectionInput;
begin
  if IsComplete then
  begin
    gpiod_line_set_direction_input(fRef);
  end;
end;

procedure TGPIODRefLine.SetDirectionOutput(const aValue: TGPIODValue);
begin
  if IsComplete then
  begin
    gpiod_line_set_direction_output(fRef, WrapperTypeToGPIOValue(aValue));
  end;
end;

procedure TGPIODRefLine.SetFlags(aValues: TGPIODRequestFlags);
begin
  if IsComplete then
  begin
    gpiod_line_set_flags(fRef, WrapperTypeToGPIOFlags(aValues));
  end;
end;

procedure TGPIODRefLine.SetConfig(aDir: TGPIODLineDirection;
  aFlags: TGPIODRequestFlags; aValue: TGPIODValue);
begin
  if IsComplete then
  begin
    gpiod_line_set_config(fRef,
                          WrapperTypeToGPIODir(aDir),
                          WrapperTypeToGPIOFlags(aFlags),
                          WrapperTypeToGPIOValue(aValue));
  end;
end;

function TGPIODRefLine.GetValue: TGPIODValue;
begin
  if IsComplete then
  begin
    Result := GPIOValueToWrapperType(gpiod_line_get_value(fRef));
  end else
    Result := gpioValueError;
end;

function TGPIODRefLine.GetOffset: Cardinal;
begin
  if IsComplete then
  begin
    Result := gpiod_line_offset(fRef);
  end else
    Result := 0;
end;

function TGPIODRefLine.Name: String;
begin
  if IsComplete then
  begin
    Result := StrPas(gpiod_line_name(fRef));
  end else
    Result := '';
end;

function TGPIODRefLine.Consumer: String;
begin
  if IsComplete then
  begin
    Result := StrPas(gpiod_line_consumer(fRef));
  end else
    Result := '';
end;

function TGPIODRefLine.Direction: TGPIODLineDirection;
begin
  if IsComplete then
  begin
    Result := GPIODirToWrapperType(gpiod_line_direction(fRef));
  end else
    Result := gpioDirAsIs;
end;

function TGPIODRefLine.ActiveState: TGPIODLineActiveState;
begin
  if IsComplete then
  begin
    Result := GPIOActiveStateToWrapperType(gpiod_line_active_state(fRef));
  end else
    Result := gpioActiveError;
end;

function TGPIODRefLine.Bias: TGPIODLineBias;
begin
  if IsComplete then
  begin
    Result := GPIOBiasToWrapperType(gpiod_line_bias(fRef));
  end else
    Result := gpioBiasUnknown;
end;

function TGPIODRefLine.IsUsed: Boolean;
begin
  if IsComplete then
  begin
    Result := gpiod_line_is_used(fRef);
  end else
    Result := false;
end;

function TGPIODRefLine.IsOpenDrain: Boolean;
begin
  if IsComplete then
  begin
    Result := gpiod_line_is_open_drain(fRef);
  end else
    Result := false;
end;

function TGPIODRefLine.IsOpenSource: Boolean;
begin
  if IsComplete then
  begin
    Result := gpiod_line_is_open_source(fRef);
  end else
    Result := false;
end;

function TGPIODRefLine.NeedsUpdate: Boolean;
begin
  if IsComplete then
  begin
    // Depricated
    Result := false;
  end else
    Result := false;
end;

function TGPIODRefLine.IsRequested: Boolean;
begin
  if IsComplete then
  begin
    Result := gpiod_line_is_requested(fRef);
  end else
    Result := false;
end;

function TGPIODRefLine.IsFree: Boolean;
begin
  if IsComplete then
  begin
    Result := gpiod_line_is_free(fRef);
  end else
    Result := false;
end;

function TGPIODRefLine.Request(conf: IGPIODRequestConfig; aDefault: TGPIODValue
  ): TGPIOResult;
begin
  if IsComplete and Assigned(conf) and conf.IsComplete then
  begin
    Result := gpiod_line_request(fRef, conf.Ref, WrapperTypeToGPIOValue(aDefault));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLine.RequestInput(const aConsumer: String;
  aFlags: TGPIODRequestFlags): TGPIOResult;
begin
  if IsComplete then
  begin
    if (aFlags = []) then
      Result := gpiod_line_request_input(fRef, PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_input_flags(fRef, PAnsiChar(aConsumer),
                                               WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLine.RequestOutput(const aConsumer: String;
  aDefault: TGPIODValue; aFlags: TGPIODRequestFlags): TGPIOResult;
begin
  if IsComplete then
  begin
    if (aFlags = []) then
      Result := gpiod_line_request_output(fRef, PAnsiChar(aConsumer),
                                          WrapperTypeToGPIOValue(aDefault))
    else
      Result := gpiod_line_request_output_flags(fRef, PAnsiChar(aConsumer),
                                                WrapperTypeToGPIOFlags(aFlags),
                                                WrapperTypeToGPIOValue(aDefault));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLine.RequestRisingEdgeEvents(const aConsumer: String;
  aFlags: TGPIODRequestFlags): TGPIOResult;
begin
  if IsComplete then
  begin
    if (aFlags = []) then
      Result := gpiod_line_request_rising_edge_events(fRef, PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_rising_edge_events_flags(fRef, PAnsiChar(aConsumer),
                                                            WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLine.RequestFallingEdgeEvents(const aConsumer: String;
  aFlags: TGPIODRequestFlags): TGPIOResult;
begin
  if IsComplete then
  begin
    if (aFlags = []) then
      Result := gpiod_line_request_falling_edge_events(fRef, PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_falling_edge_events_flags(fRef, PAnsiChar(aConsumer),
                                                             WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLine.RequestBothEdgesEvents(const aConsumer: String;
  aFlags: TGPIODRequestFlags): TGPIOResult;
begin
  if IsComplete then
  begin
    if (aFlags = []) then
      Result := gpiod_line_request_both_edges_events(fRef, PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_both_edges_events_flags(fRef, PAnsiChar(aConsumer),
                                                           WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLine.EventWait(timeout_ns: QWord): TGPIOResult;
var
  times : timespec;
begin
  if (IsComplete) then
  begin
    times.tv_nsec := timeout_ns mod GPIOD_SEC_TO_NS;
    times.tv_sec := timeout_ns div GPIOD_SEC_TO_NS;

    Result := gpiod_line_event_wait(fRef, @times);
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLine.EventRead: IGPIODLineEdgeEvent;
begin
  if (IsComplete) then
  begin
    Result := TGPIODUniqLineEdgeEvent.CreateReadFromLine(Self);
  end else
    Result := TGPIODRefLineEdgeEvent.Create(nil);
end;

function TGPIODRefLine.EventReadMultiply(aCount: Integer): IGPIODLineEdgeEvents;
var
  cnt : integer;
begin
  if (IsComplete) then
  begin
    Result := TGPIODLineEdgeEvents.Create(aCount);

    cnt := gpiod_line_event_read_multiple(fRef, Result.Ref, aCount);
    Result.Shrink(cnt);
  end else
    Result := TGPIODLineEdgeEvents.Create(0);
end;

{ TGPIODUniqLine }

constructor TGPIODUniqLine.CreateByOffset(aChip : IGPIODChip; aOffset: Cardinal);
var
  aRef : pgpiod_line;
begin
  if aChip.IsComplete then
  begin
    aRef := gpiod_chip_get_line(aChip.Ref, aOffset);
  end else
  begin
    aRef := nil;
  end;

  inherited Create(aRef);
end;

constructor TGPIODUniqLine.CreateByName(aChip : IGPIODChip; const aName: String);
var
  aRef : pgpiod_line;
begin
  if aChip.IsComplete then
  begin
    aRef := gpiod_chip_find_line(aChip.Ref, PAnsiChar(aName));
  end else
  begin
    aRef := nil;
  end;

  inherited Create(aRef);
end;

procedure TGPIODUniqLine.Done;
begin
  inherited Done;
end;

{ TGPIODRefLineBulk }

constructor TGPIODRefLineBulk.Create(aRef : Pgpiod_line_bulk);
begin
  fRef := aRef;
end;

destructor TGPIODRefLineBulk.Destroy;
begin
  Done;
  inherited Destroy;
end;

function TGPIODRefLineBulk.Ref : Pgpiod_line_bulk;
begin
  Result := fRef;
end;

function TGPIODRefLineBulk.IsComplete : Boolean;
begin
  Result := Assigned(fRef);
  if Result then
    Result := fRef^.num_lines > 0;
end;

procedure TGPIODRefLineBulk.Done;
begin
  fRef := nil;
end;

procedure TGPIODRefLineBulk.SetValues(const aValues : TGPIODValues);
var
  arr : Array of integer;
  i, cnt : integer;
begin
  if IsComplete then
  begin
    cnt := Length(aValues);
    if cnt >= Count then
    begin
      SetLength(arr, cnt);
      for i := 0 to cnt-1 do
      begin
        arr[i] := WrapperTypeToGPIOValue(aValues[i]);
      end;

      gpiod_line_set_value_bulk(fRef, @(arr[0]));
    end;
  end;
end;

procedure TGPIODRefLineBulk.SetDirectionInput;
begin
  if IsComplete then
  begin
    gpiod_line_set_direction_input_bulk(fRef);
  end;
end;

procedure TGPIODRefLineBulk.SetDirectionOutput(const aValues : TGPIODValues);
var
  arr : Array of integer;
  i, cnt : integer;
begin
  if IsComplete then
  begin
    cnt := Length(aValues);
    if cnt >= Count then
    begin
      SetLength(arr, cnt);
      for i := 0 to cnt-1 do
      begin
        arr[i] := WrapperTypeToGPIOValue(aValues[i]);
      end;
    end;

    gpiod_line_set_direction_output_bulk(fRef, @(arr[0]));
  end;
end;

procedure TGPIODRefLineBulk.SetFlags(aValues : TGPIODRequestFlags);
begin
  if IsComplete then
  begin
    gpiod_line_set_flags_bulk(fRef, WrapperTypeToGPIOFlags(aValues));
  end;
end;

procedure TGPIODRefLineBulk.SetConfig(aDir : TGPIODLineDirection;
  aFlags : TGPIODRequestFlags; const aValues : TGPIODValues);
var
  arr : Array of integer;
  i, cnt : integer;
begin
  if IsComplete then
  begin
    cnt := Length(aValues);
    if cnt >= Count then
    begin
      SetLength(arr, cnt);
      for i := 0 to cnt-1 do
      begin
        arr[i] := WrapperTypeToGPIOValue(aValues[i]);
      end;

      gpiod_line_set_config_bulk(fRef,
                                 WrapperTypeToGPIODir(aDir),
                                 WrapperTypeToGPIOFlags(aFlags),
                                 @(arr[0]));
    end;
  end;
end;

procedure TGPIODRefLineBulk.GetValues(var aValues : TGPIODValues);
var
  arr : Array of integer;
  i, cnt : integer;
begin
  if IsComplete then
  begin
    cnt := Length(aValues);
    if cnt >= Count then
    begin
      SetLength(arr, cnt);

      gpiod_line_get_value_bulk(fRef,
                                @(arr[0]));

      for i := 0 to cnt-1 do
      begin
        aValues[i] := GPIOValueToWrapperType(arr[i]);
      end;
    end;
  end;
end;

function TGPIODRefLineBulk.Count : Integer;
begin
  if IsComplete then
  begin
    Result := fRef^.num_lines;
  end else
    Result := 0;
end;

function TGPIODRefLineBulk.GetLine(aIndex : Integer) : IGPIODLine;
begin
  if IsComplete then
  begin
    if (aIndex >= 0) and (aIndex < Count) then
    begin
      Result := TGPIODRefLine.Create(fRef^.lines[aIndex]);
    end else
      Result := TGPIODRefLine.Create(nil);
  end else
      Result := TGPIODRefLine.Create(nil);
end;

function TGPIODRefLineBulk.Request(conf : IGPIODRequestConfig;
  const aDefaultValues : TGPIODValues) : TGPIOResult;
var
  arr : Array of integer;
  i, cnt : integer;
  arrptr : pinteger;
begin
  if IsComplete then
  begin
    cnt := Length(aDefaultValues);
    if (cnt >= Count) or (conf.RequestType <> gpioRequestDirOutput) then
    begin
      if cnt > 0 then
      begin
        SetLength(arr, cnt);
        for i := 0 to cnt-1 do
        begin
          arr[i] := WrapperTypeToGPIOValue(aDefaultValues[i]);
        end;
        arrptr := @(arr[0]);
      end else
        arrptr := nil;

      Result := gpiod_line_request_bulk(fRef,
                                        conf.Ref,
                                        arrptr);
    end else
      Result := TGPIOD.RESULT_FAIL;
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLineBulk.RequestInput(const aConsumer : String;
  aFlags : TGPIODRequestFlags) : TGPIOResult;
begin
  if IsComplete then
  begin
    if aFlags = [] then
      Result := gpiod_line_request_bulk_input(fRef,
                                              PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_bulk_input_flags(fRef,
                                           PAnsiChar(aConsumer),
                                           WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLineBulk.RequestOutput(const aConsumer : String;
  const aDefaultValues : TGPIODValues; aFlags : TGPIODRequestFlags
  ) : TGPIOResult;
var
  arr : Array of integer;
  i, cnt : integer;
begin
  if IsComplete then
  begin
    cnt := Length(aDefaultValues);
    if cnt >= Count then
    begin
      SetLength(arr, cnt);
      for i := 0 to cnt-1 do
      begin
        arr[i] := WrapperTypeToGPIOValue(aDefaultValues[i]);
      end;

      if aFlags = [] then
        Result := gpiod_line_request_bulk_output(fRef, PAnsiChar(aConsumer), @(arr[0]))
      else
        Result := gpiod_line_request_bulk_output_flags(fRef,
                                             PAnsiChar(aConsumer),
                                             WrapperTypeToGPIOFlags(aFlags),
                                             @(arr[0]));
    end else
      Result := TGPIOD.RESULT_FAIL;
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLineBulk.RequestRisingEdgeEvents(const aConsumer : String;
  aFlags : TGPIODRequestFlags) : TGPIOResult;
begin
  if IsComplete then
  begin
    if aFlags = [] then
      Result := gpiod_line_request_bulk_rising_edge_events(fRef,
                                                           PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_bulk_rising_edge_events_flags(fRef,
                                           PAnsiChar(aConsumer),
                                           WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLineBulk.RequestFallingEdgeEvents(const aConsumer : String;
  aFlags : TGPIODRequestFlags) : TGPIOResult;
begin
  if IsComplete then
  begin
    if aFlags = [] then
      Result := gpiod_line_request_bulk_falling_edge_events(fRef, PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_bulk_falling_edge_events_flags(fRef,
                                           PAnsiChar(aConsumer),
                                           WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLineBulk.RequestBothEdgesEvents(const aConsumer : String;
  aFlags : TGPIODRequestFlags) : TGPIOResult;
begin
  if IsComplete then
  begin
    if aFlags = [] then
      Result := gpiod_line_request_bulk_both_edges_events(fRef, PAnsiChar(aConsumer))
    else
      Result := gpiod_line_request_bulk_both_edges_events_flags(fRef,
                                           PAnsiChar(aConsumer),
                                           WrapperTypeToGPIOFlags(aFlags));
  end else
    Result := TGPIOD.RESULT_FAIL;
end;

function TGPIODRefLineBulk.EventsWait(timeout_ns : QWord) : IGPIODLineBulk;
begin
  if IsComplete then
  begin
    Result := TGPIODEventsLineBulk.CreateEvents(Self, timeout_ns);
  end else
    Result := TGPIODRefLineBulk.Create(nil);
end;

{ TGPIODRequestedLineBulk }

constructor TGPIODRequestedLineBulk.CreateByOffsets(aChip : IGPIODChip;
  const offsets : TGPIODOffests);
var
  cnt : Integer;
  aRef : pgpiod_line_bulk;
begin
  fInstance.num_lines := 0;
  cnt := Length(offsets);

  if (cnt > 0) and
     (cnt <= GPIOD_LINE_BULK_MAX_LINES) and
     aChip.IsComplete then
  begin
    if gpiod_chip_get_lines(aChip.Ref,
                            @(offsets[0]),
                            cnt,
                            @fInstance) = GPIOD_OK then
    begin
      aRef := @fInstance;
    end else
      aRef := nil;
  end else
  begin
    aRef := nil;
  end;

  inherited Create(aRef);
end;

constructor TGPIODRequestedLineBulk.CreateByNames(aChip : IGPIODChip;
  const anames : TGPIODLineNames);
var
  cnt, i : Integer;
  aRef : pgpiod_line_bulk;
  arr : Array of PAnsiChar;
begin
  fInstance.num_lines := 0;
  cnt := Length(anames);

  if (cnt > 0) and
     (cnt <= GPIOD_LINE_BULK_MAX_LINES) and
     aChip.IsComplete then
  begin
    SetLength(arr, cnt + 1);
    for i := 0 to cnt-1 do
    begin
      arr[i] := PAnsiChar(anames[i]);
    end;
    arr[cnt] := nil;

    if gpiod_chip_find_lines(aChip.Ref,
                             @(arr[0]),
                             @fInstance) = GPIOD_OK then
    begin
      aRef := @fInstance;
    end else
      aRef := nil;
  end else
  begin
    aRef := nil;
  end;

  inherited Create(aRef);
end;

constructor TGPIODRequestedLineBulk.CreateAll(aChip : IGPIODChip);
var
  aRef : pgpiod_line_bulk;
begin
  fInstance.num_lines := 0;

  if aChip.IsComplete then
  begin
    if gpiod_chip_get_all_lines(aChip.Ref,
                                @fInstance) = GPIOD_OK then
    begin
      aRef := @fInstance;
    end else
      aRef := nil;
  end else
  begin
    aRef := nil;
  end;

  inherited Create(aRef);
end;

procedure TGPIODRequestedLineBulk.Done;
begin
  if Assigned(fRef) then
  begin
    gpiod_line_release_bulk(fRef);
  end;
  inherited Done;
end;

{ TGPIODEventsLineBulk }

constructor TGPIODEventsLineBulk.CreateEvents(aBulk : IGPIODLineBulk;
  timeout_ns : QWord);
var
  times : timespec;
  res : integer;
begin
  fInstance.num_lines := 0;
  if (aBulk.IsComplete) then
  begin
    times.tv_nsec := timeout_ns mod GPIOD_SEC_TO_NS;
    times.tv_sec := timeout_ns div GPIOD_SEC_TO_NS;

    res := gpiod_line_event_wait_bulk(aBulk.Ref,
                                      @times,
                                      @fInstance);
    if (res = GPIOD_ERROR) then
      fInstance.num_lines := 0;
  end;
  inherited Create(@fInstance);
end;

{ TGPIOD }

class function TGPIOD.OpenChip(const aPath : String) : IGPIODChip;
begin
  Result := TGPIODUniqChip.CreateOpen(aPath);
end;

class function TGPIOD.OpenChipByName(const aName : String) : IGPIODChip;
begin
  Result := TGPIODUniqChip.CreateOpenByName(aName);
end;

class function TGPIOD.OpenChipByNum(aNumber : Cardinal) : IGPIODChip;
begin
  Result := TGPIODUniqChip.CreateOpenByNum(aNumber);
end;

class function TGPIOD.OpenChipByLabel(const aLabel : String) : IGPIODChip;
begin
  Result := TGPIODUniqChip.CreateOpenByLabel(aLabel);
end;

class function TGPIOD.OpenChipLookup(const aDescr : String) : IGPIODChip;
begin
  Result := TGPIODUniqChip.CreateOpenLookup(aDescr);
end;

class function TGPIOD.RefChip(achip : IGPIODChip) : IGPIODChip;
begin
  Result := TGPIODRefChip.Create(achip.Ref);
end;

class function TGPIOD.GetTimeSpec(nSec: Cardinal; nNanoSec: Cardinal): QWord;
begin
  Result := QWord(nSec) * GPIOD_SEC_TO_NS + QWord(nNanoSec);
end;

class function TGPIOD.EmptyChip: IGPIODChip;
begin
  Result := TGPIODRefChip.Create(nil);
end;

class function TGPIOD.APIVersionString : String;
begin
  Result := StrPas(gpiod_version_string());
end;

class function TGPIOD.LibsLoad(const aGPIODLibs: array of String): Boolean;
begin
  Result := Initgpiod1xInterface(aGPIODLibs);
end;

class function TGPIOD.LibsLoadDefault: Boolean;
begin
  Result := Initgpiod1xInterface(gpiod1xDLL);
end;

class function TGPIOD.IsLibsLoaded: Boolean;
begin
  Result := Isgpiod1xloaded;
end;

class function TGPIOD.LibsUnLoad: Boolean;
begin
  Result := Destroygpiod1xInterface;
end;

end.

