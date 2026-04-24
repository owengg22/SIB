object FormECGMain: TFormECGMain
  Left = 0
  Top = 0
  Caption = 'ECG Signal Filter - IIR Butterworth Lowpass Filter Orde 2'
  ClientHeight = 850
  ClientWidth = 1300
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object PanelLeft: TPanel
    Left = 0
    Top = 0
    Width = 320
    Height = 850
    Align = alLeft
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    object LabelTitle: TLabel
      Left = 16
      Top = 12
      Width = 288
      Height = 25
      Caption = 'ECG Filter - DSP Experiment'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clNavy
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LabelSubtitle: TLabel
      Left = 16
      Top = 42
      Width = 288
      Height = 15
      Caption = 'IIR Butterworth Lowpass Filter Orde 2'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object Bevel1: TBevel
      Left = 16
      Top = 66
      Width = 288
      Height = 2
    end
    object LabelStatus: TLabel
      Left = 16
      Top = 790
      Width = 288
      Height = 50
      AutoSize = False
      Caption = 'Ready'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsItalic]
      ParentFont = False
      WordWrap = True
    end
    object GroupBoxLoad: TGroupBox
      Left = 16
      Top = 76
      Width = 288
      Height = 60
      Caption = ' Step 1: Load Data '
      TabOrder = 0
      object BtnLoadCSV: TButton
        Left = 12
        Top = 22
        Width = 264
        Height = 30
        Caption = 'Load CSV (MIT-BIH ECG Data)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
        OnClick = BtnLoadCSVClick
      end
    end
    object GroupBoxRange: TGroupBox
      Left = 16
      Top = 144
      Width = 288
      Height = 82
      Caption = ' Step 2: Data Range (Visualisasi) '
      TabOrder = 1
      object LabelStartSample: TLabel
        Left = 12
        Top = 24
        Width = 72
        Height = 15
        Caption = 'Start Sample'
      end
      object LabelEndSample: TLabel
        Left = 12
        Top = 52
        Width = 64
        Height = 15
        Caption = 'End Sample'
      end
      object EditStartSample: TEdit
        Left = 156
        Top = 20
        Width = 120
        Height = 23
        TabOrder = 0
        Text = '1000'
      end
      object EditEndSample: TEdit
        Left = 156
        Top = 48
        Width = 120
        Height = 23
        TabOrder = 1
        Text = '2500'
      end
    end
    object GroupBoxCoeff: TGroupBox
      Left = 16
      Top = 234
      Width = 288
      Height = 260
      Caption = ' Step 3: Koefisien Filter (Eksperimen) '
      TabOrder = 2
      object LabelNumerator: TLabel
        Left = 12
        Top = 24
        Width = 150
        Height = 15
        Caption = 'Numerator / Pembilang:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clNavy
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object LabelB0: TLabel
        Left = 28
        Top = 48
        Width = 13
        Height = 15
        Caption = 'b0'
      end
      object LabelB1: TLabel
        Left = 28
        Top = 76
        Width = 13
        Height = 15
        Caption = 'b1'
      end
      object LabelB2: TLabel
        Left = 28
        Top = 104
        Width = 13
        Height = 15
        Caption = 'b2'
      end
      object LabelDenominator: TLabel
        Left = 12
        Top = 136
        Width = 181
        Height = 15
        Caption = 'Denominator / Penyebut (a0=1):'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clNavy
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object LabelA1: TLabel
        Left = 28
        Top = 160
        Width = 13
        Height = 15
        Caption = 'a1'
      end
      object LabelA2: TLabel
        Left = 28
        Top = 188
        Width = 13
        Height = 15
        Caption = 'a2'
      end
      object EditB0: TEdit
        Left = 156
        Top = 44
        Width = 120
        Height = 23
        TabOrder = 0
        Text = '0.05'
      end
      object EditB1: TEdit
        Left = 156
        Top = 72
        Width = 120
        Height = 23
        TabOrder = 1
        Text = '0.10'
      end
      object EditB2: TEdit
        Left = 156
        Top = 100
        Width = 120
        Height = 23
        TabOrder = 2
        Text = '0.05'
      end
      object EditA1: TEdit
        Left = 156
        Top = 156
        Width = 120
        Height = 23
        TabOrder = 3
        Text = '-1.20'
      end
      object EditA2: TEdit
        Left = 156
        Top = 184
        Width = 120
        Height = 23
        TabOrder = 4
        Text = '0.40'
      end
    end
    object BtnRunFilter: TButton
      Left = 16
      Top = 508
      Width = 288
      Height = 40
      Caption = 'Run Filter && Plot'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -14
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = BtnRunFilterClick
    end
  end
  object PanelRight: TPanel
    Left = 320
    Top = 0
    Width = 980
    Height = 850
    Align = alClient
    BevelOuter = bvNone
    Color = 15790320
    ParentBackground = False
    TabOrder = 1
    object ChartTime: TChart
      Left = 0
      Top = 0
      Width = 980
      Height = 360
      Align = alTop
      Legend.Alignment = laBottom
      Title.Font.Color = clNavy
      Title.Font.Height = -14
      Title.Font.Style = [fsBold]
      Title.Text.Strings = (
        'Time Domain - Raw vs Filtered ECG')
      BottomAxis.Title.Caption = 'Nomor Sampel'
      LeftAxis.Title.Caption = 'Amplitudo (mV)'
      View3D = False
      TabOrder = 0
      DefaultCanvas = 'TGDIPlusCanvas'
      ColorPaletteIndex = 13
      object SeriesRaw: TFastLineSeries
        HoverElement = [heCurrent]
        Title = 'Raw Signal'
        LinePen.Color = clGray
        LinePen.Width = 1
        XValues.Name = 'X'
        XValues.Order = loAscending
        YValues.Name = 'Y'
        YValues.Order = loNone
      end
      object SeriesFiltered: TFastLineSeries
        HoverElement = [heCurrent]
        Title = 'Filtered Signal'
        LinePen.Color = clRed
        LinePen.Width = 2
        XValues.Name = 'X'
        XValues.Order = loAscending
        YValues.Name = 'Y'
        YValues.Order = loNone
      end
    end
    object ChartFreq: TChart
      Left = 0
      Top = 360
      Width = 980
      Height = 300
      Align = alTop
      Legend.Alignment = laBottom
      Title.Font.Color = clNavy
      Title.Font.Height = -14
      Title.Font.Style = [fsBold]
      Title.Text.Strings = (
        'Frequency Response - Bode Plot |H(e^{jw})|')
      BottomAxis.Title.Caption = 'Normalized Frequency (x pi rad/sample)'
      LeftAxis.Automatic = False
      LeftAxis.Maximum = 5.000000000000000000
      LeftAxis.Minimum = -80.000000000000000000
      LeftAxis.Title.Caption = 'Magnitude (dB)'
      View3D = False
      TabOrder = 1
      DefaultCanvas = 'TGDIPlusCanvas'
      ColorPaletteIndex = 13
      object SeriesBode: TFastLineSeries
        HoverElement = [heCurrent]
        Title = 'Magnitude Response'
        LinePen.Color = clBlue
        LinePen.Width = 2
        XValues.Name = 'X'
        XValues.Order = loAscending
        YValues.Name = 'Y'
        YValues.Order = loNone
      end
    end
    object MemoLog: TMemo
      Left = 0
      Top = 660
      Width = 980
      Height = 190
      Align = alClient
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      ReadOnly = True
      ScrollBars = ssVertical
      TabOrder = 2
    end
  end
  object OpenDialog1: TOpenDialog
    Filter = 'CSV Files (*.csv)|*.csv|All Files (*.*)|*.*'
    Title = 'Select ECG Data File (MIT-BIH .csv)'
    Left = 440
    Top = 400
  end
end
