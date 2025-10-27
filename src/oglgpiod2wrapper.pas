{
 OGLGPIOD2Wrapper:
   Wrapper for GPIOD library version 2.x

   Copyright (c) 2025 by Ilya Medvedkov

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
}

unit OGLGPIOD2Wrapper;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, libgpiod2x_dyn;

type

  TGPIODLineDirection = (gpioDirAsIs, gpioDirInput, gpioDirOutput);

  TGPIODLineEdge = (gpioEdgeNone, gpioEdgeRising, gpioEdgeFalling, gpioEdgeBoth);

  TGPIODLineBias = (gpioBiasAsIs, gpioBiasUnknown, gpioBiasDisabled, gpioBiasPullUp, gpioBiasPullDown);

  TGPIODLineDrive = (gpioDrivePushPull, gpioDriveOpenDrain, gpioDriveOpenSource);

  TGPIODLineClock = (gpioClockMonotonic, gpioClockRealTime, gpioClockHTE);

  TGPIODEventType = (gpioEventRequested, gpioEventReleased, gpioEventConfigChanged);

  TGPIODValue = (gpioValueError, gpioValueInactive, gpioValueActive);

  TGPIODEdgeEventType = (gpioEdgeEventRising, gpioEdgeEventFalling);

  TGPIODOffests = Array of Cardinal;
  TGPIODValues  = Array of TGPIODValue;

  TGPIOResult = LongInt;

  { IGPIODChipInfo }

  IGPIODChipInfo = interface
  ['{954f04ed-8383-4d34-9209-4a9174740095}']
  function Ref : Pgpiod_chip_info;

  function IsComplete : Boolean;

  procedure Done;

  function Name : String;
  function GetLabel : String;
  function NumLines : Cardinal;
  end;

  { IGPIODLineInfo }

  IGPIODLineInfo = interface
  ['{1812ebea-0183-4011-ae55-fdfac53b3649}']
  function Ref : Pgpiod_line_info;

  function IsComplete : Boolean;

  procedure Done;

  function Copy : IGPIODLineInfo;
  function Offset : Cardinal;
  function Name : String;
  function Consumer : String;
  function Direction : TGPIODLineDirection;
  function EdgeDetection : TGPIODLineEdge;
  function Bias : TGPIODLineBias;
  function Drive : TGPIODLineDrive;
  function EventClock : TGPIODLineClock;
  function DebouncePeriodUs : Cardinal;

  function IsActiveLow : Boolean;
  function IsDebounced : Boolean;
  function IsUsed : Boolean;
  end;

  { IGPIODInfoEvent }

  IGPIODInfoEvent = interface
  ['{7cc0d4f3-ea3f-4174-a24e-98546bcd74fe}']
  function Ref : Pgpiod_info_event;

  function IsComplete : Boolean;

  procedure Done;

  function EventType : TGPIODEventType;
  function TimeStamp : QWord;
  function LineInfo : IGPIODLineInfo;
  end;

  { IGPIODLineSettings }

  IGPIODLineSettings = interface
  ['{02f62c85-1fc5-465f-a17c-eb6c195d631f}']
  function Ref : Pgpiod_line_settings;

  function IsComplete : Boolean;

  procedure Init;
  procedure Done;

  procedure Reset;
  function Copy : IGPIODLineSettings;

  procedure SetDirection(adir : TGPIODLineDirection);
  procedure SetEdgeDetection(aedge : TGPIODLineEdge);
  procedure SetBias(abias : TGPIODLineBias);
  procedure SetDrive(adrive : TGPIODLineDrive);
  procedure SetEventClock(aclock : TGPIODLineClock);
  procedure SetActiveLow(enable : Boolean);
  procedure SetDebouncePeriod(aperiod : Cardinal);
  procedure SetOutputValue(aValue : TGPIODValue);

  function GetDirection : TGPIODLineDirection;
  function GetEdgeDetection : TGPIODLineEdge;
  function GetBias : TGPIODLineBias;
  function GetDrive : TGPIODLineDrive;
  function GetEventClock : TGPIODLineClock;
  function GetActiveLow : Boolean;
  function GetDebouncePeriod : Cardinal;
  function GetOutputValue : TGPIODValue;

  property Direction  : TGPIODLineDirection read GetDirection write SetDirection;
  property EdgeDetection : TGPIODLineEdge read GetEdgeDetection write SetEdgeDetection;
  property Bias : TGPIODLineBias read GetBias write SetBias;
  property Drive : TGPIODLineDrive read GetDrive write SetDrive;
  property EventClock : TGPIODLineClock read GetEventClock write SetEventClock;
  property ActiveLow : Boolean read GetActiveLow write SetActiveLow;
  property DebouncePeriod : Cardinal read GetDebouncePeriod write SetDebouncePeriod;
  property OutputValue : TGPIODValue read GetOutputValue write SetOutputValue;
  end;

  { IGPIODRequestConfig }

  IGPIODRequestConfig = interface
  ['{7f729149-186a-4de0-b4b2-7b89b38292ed}']
  function Ref : Pgpiod_request_config;

  function IsComplete : Boolean;

  procedure Init;
  procedure Done;

  procedure SetConsumer(const consumer : String);
  function GetConsumer : String;
  end;

  { IGPIODLineConfig }

  IGPIODLineConfig = interface
  ['{0a67484b-ed26-4243-884b-e5b3140cb816}']
  function Ref : Pgpiod_line_config;

  function IsComplete : Boolean;

  procedure Init;
  procedure Done;

  procedure Reset;

  function AddLineSettings(const offsets : TGPIODOffests; sett : IGPIODLineSettings) : TGPIOResult;
  function GetLineSettings(offset : Cardinal) : IGPIODLineSettings;
  function SetOutputValues(const values : TGPIODValues) : TGPIOResult;
  function GetNumOffsets : Cardinal;
  function GetOffsets(var offsets : TGPIODOffests) : TGPIOResult;
  end;

  IGPIODEdgeEvent = interface
  ['{e9ac4a46-b673-4185-a997-6df8f8b1986a}']
  function Ref : Pgpiod_edge_event;

  function IsComplete : Boolean;

  procedure Done;

  function Copy : IGPIODEdgeEvent;
  function EventType : TGPIODEdgeEventType;
  function Timestamp : QWord;
  function LineOffset : Cardinal;
  function GlobalSeqno : Cardinal;
  function LineSeqno : Cardinal;
  end;

  IGPIODEdgeEventBuffer = interface
  ['{bcd12edb-5d00-4aa9-8050-6257ab166194}']
  function Ref : Pgpiod_edge_event_buffer;

  function IsComplete : Boolean;

  procedure Init(aCapacity : Cardinal);
  procedure Done;

  function GetCapacity : Cardinal;
  function Count : Integer;
  function GetEvent(index : integer) : IGPIODEdgeEvent;
  end;

  { IGPIODLineRequest }

  IGPIODLineRequest = interface
  ['{cf38417e-d100-47d1-964b-04996459786b}']
  function Ref : Pgpiod_line_request;

  function IsComplete : Boolean;

  procedure Done;

  function ChipName : String;
  function NumLines : Cardinal;
  function GetOffsets(var offsets : TGPIODOffests) : TGPIOResult;
  function GetValue(offset : Cardinal) : TGPIODValue;
  function GetValues(const offsets : TGPIODOffests; var values : TGPIODValues) : TGPIOResult;
  function GetAllValues(var values : TGPIODValues) : TGPIOResult;

  procedure SetValue(offset : Cardinal; avalue : TGPIODValue);
  procedure SetValues(const offsets : TGPIODOffests; const values : TGPIODValues);
  procedure SetAllValues(const values : TGPIODValues);

  procedure Reconfig(cfg : IGPIODLineConfig);

  function WaitEdgeEvents(timeout_ns : Int64) : TGPIOResult;
  function ReadEdgeEvents(buffer : IGPIODEdgeEventBuffer; max_cnt : Cardinal) : TGPIOResult;
  end;

  { IGPIODChip }

  IGPIODChip = interface
  ['{1a07a7b7-c6bd-48c8-af09-5c4f7eb183e8}']
  function Ref : Pgpiod_chip;

  function IsComplete : Boolean;

  procedure Open(const aPath : String);
  procedure Done;

  function Info : IGPIODChipInfo;
  function Path : String;
  function LineInfo(offset : Cardinal) : IGPIODLineInfo;
  function WatchLineInfo(offset : Cardinal) : IGPIODLineInfo;
  function UnWatchLineInfo(offset: Cardinal) : TGPIOResult;
  function WaitInfoEvent(timeout_ns : Int64) : TGPIOResult;
  function ReadInfoEvent : IGPIODInfoEvent;
  function GetLineOffsetFromName(const aName : String) : Longint;
  function RequestLines(req_cfg : IGPIODRequestConfig;
                        line_cfg : IGPIODLineConfig) : IGPIODLineRequest;
  end;

  { TGPIODRefChip }

  TGPIODRefChip = class(TInterfacedObject, IGPIODChip)
  private
    fRef : Pgpiod_chip;
  public
    constructor Create(aRef : Pgpiod_chip);
    destructor Destroy(); override;

    function IsComplete : Boolean;

    function Ref : Pgpiod_chip;

    procedure Open(const aPath : String);
    procedure Done; virtual;

    function Info : IGPIODChipInfo;
    function Path : String;
    function LineInfo(offset : Cardinal) : IGPIODLineInfo;
    function WatchLineInfo(offset : Cardinal) : IGPIODLineInfo;
    function UnWatchLineInfo(offset: Cardinal) : TGPIOResult;
    function WaitInfoEvent(timeout_ns : Int64) : TGPIOResult;
    function ReadInfoEvent : IGPIODInfoEvent;
    function GetLineOffsetFromName(const aName : String) : Longint;
    function RequestLines(req_cfg : IGPIODRequestConfig;
                          line_cfg : IGPIODLineConfig) : IGPIODLineRequest;
  end;

  { TGPIODUniqChip }

  TGPIODUniqChip = class(TGPIODRefChip)
  public
    constructor CreateOpen(const aPath : String);
    procedure Done; override;
  end;

  { TGPIODRefChipInfo }

  TGPIODRefChipInfo = class(TInterfacedObject, IGPIODChipInfo)
  private
    fRef : Pgpiod_chip_info;
  public
    constructor Create(aRef : Pgpiod_chip_info);
    destructor Destroy(); override;

    function IsComplete : Boolean;

    function Ref : Pgpiod_chip_info;

    procedure Done; virtual;

    function Name : String;
    function GetLabel : String;
    function NumLines : Cardinal;
  end;

  { TGPIODUniqChipInfo }

  TGPIODUniqChipInfo = class(TGPIODRefChipInfo)
  public
    constructor Create(aChip : IGPIODChip);

    procedure Done; override;
  end;

  { TGPIODRefLineInfo }

  TGPIODRefLineInfo = class(TInterfacedObject, IGPIODLineInfo)
  private
    fRef : Pgpiod_line_info;
  public
    constructor Create(aRef : Pgpiod_line_info);
    destructor Destroy(); override;

    function Ref : Pgpiod_line_info;

    function IsComplete : Boolean;

    procedure Done; virtual;

    function Copy : IGPIODLineInfo;
    function Offset : Cardinal;
    function Name : String;
    function Consumer : String;
    function Direction : TGPIODLineDirection;
    function EdgeDetection : TGPIODLineEdge;
    function Bias : TGPIODLineBias;
    function Drive : TGPIODLineDrive;
    function EventClock : TGPIODLineClock;
    function DebouncePeriodUs : Cardinal;

    function IsActiveLow : Boolean;
    function IsDebounced : Boolean;
    function IsUsed : Boolean;
  end;

  { TGPIODUniqLineInfo }

  TGPIODUniqLineInfo = class(TGPIODRefLineInfo)
  public
    constructor Create(aChip : IGPIODChip; aOffset : Cardinal);
    constructor CreateCopy(aLine : IGPIODLineInfo);
    constructor CreateWatch(aChip : IGPIODChip; aOffset : Cardinal);

    procedure Done; override;
  end;

  { TGPIODRefInfoEvent }

  TGPIODRefInfoEvent = class(TInterfacedObject, IGPIODInfoEvent)
  private
    fRef : Pgpiod_info_event;
  public
    constructor Create(aRef : Pgpiod_info_event);
    destructor Destroy(); override;

    function Ref : Pgpiod_info_event;

    function IsComplete : Boolean;

    procedure Done; virtual;

    function EventType : TGPIODEventType;
    function TimeStamp : QWord;
    function LineInfo : IGPIODLineInfo;
  end;

  { TGPIODUniqInfoEvent }

  TGPIODUniqInfoEvent = class(TGPIODRefInfoEvent)
  public
    constructor CreateRead(aChip : IGPIODChip);
    procedure Done; override;
  end;

  { TGPIODRefLineRequest }

  TGPIODRefLineRequest = class(TInterfacedObject, IGPIODLineRequest)
  private
    fRef : Pgpiod_line_request;
  public
    constructor Create(aRef : Pgpiod_line_request);
    destructor Destroy(); override;

    function Ref : Pgpiod_line_request;

    function IsComplete : Boolean;

    procedure Done; virtual;

    function ChipName : String;
    function NumLines : Cardinal;
    function GetOffsets(var offsets : TGPIODOffests) : TGPIOResult;
    function GetValue(offset : Cardinal) : TGPIODValue;
    function GetValues(const offsets : TGPIODOffests; var values : TGPIODValues) : TGPIOResult;
    function GetAllValues(var values : TGPIODValues) : TGPIOResult;

    procedure SetValue(offset : Cardinal; avalue : TGPIODValue);
    procedure SetValues(const offsets : TGPIODOffests; const values : TGPIODValues);
    procedure SetAllValues(const values : TGPIODValues);

    procedure Reconfig(cfg : IGPIODLineConfig);

    function WaitEdgeEvents(timeout_ns : Int64) : TGPIOResult;
    function ReadEdgeEvents(buffer : IGPIODEdgeEventBuffer; max_cnt : Cardinal) : TGPIOResult;
  end;

  { TGPIODUniqLineRequest }

  TGPIODUniqLineRequest = class(TGPIODRefLineRequest)
  public
    constructor CreateRequest(aChip : IGPIODChip; req_cfg: IGPIODRequestConfig;
                                                  line_cfg: IGPIODLineConfig);
    procedure Done; override;
  end;

  { TGPIODRefLineSettings }

  TGPIODRefLineSettings = class(TInterfacedObject, IGPIODLineSettings)
  private
    fRef : Pgpiod_line_settings;
  public
    constructor Create(aRef : Pgpiod_line_settings);
    destructor Destroy(); override;

    function Ref : Pgpiod_line_settings;

    function IsComplete : Boolean;

    procedure Init; virtual;
    procedure Done; virtual;

    procedure Reset;
    function Copy : IGPIODLineSettings;

    procedure SetDirection(adir : TGPIODLineDirection);
    procedure SetEdgeDetection(aedge : TGPIODLineEdge);
    procedure SetBias(abias : TGPIODLineBias);
    procedure SetDrive(adrive : TGPIODLineDrive);
    procedure SetEventClock(aclock : TGPIODLineClock);
    procedure SetActiveLow(enable : Boolean);
    procedure SetDebouncePeriod(aperiod : Cardinal);
    procedure SetOutputValue(aValue : TGPIODValue);

    function GetDirection : TGPIODLineDirection;
    function GetEdgeDetection : TGPIODLineEdge;
    function GetBias : TGPIODLineBias;
    function GetDrive : TGPIODLineDrive;
    function GetEventClock : TGPIODLineClock;
    function GetActiveLow : Boolean;
    function GetDebouncePeriod : Cardinal;
    function GetOutputValue : TGPIODValue;
  end;

  { TGPIODUniqLineSettings }

  TGPIODUniqLineSettings = class(TGPIODRefLineSettings)
  public
    constructor CreateNew;
    constructor CreateCopy(aSrc : IGPIODLineSettings);
    constructor CreateFromLineConfig(aSrc: IGPIODLineConfig; offset: Cardinal);

    procedure Init; override;
    procedure Done; override;
  end;

  { TGPIODRefLineConfig }

  TGPIODRefLineConfig = class(TInterfacedObject, IGPIODLineConfig)
  private
    fRef : Pgpiod_line_config;
  public
    constructor Create(aRef : Pgpiod_line_config);
    destructor Destroy(); override;

    function Ref : Pgpiod_line_config;

    function IsComplete : Boolean;

    procedure Init; virtual;
    procedure Done; virtual;

    procedure Reset;

    function AddLineSettings(const offsets : TGPIODOffests; sett : IGPIODLineSettings) : TGPIOResult;
    function GetLineSettings(offset : Cardinal) : IGPIODLineSettings;
    function SetOutputValues(const values : TGPIODValues) : TGPIOResult;
    function GetNumOffsets : Cardinal;
    function GetOffsets(var offsets : TGPIODOffests) : TGPIOResult;
  end;

  { TGPIODUniqLineConfig }

  TGPIODUniqLineConfig = class(TGPIODRefLineConfig)
  public
    constructor CreateNew;

    procedure Init; override;
    procedure Done; override;
  end;

  { TGPIODRefEdgeEvent }

  TGPIODRefEdgeEvent = class(TInterfacedObject, IGPIODEdgeEvent)
  private
    fRef : Pgpiod_edge_event;
  public
    constructor Create(aRef : Pgpiod_edge_event);
    destructor Destroy(); override;

    function Ref : Pgpiod_edge_event;

    function IsComplete : Boolean;

    procedure Done; virtual;

    function Copy : IGPIODEdgeEvent;
    function EventType : TGPIODEdgeEventType;
    function Timestamp : QWord;
    function LineOffset : Cardinal;
    function GlobalSeqno : Cardinal;
    function LineSeqno : Cardinal;
  end;

  { TGPIODUniqEdgeEvent }

  TGPIODUniqEdgeEvent = class(TGPIODRefEdgeEvent)
  public
    constructor CreateCopy(aSrc : IGPIODEdgeEvent);

    procedure Done; override;
  end;

  { TGPIODRefEdgeEventBuffer }

  TGPIODRefEdgeEventBuffer = class(TInterfacedObject, IGPIODEdgeEventBuffer)
  private
    fRef : Pgpiod_edge_event_buffer;
  public
    constructor Create(aRef : Pgpiod_edge_event_buffer);
    destructor Destroy(); override;

    function Ref : Pgpiod_edge_event_buffer;

    function IsComplete : Boolean;

    procedure Init({%H-}aCapacity : Cardinal); virtual;
    procedure Done; virtual;

    function GetCapacity : Cardinal;
    function Count : Integer;
    function GetEvent(index : integer) : IGPIODEdgeEvent;
  end;

  { TGPIODUniqEdgeEventBuffer }

  TGPIODUniqEdgeEventBuffer = class(TGPIODRefEdgeEventBuffer)
  public
    constructor CreateNew(aCapacity : Cardinal);

    procedure Init(aCapacity : Cardinal); override;
    procedure Done; override;
  end;

  { TGPIODRefRequestConfig }

  TGPIODRefRequestConfig = class(TInterfacedObject, IGPIODRequestConfig)
  private
    fRef : Pgpiod_request_config;
  public
    constructor Create(aRef : Pgpiod_request_config);
    destructor Destroy(); override;

    function Ref : Pgpiod_request_config;

    function IsComplete : Boolean;

    procedure Init; virtual;
    procedure Done; virtual;

    procedure SetConsumer(const aValue : String);
    function GetConsumer : String;
  end;

  { TGPIODUniqRequestConfig }

  TGPIODUniqRequestConfig = class(TGPIODRefRequestConfig)
  public
    constructor CreateNew();
    procedure Init; override;
    procedure Done; override;
  end;

  { TGPIOD }

  TGPIOD = class
  public
    class function OpenChip(const aPath : String) : IGPIODChip;
    class function RefChip(achip : IGPIODChip) : IGPIODChip;

    class function NewLineSettings : IGPIODLineSettings;
    class function RefLineSettings(asrc : IGPIODLineSettings) : IGPIODLineSettings;
    class function NewLineConfig : IGPIODLineConfig;
    class function RefLineConfig(asrc : IGPIODLineConfig) : IGPIODLineConfig;
    class function NewEdgeBuffer(acapacity: Cardinal): IGPIODEdgeEventBuffer;
    class function RefEdgeBuffer(asrc : IGPIODEdgeEventBuffer): IGPIODEdgeEventBuffer;
    class function RefEdgeEvent(asrc : IGPIODEdgeEvent): IGPIODEdgeEvent;
    class function NewRequestConfig : IGPIODRequestConfig;

    class function EmptyChip : IGPIODChip;
    class function EmptyEdgeEventBuffer : IGPIODEdgeEventBuffer;
    class function EmptyEdgeEvent : IGPIODEdgeEvent;
    class function EmptyLineConfig : IGPIODLineConfig;
    class function EmptyLineSettings : IGPIODLineSettings;
    class function EmptyLineRequest : IGPIODLineRequest;
    class function EmptyRequestConfig : IGPIODRequestConfig;

    class function CopyLineInfo(aline : IGPIODLineInfo) : IGPIODLineInfo;

    class function APIVersionString : String;
    class function IsGPIOChip(const aPath : String) : Boolean;

    class function LibsLoad(const aGPIODLibs : array of String) : Boolean;
    class function LibsLoadDefault : Boolean;
    class function IsLibsLoaded : Boolean;
    class function LibsUnLoad : Boolean;

    const RESULT_FAIL      = -1;
    const RESULT_OK        = 0;
    const RESULT_PENDING   = 1;
  end;

implementation

function GPIOValueToWrapperType(adir : gpiod_line_value) : TGPIODValue;
begin
  case adir of
  GPIOD_LINE_VALUE_ERROR    : Result := gpioValueError;
  GPIOD_LINE_VALUE_INACTIVE : Result := gpioValueInactive;
  GPIOD_LINE_VALUE_ACTIVE   : Result := gpioValueActive;
  end;
end;

function WrapperTypeToGPIOValue(adir : TGPIODValue) : gpiod_line_value;
begin
  case adir of
  gpioValueError    : Result := GPIOD_LINE_VALUE_ERROR;
  gpioValueInactive : Result := GPIOD_LINE_VALUE_INACTIVE;
  gpioValueActive   : Result := GPIOD_LINE_VALUE_ACTIVE;
  end;
end;

function GPIODirToWrapperType(adir : gpiod_line_direction) : TGPIODLineDirection;
begin
  case adir of
  GPIOD_LINE_DIRECTION_AS_IS  : Result := gpioDirAsIs;
  GPIOD_LINE_DIRECTION_INPUT  : Result := gpioDirInput;
  GPIOD_LINE_DIRECTION_OUTPUT : Result := gpioDirOutput;
  end;
end;

function WrapperTypeToGPIODir(adir : TGPIODLineDirection) : gpiod_line_direction;
begin
  case adir of
  gpioDirAsIs   : Result := GPIOD_LINE_DIRECTION_AS_IS;
  gpioDirInput  : Result := GPIOD_LINE_DIRECTION_INPUT;
  gpioDirOutput : Result := GPIOD_LINE_DIRECTION_OUTPUT;
  end;
end;

function GPIOEdgeToWrapperType(adir : gpiod_line_edge) : TGPIODLineEdge;
begin
  case adir of
  GPIOD_LINE_EDGE_NONE    : Result := gpioEdgeNone;
  GPIOD_LINE_EDGE_RISING  : Result := gpioEdgeRising;
  GPIOD_LINE_EDGE_FALLING : Result := gpioEdgeFalling;
  GPIOD_LINE_EDGE_BOTH    : Result := gpioEdgeBoth;
  end;
end;

function WrapperTypeToGPIOEdge(adir : TGPIODLineEdge) : gpiod_line_edge;
begin
  case adir of
  gpioEdgeNone    : Result := GPIOD_LINE_EDGE_NONE;
  gpioEdgeRising  : Result := GPIOD_LINE_EDGE_RISING;
  gpioEdgeFalling : Result := GPIOD_LINE_EDGE_FALLING;
  gpioEdgeBoth    : Result := GPIOD_LINE_EDGE_BOTH;
  end;
end;

function GPIOBiasToWrapperType(adir : gpiod_line_bias) : TGPIODLineBias;
begin
  case adir of
  GPIOD_LINE_BIAS_AS_IS     : Result := gpioBiasAsIs;
  GPIOD_LINE_BIAS_UNKNOWN   : Result := gpioBiasUnknown;
  GPIOD_LINE_BIAS_DISABLED  : Result := gpioBiasDisabled;
  GPIOD_LINE_BIAS_PULL_UP   : Result := gpioBiasPullUp;
  GPIOD_LINE_BIAS_PULL_DOWN : Result := gpioBiasPullDown;
  end;
end;

function WrapperTypeToGPIOBias(adir : TGPIODLineBias) : gpiod_line_bias;
begin
  case adir of
  gpioBiasAsIs     : Result := GPIOD_LINE_BIAS_AS_IS;
  gpioBiasUnknown  : Result := GPIOD_LINE_BIAS_UNKNOWN;
  gpioBiasDisabled : Result := GPIOD_LINE_BIAS_DISABLED;
  gpioBiasPullUp   : Result := GPIOD_LINE_BIAS_PULL_UP;
  gpioBiasPullDown : Result := GPIOD_LINE_BIAS_PULL_DOWN;
  end;
end;

function GPIODriveToWrapperType(adir : gpiod_line_drive) : TGPIODLineDrive;
begin
  case adir of
  GPIOD_LINE_DRIVE_PUSH_PULL   : Result := gpioDrivePushPull;
  GPIOD_LINE_DRIVE_OPEN_DRAIN  : Result := gpioDriveOpenDrain;
  GPIOD_LINE_DRIVE_OPEN_SOURCE : Result := gpioDriveOpenSource;
  end;
end;

function WrapperTypeToGPIODrive(adir : TGPIODLineDrive) : gpiod_line_drive;
begin
  case adir of
  gpioDrivePushPull   : Result := GPIOD_LINE_DRIVE_PUSH_PULL;
  gpioDriveOpenDrain  : Result := GPIOD_LINE_DRIVE_OPEN_DRAIN;
  gpioDriveOpenSource : Result := GPIOD_LINE_DRIVE_OPEN_SOURCE;
  end;
end;

function GPIOClockToWrapperType(adir : gpiod_line_clock) : TGPIODLineClock;
begin
  case adir of
  GPIOD_LINE_CLOCK_MONOTONIC : Result := gpioClockMonotonic;
  GPIOD_LINE_CLOCK_REALTIME  : Result := gpioClockRealTime;
  GPIOD_LINE_CLOCK_HTE       : Result := gpioClockHTE;
  end;
end;

function WrapperTypeToGPIOClock(adir : TGPIODLineClock) : gpiod_line_clock;
begin
  case adir of
  gpioClockMonotonic : Result := GPIOD_LINE_CLOCK_MONOTONIC;
  gpioClockRealTime  : Result := GPIOD_LINE_CLOCK_REALTIME;
  gpioClockHTE       : Result := GPIOD_LINE_CLOCK_HTE;
  end;
end;

function GPIOEventToWrapperType(adir : gpiod_info_event_type) : TGPIODEventType;
begin
  case adir of
  GPIOD_INFO_EVENT_LINE_REQUESTED      : Result := gpioEventRequested;
  GPIOD_INFO_EVENT_LINE_RELEASED       : Result := gpioEventReleased;
  GPIOD_INFO_EVENT_LINE_CONFIG_CHANGED : Result := gpioEventConfigChanged;
  end;
end;

function WrapperTypeToGPIOEvent(adir : TGPIODEventType) : gpiod_info_event_type;
begin
  case adir of
  gpioEventRequested     : Result := GPIOD_INFO_EVENT_LINE_REQUESTED;
  gpioEventReleased      : Result := GPIOD_INFO_EVENT_LINE_RELEASED;
  gpioEventConfigChanged : Result := GPIOD_INFO_EVENT_LINE_CONFIG_CHANGED;
  end;
end;

function GPIOEdgeEventToWrapperType(adir : gpiod_edge_event_type) : TGPIODEdgeEventType;
begin
  case adir of
  GPIOD_EDGE_EVENT_RISING_EDGE  : Result := gpioEdgeEventRising;
  GPIOD_EDGE_EVENT_FALLING_EDGE : Result := gpioEdgeEventFalling;
  end;
end;

function WrapperTypeToGPIOEdgeEvent(adir : TGPIODEdgeEventType) : gpiod_edge_event_type;
begin
  case adir of
  gpioEdgeEventRising  : Result := GPIOD_EDGE_EVENT_RISING_EDGE;
  gpioEdgeEventFalling : Result := GPIOD_EDGE_EVENT_FALLING_EDGE;
  end;
end;

{ TGPIODRefChip }

constructor TGPIODRefChip.Create(aRef: Pgpiod_chip);
begin
  fRef := aRef;
end;

destructor TGPIODRefChip.Destroy();
begin
  Done;

  inherited Destroy();
end;

function TGPIODRefChip.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

function TGPIODRefChip.Ref: Pgpiod_chip;
begin
  Result := fRef;;
end;

procedure TGPIODRefChip.Open(const aPath: String);
begin
  fRef := gpiod_chip_open(PAnsiChar(aPath));
end;

procedure TGPIODRefChip.Done;
begin
  // Do nothing
  fRef := nil;
end;

function TGPIODRefChip.Info: IGPIODChipInfo;
begin
  Result := TGPIODUniqChipInfo.Create(Self);
end;

function TGPIODRefChip.Path: String;
begin
  Result := StrPas(gpiod_chip_get_path(fRef));
end;

function TGPIODRefChip.LineInfo(offset: Cardinal): IGPIODLineInfo;
begin
  Result := TGPIODUniqLineInfo.Create(Self, offset);
end;

function TGPIODRefChip.WatchLineInfo(offset: Cardinal): IGPIODLineInfo;
begin
  Result := TGPIODUniqLineInfo.CreateWatch(Self, offset);
end;

function TGPIODRefChip.UnWatchLineInfo(offset: Cardinal): TGPIOResult;
begin
  Result := gpiod_chip_unwatch_line_info(fRef, offset);
end;

function TGPIODRefChip.WaitInfoEvent(timeout_ns: Int64): TGPIOResult;
begin
  Result := gpiod_chip_wait_info_event(fRef, timeout_ns);
end;

function TGPIODRefChip.ReadInfoEvent: IGPIODInfoEvent;
begin
  Result := TGPIODUniqInfoEvent.CreateRead(Self);
end;

function TGPIODRefChip.GetLineOffsetFromName(const aName: String): Longint;
begin
  Result := gpiod_chip_get_line_offset_from_name(fRef, PAnsiChar(aName));
end;

function TGPIODRefChip.RequestLines(req_cfg: IGPIODRequestConfig;
  line_cfg: IGPIODLineConfig): IGPIODLineRequest;
begin
  Result := TGPIODUniqLineRequest.CreateRequest(Self, req_cfg, line_cfg);
end;

{ TGPIODUniqChip }

constructor TGPIODUniqChip.CreateOpen(const aPath: String);
begin
  Open(aPath);
end;

procedure TGPIODUniqChip.Done;
begin
  if Assigned(fRef) then
  begin
    gpiod_chip_close(fRef);
  end;
  inherited Done;
end;

{ TGPIODRefChipInfo }

constructor TGPIODRefChipInfo.Create(aRef: Pgpiod_chip_info);
begin
  fRef := aRef;
end;

destructor TGPIODRefChipInfo.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefChipInfo.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

function TGPIODRefChipInfo.Ref: Pgpiod_chip_info;
begin
  Result := fRef;
end;

procedure TGPIODRefChipInfo.Done;
begin
  fRef := nil;
end;

function TGPIODRefChipInfo.Name: String;
begin
  Result := StrPas(gpiod_chip_info_get_name(fRef));
end;

function TGPIODRefChipInfo.GetLabel: String;
begin
  Result := StrPas(gpiod_chip_info_get_label(fRef));
end;

function TGPIODRefChipInfo.NumLines: Cardinal;
begin
  Result := gpiod_chip_info_get_num_lines(fRef);
end;

{ TGPIODUniqChipInfo }

constructor TGPIODUniqChipInfo.Create(aChip: IGPIODChip);
begin
  fRef := gpiod_chip_get_info(aChip.Ref);
end;

procedure TGPIODUniqChipInfo.Done;
begin
  if Assigned(fRef) then
  begin
    gpiod_chip_info_free(fRef);
  end;
  inherited Done;
end;

{ TGPIODRefLineInfo }

constructor TGPIODRefLineInfo.Create(aRef: Pgpiod_line_info);
begin
  fRef := aRef;
end;

destructor TGPIODRefLineInfo.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefLineInfo.Ref: Pgpiod_line_info;
begin
  Result := fRef;
end;

function TGPIODRefLineInfo.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefLineInfo.Done;
begin
  fRef := nil;
end;

function TGPIODRefLineInfo.Copy: IGPIODLineInfo;
begin
  Result := TGPIODUniqLineInfo.CreateCopy(Self);
end;

function TGPIODRefLineInfo.Offset: Cardinal;
begin
  Result := gpiod_line_info_get_offset(fRef);
end;

function TGPIODRefLineInfo.Name: String;
begin
  Result := StrPas(gpiod_line_info_get_name(fRef));
end;

function TGPIODRefLineInfo.Consumer: String;
begin
  Result := StrPas(gpiod_line_info_get_consumer(fRef));
end;

function TGPIODRefLineInfo.Direction: TGPIODLineDirection;
begin
  Result := GPIODirToWrapperType(gpiod_line_info_get_direction(fRef));
end;

function TGPIODRefLineInfo.EdgeDetection: TGPIODLineEdge;
begin
  Result := GPIOEdgeToWrapperType(gpiod_line_info_get_edge_detection(fRef));
end;

function TGPIODRefLineInfo.Bias: TGPIODLineBias;
begin
  Result := GPIOBiasToWrapperType(gpiod_line_info_get_bias(fRef));
end;

function TGPIODRefLineInfo.Drive: TGPIODLineDrive;
begin
  Result := GPIODriveToWrapperType(gpiod_line_info_get_drive(fRef));
end;

function TGPIODRefLineInfo.EventClock: TGPIODLineClock;
begin
  Result := GPIOClockToWrapperType(gpiod_line_info_get_event_clock(fRef));
end;

function TGPIODRefLineInfo.DebouncePeriodUs: Cardinal;
begin
  Result := gpiod_line_info_get_debounce_period_us(fRef);
end;

function TGPIODRefLineInfo.IsActiveLow: Boolean;
begin
  Result := Boolean(gpiod_line_info_is_active_low(fRef));
end;

function TGPIODRefLineInfo.IsDebounced: Boolean;
begin
  Result := Boolean(gpiod_line_info_is_debounced(fRef));
end;

function TGPIODRefLineInfo.IsUsed: Boolean;
begin
  Result := Boolean(gpiod_line_info_is_used(fRef));
end;

{ TGPIODUniqLineInfo }

constructor TGPIODUniqLineInfo.Create(aChip: IGPIODChip; aOffset: Cardinal);
begin
  fRef := gpiod_chip_get_line_info(aChip.Ref, aOffset);
end;

constructor TGPIODUniqLineInfo.CreateCopy(aLine: IGPIODLineInfo);
begin
  fRef := gpiod_line_info_copy(aLine.Ref);
end;

constructor TGPIODUniqLineInfo.CreateWatch(aChip: IGPIODChip; aOffset: Cardinal);
begin
  fRef := gpiod_chip_watch_line_info(aChip.Ref, aOffset);
end;

procedure TGPIODUniqLineInfo.Done;
begin
  if Assigned(fRef) then
     gpiod_line_info_free(fRef);

  inherited Done;
end;

{ TGPIODRefInfoEvent }

constructor TGPIODRefInfoEvent.Create(aRef: Pgpiod_info_event);
begin
  fRef := aRef;
end;

destructor TGPIODRefInfoEvent.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefInfoEvent.Ref: Pgpiod_info_event;
begin
  Result := fRef;
end;

function TGPIODRefInfoEvent.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefInfoEvent.Done;
begin
  fRef := nil;
end;

function TGPIODRefInfoEvent.EventType: TGPIODEventType;
begin
  Result := GPIOEventToWrapperType(gpiod_info_event_get_event_type(fRef));
end;

function TGPIODRefInfoEvent.TimeStamp: QWord;
begin
  Result := gpiod_info_event_get_timestamp_ns(fRef);
end;

function TGPIODRefInfoEvent.LineInfo: IGPIODLineInfo;
begin
  Result := TGPIODRefLineInfo.Create(gpiod_info_event_get_line_info(fRef));
end;

{ TGPIODUniqInfoEvent }

constructor TGPIODUniqInfoEvent.CreateRead(aChip: IGPIODChip);
begin
  fRef := gpiod_chip_read_info_event(aChip.Ref);
end;

procedure TGPIODUniqInfoEvent.Done;
begin
  if assigned(fRef) then
    gpiod_info_event_free(fRef);
  inherited Done;
end;

{ TGPIODRefLineRequest }

constructor TGPIODRefLineRequest.Create(aRef: Pgpiod_line_request);
begin
  fRef := aRef;
end;

destructor TGPIODRefLineRequest.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefLineRequest.Ref: Pgpiod_line_request;
begin
  Result := fREf;
end;

function TGPIODRefLineRequest.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefLineRequest.Done;
begin
  fRef := nil;
end;

function TGPIODRefLineRequest.ChipName: String;
begin
  Result := StrPas(gpiod_line_request_get_chip_name(fRef));
end;

function TGPIODRefLineRequest.NumLines: Cardinal;
begin
  Result := gpiod_line_request_get_num_requested_lines(fRef);
end;

function TGPIODRefLineRequest.GetOffsets(var offsets: TGPIODOffests
  ): TGPIOResult;
begin
  Result := gpiod_line_request_get_requested_offsets(fRef,
                                                     @(offsets[0]),
                                                     Length(offsets));
end;

function TGPIODRefLineRequest.GetValue(offset: Cardinal): TGPIODValue;
begin
  Result := GPIOValueToWrapperType(gpiod_line_request_get_value(fREf, offset));
end;

function TGPIODRefLineRequest.GetValues(const offsets: TGPIODOffests;
  var values: TGPIODValues): TGPIOResult;
begin
  Result := gpiod_line_request_get_values_subset(fRef,
                                                 Length(offsets),
                                                 @(offsets[0]),
                                                 @(values[0]));
end;

function TGPIODRefLineRequest.GetAllValues(var values: TGPIODValues
  ): TGPIOResult;
begin
  Result := gpiod_line_request_get_values(fRef,
                                          @(values[0]));
end;

procedure TGPIODRefLineRequest.SetValue(offset: Cardinal; avalue: TGPIODValue);
begin
  gpiod_line_request_set_value(fRef, offset, WrapperTypeToGPIOValue(avalue));
end;

procedure TGPIODRefLineRequest.SetValues(const offsets: TGPIODOffests;
  const values: TGPIODValues);
var
  cnv_values : Array of gpiod_line_value;
  i : integer;
begin
  SetLength(cnv_values, Length(offsets));
  for i := 0 to Length(offsets)-1 do
  begin
    cnv_values[i] := WrapperTypeToGPIOValue(values[i]);
  end;

  gpiod_line_request_set_values_subset(fRef,
                                       Length(offsets),
                                       @(offsets[0]),
                                       @(cnv_values[0]));
end;

procedure TGPIODRefLineRequest.SetAllValues(const values: TGPIODValues);
var
  cnv_values : Array of gpiod_line_value;
  i : integer;
begin
  SetLength(cnv_values, Length(values));
  for i := 0 to Length(values)-1 do
  begin
    cnv_values[i] := WrapperTypeToGPIOValue(values[i]);
  end;

  gpiod_line_request_set_values(fRef,
                                @(cnv_values[0]));
end;

procedure TGPIODRefLineRequest.Reconfig(cfg: IGPIODLineConfig);
begin
  gpiod_line_request_reconfigure_lines(fRef, cfg.Ref);
end;

function TGPIODRefLineRequest.WaitEdgeEvents(timeout_ns: Int64): TGPIOResult;
begin
  Result := gpiod_line_request_wait_edge_events(fRef, timeout_ns);
end;

function TGPIODRefLineRequest.ReadEdgeEvents(buffer: IGPIODEdgeEventBuffer;
  max_cnt: Cardinal): TGPIOResult;
begin
  Result := gpiod_line_request_read_edge_events(fRef, buffer.Ref, max_cnt);
end;

{ TGPIODUniqLineRequest }

constructor TGPIODUniqLineRequest.CreateRequest(aChip: IGPIODChip;
  req_cfg: IGPIODRequestConfig; line_cfg: IGPIODLineConfig);
begin
  fRef := gpiod_chip_request_lines(aChip.Ref, req_cfg.Ref, line_cfg.Ref);
end;

procedure TGPIODUniqLineRequest.Done;
begin
  if Assigned(fRef) then
    gpiod_line_request_release(fRef);

  inherited Done;
end;

{ TGPIODRefLineSettings }

constructor TGPIODRefLineSettings.Create(aRef: Pgpiod_line_settings);
begin
  fREf := aRef;
end;

destructor TGPIODRefLineSettings.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefLineSettings.Ref: Pgpiod_line_settings;
begin
  Result := fRef;
end;

function TGPIODRefLineSettings.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefLineSettings.Init;
begin
  // nothing
end;

procedure TGPIODRefLineSettings.Done;
begin
  fRef := nil;
end;

procedure TGPIODRefLineSettings.Reset;
begin
  gpiod_line_settings_reset(fRef);
end;

function TGPIODRefLineSettings.Copy: IGPIODLineSettings;
begin
  Result := TGPIODUniqLineSettings.CreateCopy(Self);
end;

procedure TGPIODRefLineSettings.SetDirection(adir: TGPIODLineDirection);
begin
  gpiod_line_settings_set_direction(fRef, WrapperTypeToGPIODir(adir));
end;

procedure TGPIODRefLineSettings.SetEdgeDetection(aedge: TGPIODLineEdge);
begin
  gpiod_line_settings_set_edge_detection(fRef, WrapperTypeToGPIOEdge(aedge));
end;

procedure TGPIODRefLineSettings.SetBias(abias: TGPIODLineBias);
begin
  gpiod_line_settings_set_bias(fRef, WrapperTypeToGPIOBias(abias));
end;

procedure TGPIODRefLineSettings.SetDrive(adrive: TGPIODLineDrive);
begin
  gpiod_line_settings_set_drive(fRef, WrapperTypeToGPIODrive(adrive));
end;

procedure TGPIODRefLineSettings.SetEventClock(aclock: TGPIODLineClock);
begin
  gpiod_line_settings_set_event_clock(fRef, WrapperTypeToGPIOClock(aclock));
end;

procedure TGPIODRefLineSettings.SetActiveLow(enable: Boolean);
begin
  gpiod_line_settings_set_active_low(fRef, Bool(enable));
end;

procedure TGPIODRefLineSettings.SetDebouncePeriod(aperiod: Cardinal);
begin
  gpiod_line_settings_set_debounce_period_us(fRef, aperiod);
end;

procedure TGPIODRefLineSettings.SetOutputValue(aValue: TGPIODValue);
begin
  gpiod_line_settings_set_output_value(fRef, WrapperTypeToGPIOValue(aValue));
end;

function TGPIODRefLineSettings.GetDirection: TGPIODLineDirection;
begin
  Result := GPIODirToWrapperType(gpiod_line_settings_get_direction(fRef));
end;

function TGPIODRefLineSettings.GetEdgeDetection: TGPIODLineEdge;
begin
  Result := GPIOEdgeToWrapperType(gpiod_line_settings_get_edge_detection(fRef));
end;

function TGPIODRefLineSettings.GetBias: TGPIODLineBias;
begin
  Result := GPIOBiasToWrapperType(gpiod_line_settings_get_bias(fRef));
end;

function TGPIODRefLineSettings.GetDrive: TGPIODLineDrive;
begin
  Result := GPIODriveToWrapperType(gpiod_line_settings_get_drive(fRef));
end;

function TGPIODRefLineSettings.GetEventClock: TGPIODLineClock;
begin
  Result := GPIOClockToWrapperType(gpiod_line_settings_get_event_clock(fRef));
end;

function TGPIODRefLineSettings.GetActiveLow: Boolean;
begin
  Result := Boolean(gpiod_line_settings_get_active_low(fRef));
end;

function TGPIODRefLineSettings.GetDebouncePeriod: Cardinal;
begin
  Result := gpiod_line_settings_get_debounce_period_us(fRef);
end;

function TGPIODRefLineSettings.GetOutputValue: TGPIODValue;
begin
  Result := GPIOValueToWrapperType(gpiod_line_settings_get_output_value(fRef));
end;

{ TGPIODUniqLineSettings }

constructor TGPIODUniqLineSettings.CreateNew;
begin
  Init;
end;

constructor TGPIODUniqLineSettings.CreateCopy(aSrc : IGPIODLineSettings);
begin
  fRef := gpiod_line_settings_copy(aSrc.Ref);
end;

constructor TGPIODUniqLineSettings.CreateFromLineConfig(aSrc: IGPIODLineConfig; offset : Cardinal);
begin
  fRef := gpiod_line_config_get_line_settings(aSrc.Ref, offset);
end;

procedure TGPIODUniqLineSettings.Init;
begin
  fRef := gpiod_line_settings_new();
  inherited Init;
end;

procedure TGPIODUniqLineSettings.Done;
begin
  if Assigned(fRef) then
    gpiod_line_settings_free(fRef);

  inherited Done;
end;

{ TGPIODRefLineConfig }

constructor TGPIODRefLineConfig.Create(aRef: Pgpiod_line_config);
begin
  fRef := aRef;
end;

destructor TGPIODRefLineConfig.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefLineConfig.Ref: Pgpiod_line_config;
begin
  Result := fRef;
end;

function TGPIODRefLineConfig.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefLineConfig.Init;
begin
  // None
end;

procedure TGPIODRefLineConfig.Done;
begin
  fRef := nil;
end;

procedure TGPIODRefLineConfig.Reset;
begin
  gpiod_line_config_reset(fRef);
end;

function TGPIODRefLineConfig.AddLineSettings(const offsets: TGPIODOffests;
  sett: IGPIODLineSettings): TGPIOResult;
begin
  Result := gpiod_line_config_add_line_settings(fRef,
                                                @(offsets[0]),
                                                Length(offsets),
                                                sett.Ref);
end;

function TGPIODRefLineConfig.GetLineSettings(offset: Cardinal
  ): IGPIODLineSettings;
begin
  Result := TGPIODUniqLineSettings.CreateFromLineConfig(Self, offset);
end;

function TGPIODRefLineConfig.SetOutputValues(const values: TGPIODValues
  ): TGPIOResult;
var
  cnv_values : Array of gpiod_line_value;
  i : integer;
begin
  SetLength(cnv_values, Length(values));
  for i := 0 to Length(values)-1 do
  begin
    cnv_values[i] := WrapperTypeToGPIOValue(values[i]);
  end;

  Result := gpiod_line_config_set_output_values(fRef, @(cnv_values), Length(values));
end;

function TGPIODRefLineConfig.GetNumOffsets: Cardinal;
begin
  Result := gpiod_line_config_get_num_configured_offsets(fRef);
end;

function TGPIODRefLineConfig.GetOffsets(var offsets: TGPIODOffests
  ): TGPIOResult;
begin
  Result := gpiod_line_config_get_configured_offsets(fRef, @(offsets[0]), length(offsets));
end;

{ TGPIODUniqLineConfig }

constructor TGPIODUniqLineConfig.CreateNew;
begin
  Init;
end;

procedure TGPIODUniqLineConfig.Init;
begin
  fRef := gpiod_line_config_new();
  inherited Init;
end;

procedure TGPIODUniqLineConfig.Done;
begin
  if Assigned(fRef) then
     gpiod_line_config_free(fRef);

  inherited Done;
end;

{ TGPIODRefEdgeEvent }

constructor TGPIODRefEdgeEvent.Create(aRef: Pgpiod_edge_event);
begin
  fRef := aRef;
end;

destructor TGPIODRefEdgeEvent.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefEdgeEvent.Ref: Pgpiod_edge_event;
begin
  Result := fRef;
end;

function TGPIODRefEdgeEvent.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefEdgeEvent.Done;
begin
  fRef := nil;
end;

function TGPIODRefEdgeEvent.Copy: IGPIODEdgeEvent;
begin
  Result := TGPIODUniqEdgeEvent.CreateCopy(Self);
end;

function TGPIODRefEdgeEvent.EventType: TGPIODEdgeEventType;
begin
  Result := GPIOEdgeEventToWrapperType(gpiod_edge_event_get_event_type(fRef));
end;

function TGPIODRefEdgeEvent.Timestamp: QWord;
begin
  Result := gpiod_edge_event_get_timestamp_ns(fRef);
end;

function TGPIODRefEdgeEvent.LineOffset: Cardinal;
begin
  Result := gpiod_edge_event_get_line_offset(fRef);
end;

function TGPIODRefEdgeEvent.GlobalSeqno: Cardinal;
begin
  Result := gpiod_edge_event_get_global_seqno(fRef);
end;

function TGPIODRefEdgeEvent.LineSeqno: Cardinal;
begin
  Result := gpiod_edge_event_get_line_seqno(fRef);
end;

{ TGPIODUniqEdgeEvent }

constructor TGPIODUniqEdgeEvent.CreateCopy(aSrc: IGPIODEdgeEvent);
begin
  fRef := gpiod_edge_event_copy(aSrc.Ref);
end;

procedure TGPIODUniqEdgeEvent.Done;
begin
  if Assigned(fRef) then
     gpiod_edge_event_free(fRef);

  inherited Done;
end;

{ TGPIODRefEdgeEventBuffer }

constructor TGPIODRefEdgeEventBuffer.Create(aRef: Pgpiod_edge_event_buffer);
begin
  fRef := aRef;
end;

destructor TGPIODRefEdgeEventBuffer.Destroy();
begin
  Done;
  inherited Destroy();
end;

function TGPIODRefEdgeEventBuffer.Ref: Pgpiod_edge_event_buffer;
begin
  Result := fRef;
end;

function TGPIODRefEdgeEventBuffer.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefEdgeEventBuffer.Init(aCapacity: Cardinal);
begin
  // do nothing
end;

procedure TGPIODRefEdgeEventBuffer.Done;
begin
  fRef := nil;
end;

function TGPIODRefEdgeEventBuffer.GetCapacity: Cardinal;
begin
  Result := gpiod_edge_event_buffer_get_capacity(fRef);
end;

function TGPIODRefEdgeEventBuffer.Count: Integer;
begin
  Result := gpiod_edge_event_buffer_get_num_events(fRef);
end;

function TGPIODRefEdgeEventBuffer.GetEvent(index: integer): IGPIODEdgeEvent;
begin
  Result := TGPIODRefEdgeEvent.Create(gpiod_edge_event_buffer_get_event(fRef, index));
end;

{ TGPIODUniqEdgeEventBuffer }

constructor TGPIODUniqEdgeEventBuffer.CreateNew(aCapacity: Cardinal);
begin
  Init(aCapacity);
end;

procedure TGPIODUniqEdgeEventBuffer.Init(aCapacity : Cardinal);
begin
  fRef := gpiod_edge_event_buffer_new(aCapacity);
  inherited Init(aCapacity);
end;

procedure TGPIODUniqEdgeEventBuffer.Done;
begin
  if Assigned(fRef) then
  begin
    gpiod_edge_event_buffer_free(fRef);
  end;

  inherited Done;
end;

{ TGPIODRefRequestConfig }

constructor TGPIODRefRequestConfig.Create(aRef : Pgpiod_request_config);
begin
  fRef := aRef;
end;

destructor TGPIODRefRequestConfig.Destroy();
begin
  inherited Destroy();
end;

function TGPIODRefRequestConfig.Ref : Pgpiod_request_config;
begin
  Result := fRef;
end;

function TGPIODRefRequestConfig.IsComplete: Boolean;
begin
  Result := Assigned(fRef);
end;

procedure TGPIODRefRequestConfig.Init;
begin
  //
end;

procedure TGPIODRefRequestConfig.Done;
begin
  fRef := nil;
end;

procedure TGPIODRefRequestConfig.SetConsumer(const aValue : String);
begin
  gpiod_request_config_set_consumer(fRef, PAnsiChar(aValue));
end;

function TGPIODRefRequestConfig.GetConsumer : String;
begin
  Result := StrPas(gpiod_request_config_get_consumer(fRef));
end;

{ TGPIODUniqRequestConfig }

constructor TGPIODUniqRequestConfig.CreateNew();
begin
  Init;
end;

procedure TGPIODUniqRequestConfig.Init;
begin
  fRef := gpiod_request_config_new();
  inherited Init;
end;

procedure TGPIODUniqRequestConfig.Done;
begin
  if Assigned(fRef) then
  begin
    gpiod_request_config_free(fRef);
  end;

  inherited Done;
end;

{ TGPIOD }

class function TGPIOD.OpenChip(const aPath: String): IGPIODChip;
begin
  Result := TGPIODUniqChip.CreateOpen(aPath);
end;

class function TGPIOD.RefChip(achip: IGPIODChip): IGPIODChip;
begin
  Result := TGPIODRefChip.Create(achip.Ref);
end;

class function TGPIOD.NewLineSettings: IGPIODLineSettings;
begin
  Result := TGPIODUniqLineSettings.CreateNew;
end;

class function TGPIOD.RefLineSettings(asrc: IGPIODLineSettings
  ): IGPIODLineSettings;
begin
  Result := TGPIODRefLineSettings.Create(asrc.Ref);
end;

class function TGPIOD.NewLineConfig: IGPIODLineConfig;
begin
  Result := TGPIODUniqLineConfig.CreateNew;
end;

class function TGPIOD.RefLineConfig(asrc: IGPIODLineConfig): IGPIODLineConfig;
begin
  Result := TGPIODRefLineConfig.Create(asrc.Ref);
end;

class function TGPIOD.NewEdgeBuffer(acapacity : Cardinal): IGPIODEdgeEventBuffer;
begin
  Result := TGPIODUniqEdgeEventBuffer.CreateNew(acapacity);
end;

class function TGPIOD.RefEdgeBuffer(asrc: IGPIODEdgeEventBuffer
  ): IGPIODEdgeEventBuffer;
begin
  Result := TGPIODRefEdgeEventBuffer.Create(asrc.Ref);
end;

class function TGPIOD.RefEdgeEvent(asrc: IGPIODEdgeEvent): IGPIODEdgeEvent;
begin
  Result := TGPIODRefEdgeEvent.Create(asrc.Ref);
end;

class function TGPIOD.NewRequestConfig : IGPIODRequestConfig;
begin
  Result := TGPIODUniqRequestConfig.CreateNew();
end;

class function TGPIOD.EmptyChip: IGPIODChip;
begin
  Result := TGPIODRefChip.Create(nil);
end;

class function TGPIOD.EmptyEdgeEventBuffer: IGPIODEdgeEventBuffer;
begin
  Result := TGPIODRefEdgeEventBuffer.Create(nil);
end;

class function TGPIOD.EmptyEdgeEvent: IGPIODEdgeEvent;
begin
  Result := TGPIODRefEdgeEvent.Create(nil);
end;

class function TGPIOD.EmptyLineConfig: IGPIODLineConfig;
begin
  Result := TGPIODRefLineConfig.Create(nil);
end;

class function TGPIOD.EmptyLineSettings: IGPIODLineSettings;
begin
  Result := TGPIODRefLineSettings.Create(nil);
end;

class function TGPIOD.EmptyLineRequest: IGPIODLineRequest;
begin
  Result := TGPIODRefLineRequest.Create(nil);
end;

class function TGPIOD.EmptyRequestConfig: IGPIODRequestConfig;
begin
  Result := TGPIODRefRequestConfig.Create(nil);
end;

class function TGPIOD.CopyLineInfo(aline: IGPIODLineInfo): IGPIODLineInfo;
begin
  REsult := TGPIODUniqLineInfo.CreateCopy(aline);
end;

class function TGPIOD.APIVersionString: String;
begin
  Result := StrPas(gpiod_api_version());
end;

class function TGPIOD.IsGPIOChip(const aPath: String): Boolean;
begin
  Result := gpiod_is_gpiochip_device(PAnsiChar(aPath));
end;

class function TGPIOD.LibsLoad(const aGPIODLibs: array of String): Boolean;
begin
  Result := Initgpiod2xInterface(aGPIODLibs);
end;

class function TGPIOD.LibsLoadDefault: Boolean;
begin
  Result := Initgpiod2xInterface(gpiod2xDLL);
end;

class function TGPIOD.IsLibsLoaded: Boolean;
begin
  Result := Isgpiod2xloaded;
end;

class function TGPIOD.LibsUnLoad: Boolean;
begin
  Result := Destroygpiod2xInterface;
end;

end.

