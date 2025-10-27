{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit libgpiod2lite_ilya2ik;

{$warn 5023 off : no warning about unused units}
interface

uses
  OGLGPIOD2Wrapper, libgpiod2x_dyn, LazarusPackageIntf;

implementation

procedure Register;
begin
end;

initialization
  RegisterPackage('libgpiod2lite_ilya2ik', @Register);
end.
