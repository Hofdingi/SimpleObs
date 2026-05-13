unit View.DocumentFrame;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.StdCtrls,
  ViewModel.Document;

type
  TDocumentFrame = class(TFrame)
    pnlTop: TPanel;
    pnlBottom: TPanel;
    tvDocument: TTreeView;
    lblTitle: TLabel;
    edtTitle: TEdit;
    btnSetTitle: TButton;
    btnBatch: TButton;
    btnAddItem: TButton;
    btnAddGroup: TButton;
    mmoLog: TMemo;
  private
    FViewModel: TDocumentViewModel;

    // Вызывается ViewModel когда нужна перерисовка
    procedure InvalidateView;

    // Рендеринг данных из ViewModel в TreeView
    procedure RenderDocument;

    // Обработчики кнопок
    procedure btnSetTitleClick(Sender: TObject);
    procedure btnAddGroupClick(Sender: TObject);
    procedure btnAddItemClick (Sender: TObject);
    procedure btnBatchClick   (Sender: TObject);

    procedure Log(const AMsg: string);
  public
    constructor Create(AOwner: TComponent; AViewModel: TDocumentViewModel);
      reintroduce;
    destructor Destroy; override;
  end;

implementation

{$R *.dfm}

uses
  System.DateUtils, System.StrUtils;

{ TDocumentFrame }

constructor TDocumentFrame.Create(AOwner: TComponent;
  AViewModel: TDocumentViewModel);
begin
  inherited Create(AOwner);

  FViewModel := AViewModel;

  // Регистрируем обработчик перерисовки
  FViewModel.OnViewInvalidate := InvalidateView;

  // Начальная отрисовка
  RenderDocument;
  Log('View инициализирован');
end;

destructor TDocumentFrame.Destroy;
begin
  // Снимаем колбэк, чтобы не получать уведомления после уничтожения View
  FViewModel.OnViewInvalidate := nil;
  inherited;
end;

// ─── Перерисовка ─────────────────────────────────────────────────────────────

procedure TDocumentFrame.InvalidateView;
begin
  // ViewModel вызывает этот метод через колбэк.
  // Здесь можно добавить дебаунсинг, если нужно.
  RenderDocument;
  Log(Format('[%s] View перерисован', [TimeToStr(Now)]));
end;

procedure TDocumentFrame.RenderDocument;
var
  Data  : TDocumentViewData;
  PData : TParentViewData;
  CData : TChildViewData;
  PNode : TTreeNode;
  PI, CI: Integer;
begin
  Data := FViewModel.GetViewData;

  tvDocument.Items.BeginUpdate;
  try
    tvDocument.Items.Clear;

    // Корневой узел = документ
    tvDocument.Items.Add(nil, Format('📄 %s', [Data.Title]));

    for PI := 0 to High(Data.Parents) do
    begin
      PData := Data.Parents[PI];
      PNode := tvDocument.Items.Add(nil,
                 Format('📁 %s (%d)', [PData.Title, Length(PData.Children)]));

      for CI := 0 to High(PData.Children) do
      begin
        CData := PData.Children[CI];
        tvDocument.Items.AddChild(PNode,
          Format('%s %s = %.2f',
            [IfThen(CData.Enabled, '✅', '❌'), CData.Name, CData.Value]));
      end;

      PNode.Expand(False);
    end;
  finally
    tvDocument.Items.EndUpdate;
  end;
end;

// ─── Команды от пользователя ──────────────────────────────────────────────────

procedure TDocumentFrame.btnSetTitleClick(Sender: TObject);
begin
  FViewModel.SetDocumentTitle(edtTitle.Text);
end;

procedure TDocumentFrame.btnAddGroupClick(Sender: TObject);
var
  Title: string;
begin
  Title := Format('Группа %d', [Length(FViewModel.GetViewData.Parents) + 1]);
  // InputBox заменить на реальный диалог в проекте
  FViewModel.AddParent(Title);
end;

procedure TDocumentFrame.btnAddItemClick(Sender: TObject);
var
  ViewData: TDocumentViewData;
  LastPI  : Integer;
begin
  ViewData := FViewModel.GetViewData;
  if Length(ViewData.Parents) = 0 then
  begin
    Log('Сначала добавьте группу');
    Exit;
  end;
  LastPI := High(ViewData.Parents);
  FViewModel.AddChild(LastPI,
    Format('Элемент %d', [Length(ViewData.Parents[LastPI].Children) + 1]),
    Random(100));
end;

procedure TDocumentFrame.btnBatchClick(Sender: TObject);
var
  PI: Integer;
begin
  // Пример пакетного обновления:
  // добавляем много элементов — View перерисовывается ОДИН раз
  FViewModel.BeginBatch;
  try
    Log('BatchUpdate начат...');
    for PI := 0 to 4 do
    begin
      var Parent := FViewModel.AddParent(Format('Batch-группа %d', [PI + 1]));
      var ParentIdx := Length(FViewModel.GetViewData.Parents) - 1;
      FViewModel.AddChild(ParentIdx, 'Alpha', 1.0);
      FViewModel.AddChild(ParentIdx, 'Beta',  2.0);
    end;
  finally
    FViewModel.EndBatch;
    Log('BatchUpdate завершён — одна перерисовка');
  end;
end;

// ─── Лог ─────────────────────────────────────────────────────────────────────

procedure TDocumentFrame.Log(const AMsg: string);
begin
  mmoLog.Lines.Add(AMsg);
end;

end.
