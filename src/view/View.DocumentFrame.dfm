object DocumentFrame: TDocumentFrame
  Left = 0
  Top = 0
  Width = 640
  Height = 480
  TabOrder = 0
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 640
    Height = 41
    Align = alTop
    Caption = 'pnlTop'
    TabOrder = 0
    ExplicitLeft = 448
    ExplicitTop = 208
    ExplicitWidth = 185
    object lblTitle: TLabel
      Left = 1
      Top = 1
      Width = 112
      Height = 39
      Align = alLeft
      Caption = 'lblTitle'
    end
    object edtTitle: TEdit
      Left = 113
      Top = 1
      Width = 415
      Height = 39
      Align = alClient
      TabOrder = 0
      Text = 'edtTitle'
      ExplicitWidth = 304
    end
    object btnSetTitle: TButton
      Left = 528
      Top = 1
      Width = 111
      Height = 39
      Align = alRight
      Caption = 'btnSetTitle'
      TabOrder = 1
    end
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 328
    Width = 640
    Height = 152
    Align = alBottom
    Caption = 'pnlBottom'
    TabOrder = 1
    object btnBatch: TButton
      Left = 414
      Top = 1
      Width = 75
      Height = 150
      Align = alRight
      Caption = 'btnBatch'
      TabOrder = 0
      ExplicitLeft = 336
      ExplicitTop = 6
      ExplicitHeight = 25
    end
    object btnAddItem: TButton
      Left = 489
      Top = 1
      Width = 75
      Height = 150
      Align = alRight
      Caption = 'btnAddItem'
      TabOrder = 1
      ExplicitLeft = 432
      ExplicitTop = 6
      ExplicitHeight = 25
    end
    object btnAddGroup: TButton
      Left = 564
      Top = 1
      Width = 75
      Height = 150
      Align = alRight
      Caption = 'btnAddGroup'
      TabOrder = 2
      ExplicitLeft = 528
      ExplicitTop = 6
      ExplicitHeight = 25
    end
    object mmoLog: TMemo
      Left = 1
      Top = 1
      Width = 413
      Height = 150
      Align = alClient
      Lines.Strings = (
        'Memo1')
      TabOrder = 3
      ExplicitLeft = 176
      ExplicitTop = -48
      ExplicitWidth = 185
      ExplicitHeight = 89
    end
  end
  object tvDocument: TTreeView
    Left = 0
    Top = 41
    Width = 640
    Height = 287
    Align = alClient
    Indent = 19
    TabOrder = 2
    ExplicitLeft = 216
    ExplicitTop = 136
    ExplicitWidth = 121
    ExplicitHeight = 97
  end
end
