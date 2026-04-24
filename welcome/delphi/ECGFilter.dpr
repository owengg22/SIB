program ECGFilter;

uses
  Vcl.Forms,
  UnitECGMain in 'UnitECGMain.pas' {FormECGMain};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'ECG Signal Filter - IIR Butterworth LPF Order 2';
  Application.CreateForm(TFormECGMain, FormECGMain);
  Application.Run;
end.
