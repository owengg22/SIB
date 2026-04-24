unit UnitECGMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, VclTee.TeeGDIPlus,
  VCLTee.TeEngine, VCLTee.TeeProcs, VCLTee.Chart, VCLTee.Series,
  System.Math;

type
  TFormECGMain = class(TForm)
    { ---- Left Control Panel ---- }
    PanelLeft: TPanel;
    LabelTitle: TLabel;
    LabelSubtitle: TLabel;
    Bevel1: TBevel;
    LabelStatus: TLabel;

    { Step 1: Load CSV }
    GroupBoxLoad: TGroupBox;
    BtnLoadCSV: TButton;
    OpenDialog1: TOpenDialog;

    { Step 2: Data Range }
    GroupBoxRange: TGroupBox;
    LabelStartSample: TLabel;
    LabelEndSample: TLabel;
    EditStartSample: TEdit;
    EditEndSample: TEdit;

    { Step 3: Filter Coefficients }
    GroupBoxCoeff: TGroupBox;
    LabelNumerator: TLabel;
    LabelB0: TLabel;
    LabelB1: TLabel;
    LabelB2: TLabel;
    LabelDenominator: TLabel;
    LabelA1: TLabel;
    LabelA2: TLabel;
    EditB0: TEdit;
    EditB1: TEdit;
    EditB2: TEdit;
    EditA1: TEdit;
    EditA2: TEdit;

    { Step 4: Run Filter }
    BtnRunFilter: TButton;

    { ---- Right Chart Panel ---- }
    PanelRight: TPanel;
    ChartTime: TChart;       // Time Domain chart
    ChartFreq: TChart;       // Frequency Domain (Bode Plot) chart
    SeriesRaw: TFastLineSeries;
    SeriesFiltered: TFastLineSeries;
    SeriesBode: TFastLineSeries;

    { ---- Memo for log output ---- }
    MemoLog: TMemo;

    procedure FormCreate(Sender: TObject);
    procedure BtnLoadCSVClick(Sender: TObject);
    procedure BtnRunFilterClick(Sender: TObject);

  private
    { Internal data arrays }
    FSampleX: TArray<Double>;    // Kolom 0: nomor sampel
    FSignalY: TArray<Double>;    // Kolom 1: sinyal MLII (raw)
    FFiltered: TArray<Double>;   // Hasil filter
    FDataCount: Integer;
    FDataLoaded: Boolean;

    { ================================================================ }
    { MATH / DSP FUNCTIONS — separated from UI logic                   }
    { ================================================================ }

    /// <summary>
    /// IIR Digital Filter Orde 2 — Difference Equation:
    ///   y[n] = b0*x[n] + b1*x[n-1] + b2*x[n-2]
    ///          - a1*y[n-1] - a2*y[n-2]
    /// </summary>
    class function ApplyIIRFilter(
      const InputSignal: TArray<Double>;
      b0, b1, b2, a1, a2: Double): TArray<Double>; static;

    /// <summary>
    /// Hitung magnitude respons frekuensi |H(e^{jw})| dalam dB.
    /// Mengevaluasi H(z) pada unit circle z = e^{jw}
    /// untuk w = 0..pi dengan jumlah titik = NumPoints.
    /// Output: Array of record (Freq, MagdB).
    /// </summary>
    class procedure CalcFrequencyResponse(
      b0, b1, b2, a1, a2: Double;
      NumPoints: Integer;
      out FreqArr, MagdBArr: TArray<Double>); static;

  public
  end;

var
  FormECGMain: TFormECGMain;

implementation

{$R *.dfm}

{ ================================================================== }
{  DSP / MATH ENGINE — murni komputasi, tanpa akses ke komponen UI    }
{ ================================================================== }

class function TFormECGMain.ApplyIIRFilter(
  const InputSignal: TArray<Double>;
  b0, b1, b2, a1, a2: Double): TArray<Double>;
var
  DataLen, n: Integer;
  x_n, x_n1, x_n2: Double;  // input samples (memory)
  y_n1, y_n2: Double;        // output samples (memory)
begin
  DataLen := Length(InputSignal);
  SetLength(Result, DataLen);
  if DataLen = 0 then Exit;

  // Inisialisasi memory state ke nol
  x_n1 := 0.0;
  x_n2 := 0.0;
  y_n1 := 0.0;
  y_n2 := 0.0;

  for n := 0 to DataLen - 1 do
  begin
    x_n := InputSignal[n];

    // Difference Equation (Direct Form I)
    // y[n] = (b0*x[n] + b1*x[n-1] + b2*x[n-2]) - (a1*y[n-1] + a2*y[n-2])
    Result[n] := (b0 * x_n) + (b1 * x_n1) + (b2 * x_n2)
               - (a1 * y_n1) - (a2 * y_n2);

    // Memory shifting — geser state register
    x_n2 := x_n1;
    x_n1 := x_n;
    y_n2 := y_n1;
    y_n1 := Result[n];
  end;
end;

class procedure TFormECGMain.CalcFrequencyResponse(
  b0, b1, b2, a1, a2: Double;
  NumPoints: Integer;
  out FreqArr, MagdBArr: TArray<Double>);
var
  i: Integer;
  w: Double;          // angular frequency (0 .. PI)
  cosW, sinW: Double;
  cos2W, sin2W: Double;
  // Numerator H(z) evaluated on unit circle: B(e^jw)
  numReal, numImag: Double;
  // Denominator H(z) evaluated on unit circle: A(e^jw)
  denReal, denImag: Double;
  magNum, magDen, magH: Double;
begin
  SetLength(FreqArr, NumPoints);
  SetLength(MagdBArr, NumPoints);

  for i := 0 to NumPoints - 1 do
  begin
    // w dari 0 sampai PI (Normalized Frequency)
    w := Pi * i / (NumPoints - 1);
    FreqArr[i] := w / Pi;  // Normalized freq: 0..1 (x pi rad/sample)

    // Hitung cos dan sin untuk z^-1 = e^{-jw}
    cosW  := Cos(w);
    sinW  := Sin(w);
    cos2W := Cos(2.0 * w);
    sin2W := Sin(2.0 * w);

    // Numerator: B(e^jw) = b0 + b1*e^{-jw} + b2*e^{-2jw}
    //   Real part: b0 + b1*cos(w) + b2*cos(2w)
    //   Imag part: -b1*sin(w) - b2*sin(2w)
    numReal := b0 + b1 * cosW  + b2 * cos2W;
    numImag :=    - b1 * sinW  - b2 * sin2W;

    // Denominator: A(e^jw) = 1 + a1*e^{-jw} + a2*e^{-2jw}
    //   Real part: 1 + a1*cos(w) + a2*cos(2w)
    //   Imag part: -a1*sin(w) - a2*sin(2w)
    denReal := 1.0 + a1 * cosW  + a2 * cos2W;
    denImag :=     - a1 * sinW  - a2 * sin2W;

    // |B| dan |A|
    magNum := Sqrt(numReal * numReal + numImag * numImag);
    magDen := Sqrt(denReal * denReal + denImag * denImag);

    // |H(e^jw)| = |B| / |A|
    if magDen > 1E-15 then
      magH := magNum / magDen
    else
      magH := 1E-15;  // hindari division by zero

    // Konversi ke dB: 20*log10(|H|)
    if magH < 1E-15 then
      MagdBArr[i] := -300  // floor value
    else
      MagdBArr[i] := 20.0 * Log10(magH);
  end;
end;


{ ================================================================== }
{  UI / EVENT HANDLERS                                                 }
{ ================================================================== }

procedure TFormECGMain.FormCreate(Sender: TObject);
begin
  FDataLoaded := False;
  FDataCount  := 0;

  // Inisialisasi chart agar tidak 3D
  ChartTime.View3D := False;
  ChartFreq.View3D := False;

  MemoLog.Lines.Clear;
  MemoLog.Lines.Add('========================================');
  MemoLog.Lines.Add('  ECG Signal Filter - Delphi 12 VCL');
  MemoLog.Lines.Add('  IIR Butterworth Lowpass Filter Orde 2');
  MemoLog.Lines.Add('========================================');
  MemoLog.Lines.Add('');
  MemoLog.Lines.Add('Langkah:');
  MemoLog.Lines.Add('  1. Load CSV (MIT-BIH 100.csv)');
  MemoLog.Lines.Add('  2. Sesuaikan koefisien jika perlu');
  MemoLog.Lines.Add('  3. Klik Run Filter');
  MemoLog.Lines.Add('');
  MemoLog.Lines.Add('Default koefisien:');
  MemoLog.Lines.Add('  b = [0.05, 0.10, 0.05]');
  MemoLog.Lines.Add('  a = [1.00, -1.20, 0.40]');

  LabelStatus.Caption := 'Ready — Silakan Load CSV terlebih dahulu';
end;


{ ------------------------------------------------------------------ }
{  LOAD CSV - parsing file MIT-BIH (header kotor)                    }
{ ------------------------------------------------------------------ }

procedure TFormECGMain.BtnLoadCSVClick(Sender: TObject);
var
  SL: TStringList;
  i, count: Integer;
  line: string;
  parts: TArray<string>;
  valX, valY: Double;
begin
  if not OpenDialog1.Execute then
    Exit;

  SL := TStringList.Create;
  try
    SL.LoadFromFile(OpenDialog1.FileName);

    if SL.Count < 2 then
    begin
      ShowMessage('File terlalu pendek atau kosong!');
      Exit;
    end;

    // Abaikan baris pertama (header kotor: 'sample #','MLII','V5')
    count := 0;
    SetLength(FSampleX, SL.Count - 1);
    SetLength(FSignalY, SL.Count - 1);

    for i := 1 to SL.Count - 1 do  // mulai dari baris ke-2
    begin
      line := Trim(SL[i]);
      if line = '' then
        Continue;

      // Split by comma
      parts := line.Split([',']);
      if Length(parts) < 2 then
        Continue;

      // Kolom 0 = nomor sampel, Kolom 1 = sinyal MLII
      valX := StrToFloatDef(Trim(parts[0]), 0.0);
      valY := StrToFloatDef(Trim(parts[1]), 0.0);

      FSampleX[count] := valX;
      FSignalY[count] := valY;
      Inc(count);
    end;

    // Resize ke ukuran aktual
    SetLength(FSampleX, count);
    SetLength(FSignalY, count);
    FDataCount := count;
    FDataLoaded := True;

    // Log hasil
    MemoLog.Lines.Add('');
    MemoLog.Lines.Add('--- LOAD CSV ---');
    MemoLog.Lines.Add(Format('File: %s', [ExtractFileName(OpenDialog1.FileName)]));
    MemoLog.Lines.Add(Format('Jumlah data: %d sampel', [FDataCount]));
    MemoLog.Lines.Add('');
    MemoLog.Lines.Add('5 data pertama:');
    for i := 0 to Min(4, FDataCount - 1) do
      MemoLog.Lines.Add(Format('  x[%d] = %.0f,  y = %.2f',
        [i, FSampleX[i], FSignalY[i]]));
    MemoLog.Lines.Add('...');

    LabelStatus.Caption := Format('Data loaded: %d sampel. Klik Run Filter!', [FDataCount]);

  finally
    SL.Free;
  end;
end;


{ ------------------------------------------------------------------ }
{  RUN FILTER — ambil koefisien, filter sinyal, plot kedua chart       }
{ ------------------------------------------------------------------ }

procedure TFormECGMain.BtnRunFilterClick(Sender: TObject);
var
  b0, b1, b2, a1, a2: Double;
  startIdx, endIdx: Integer;
  i: Integer;
  freqArr, magdBArr: TArray<Double>;
begin
  if not FDataLoaded then
  begin
    ShowMessage('Load data (CSV) terlebih dahulu!');
    Exit;
  end;

  // ---- Ambil koefisien dari TEdit ----
  b0 := StrToFloatDef(EditB0.Text, 0.05);
  b1 := StrToFloatDef(EditB1.Text, 0.10);
  b2 := StrToFloatDef(EditB2.Text, 0.05);
  a1 := StrToFloatDef(EditA1.Text, -1.20);
  a2 := StrToFloatDef(EditA2.Text, 0.40);

  // ---- Ambil range visualisasi ----
  startIdx := StrToIntDef(EditStartSample.Text, 1000);
  endIdx   := StrToIntDef(EditEndSample.Text, 2500);

  // Validasi range
  if startIdx < 0 then startIdx := 0;
  if endIdx >= FDataCount then endIdx := FDataCount - 1;
  if startIdx > endIdx then
  begin
    ShowMessage('Start Sample harus lebih kecil dari End Sample!');
    Exit;
  end;

  MemoLog.Lines.Add('');
  MemoLog.Lines.Add('--- RUN FILTER ---');
  MemoLog.Lines.Add(Format('Koefisien Numerator  : b0=%.4f, b1=%.4f, b2=%.4f', [b0, b1, b2]));
  MemoLog.Lines.Add(Format('Koefisien Denominator: a1=%.4f, a2=%.4f (a0=1)', [a1, a2]));
  MemoLog.Lines.Add(Format('Range plot: [%d .. %d]', [startIdx, endIdx]));
  Application.ProcessMessages;

  // ========================================================
  // STEP 1: Jalankan IIR Filter pada SELURUH data
  // ========================================================
  FFiltered := ApplyIIRFilter(FSignalY, b0, b1, b2, a1, a2);

  MemoLog.Lines.Add(Format('Filter selesai pada %d sampel.', [FDataCount]));

  // ========================================================
  // STEP 2: Plot TChart1 (Time Domain) — hanya range tertentu
  // ========================================================
  SeriesRaw.Clear;
  SeriesFiltered.Clear;

  ChartTime.Title.Text.Clear;
  ChartTime.Title.Text.Add('Time Domain — Raw vs Filtered ECG Signal');
  ChartTime.BottomAxis.Title.Caption := 'Nomor Sampel';
  ChartTime.LeftAxis.Title.Caption   := 'Amplitudo (mV)';

  for i := startIdx to endIdx do
  begin
    SeriesRaw.AddXY(FSampleX[i], FSignalY[i]);
    SeriesFiltered.AddXY(FSampleX[i], FFiltered[i]);
  end;

  MemoLog.Lines.Add(Format('Chart Time Domain: %d titik diplot.', [endIdx - startIdx + 1]));

  // ========================================================
  // STEP 3: Plot TChart2 (Frequency Domain — Bode Plot)
  // ========================================================
  CalcFrequencyResponse(b0, b1, b2, a1, a2, 4096, freqArr, magdBArr);

  SeriesBode.Clear;

  ChartFreq.Title.Text.Clear;
  ChartFreq.Title.Text.Add('Frequency Domain — Bode Plot |H(e^{jw})|');
  ChartFreq.BottomAxis.Title.Caption := 'Normalized Frequency (x pi rad/sample)';
  ChartFreq.LeftAxis.Title.Caption   := 'Magnitude (dB)';

  // Set batas Y agar grafik terlihat rapi
  ChartFreq.LeftAxis.Automatic := False;
  ChartFreq.LeftAxis.Minimum   := -80;
  ChartFreq.LeftAxis.Maximum   := 5;

  for i := 0 to Length(freqArr) - 1 do
    SeriesBode.AddXY(freqArr[i], magdBArr[i]);

  MemoLog.Lines.Add(Format('Bode Plot: %d titik frekuensi dihitung.', [Length(freqArr)]));

  // ========================================================
  // LOG SUMMARY
  // ========================================================
  MemoLog.Lines.Add('');
  MemoLog.Lines.Add('=== RINGKASAN FILTER ===');
  MemoLog.Lines.Add(Format('H(z) = (%.4f + %.4f*z^-1 + %.4f*z^-2) / (1 + (%.4f)*z^-1 + (%.4f)*z^-2)',
    [b0, b1, b2, a1, a2]));
  MemoLog.Lines.Add('');
  MemoLog.Lines.Add('5 sampel pertama (raw -> filtered):');
  for i := 0 to Min(4, FDataCount - 1) do
    MemoLog.Lines.Add(Format('  n=%d : raw=%.2f -> filtered=%.4f',
      [i, FSignalY[i], FFiltered[i]]));
  MemoLog.Lines.Add('');
  MemoLog.Lines.Add('Selesai! Periksa grafik di sebelah kanan.');

  LabelStatus.Caption := 'Filter berhasil diterapkan. Lihat grafik!';
end;

end.
