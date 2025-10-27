{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit libgpiod1lite_ilya2ik;

{$warn 5023 off : no warning about unused units}
interface

uses
  OGLGPIODWrapper, libgpiod1x_dyn, LazarusPackageIntf;

implementation

procedure Register;
begin
end;

initialization
  RegisterPackage('libgpiod1lite_ilya2ik', @Register);
end.
