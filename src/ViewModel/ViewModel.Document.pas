unit ViewModel.Document;

{
  ViewModel для документа.

  Ответственности:
    1. Держит ссылку на TDocumentModel.
    2. Подписывается на изменения модели.
    3. При уведомлении — вызывает зарегистрированный обработчик View
       (OnViewInvalidate), инициируя перерисовку.
    4. Предоставляет View готовые данные (не сырые модели).
    5. Принимает команды от View и делегирует их в модель.
}

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Types,
  Interfaces.Notify;

type
  // Данные одного Child для отображения во View
  TChildViewData = record
    Name   : string;
    Value  : Double;
    Enabled: Boolean;
  end;

  // Данные одного Parent для отображения во View
  TParentViewData = record
    Title    : string;
    Children : TArray<TChildViewData>;
  end;

  // Снимок всего документа для View
  TDocumentViewData = record
    Title  : string;
    Parents: TArray<TParentViewData>;
  end;

  TDocumentViewModel = class
  private
    FDocument      : IDocumentModel;
    FOnViewInvalidate: TProc;   // колбэк для View — «перерисуй себя»

    procedure OnModelChanged(ASender: TObject; AChange: TChangeType);
    function  BuildViewData: TDocumentViewData;
  public
    constructor Create(const ADocument: IDocumentModel);
    destructor Destroy; override;

    // View регистрирует свой обработчик перерисовки
    property OnViewInvalidate: TProc read FOnViewInvalidate
                                     write FOnViewInvalidate;

    // View запрашивает снимок данных для отрисовки
    function GetViewData: TDocumentViewData;

    // ─── Команды от View ────────────────────────────────────────────

    procedure SetDocumentTitle(const ATitle: string);

    function  AddParent(const ATitle: string): IParentModel;
    procedure SetParentTitle(AParentIndex: Integer; const ATitle: string);

    function  AddChild(AParentIndex: Integer;
                       const AName: string;
                       AValue: Double = 0): IChildModel;

    procedure SetChildValue(AParentIndex, AChildIndex: Integer; AValue: Double);
    procedure SetChildEnabled(AParentIndex, AChildIndex: Integer; AEnabled: Boolean);
    procedure SetChildName(AParentIndex, AChildIndex: Integer; const AName: string);

    // Пакетное обновление: пока не вызван EndBatch — View не перерисовывается
    procedure BeginBatch;
    procedure EndBatch;
  end;

implementation

uses
  Model.Document,
  Model.Parent,
  Model.Child,
  Model.Collection;

{ TDocumentViewModel }

constructor TDocumentViewModel.Create(const ADocument: IDocumentModel);
begin
  inherited Create;
  FDocument := ADocument;

  // Подписываемся ТОЛЬКО на корневую модель.
  // Все события из глубины иерархии всплывут сюда автоматически.
  FDocument.Subscribe(OnModelChanged);
end;

destructor TDocumentViewModel.Destroy;
begin
  FDocument.Unsubscribe(OnModelChanged);
  inherited;
end;

// ─── Обработчик изменений модели ─────────────────────────────────────────────

procedure TDocumentViewModel.OnModelChanged(ASender: TObject; AChange: TChangeType);
begin
  // Сигнализируем View, что нужна перерисовка.
  // View сам вызовет GetViewData и обновит себя.
  if Assigned(FOnViewInvalidate) then
    FOnViewInvalidate();
end;

// ─── Построение снимка данных для View ───────────────────────────────────────

function TDocumentViewModel.BuildViewData: TDocumentViewData;
var
  PI, CI: Integer;
  Parent: IParentModel;
  Child : IChildModel;
  PData : TParentViewData;
  CData : TChildViewData;
  Doc   : TDocumentModel;
  PC    : TModelCollection<IParentModel>;
  CC    : TModelCollection<IChildModel>;
begin
  Doc := FDocument as TDocumentModel;
  Result.Title   := Doc.Title;
  PC := Doc.Parents;
  SetLength(Result.Parents, PC.Count);

  for PI := 0 to PC.Count - 1 do
  begin
    Parent       := PC[PI];
    PData.Title  := Parent.Title;
    CC := (Parent as TParentModel).Children;
    SetLength(PData.Children, CC.Count);

    for CI := 0 to CC.Count - 1 do
    begin
      Child           := CC[CI];
      CData.Name      := Child.Name;
      CData.Value     := Child.Value;
      CData.Enabled   := Child.Enabled;
      PData.Children[CI] := CData;
    end;

    Result.Parents[PI] := PData;
  end;
end;

function TDocumentViewModel.GetViewData: TDocumentViewData;
begin
  Result := BuildViewData;
end;

// ─── Команды ─────────────────────────────────────────────────────────────────

procedure TDocumentViewModel.SetDocumentTitle(const ATitle: string);
begin
  FDocument.Title := ATitle;
end;

function TDocumentViewModel.AddParent(const ATitle: string): IParentModel;
begin
  Result := (FDocument as TDocumentModel).AddParent(ATitle);
end;

procedure TDocumentViewModel.SetParentTitle(AParentIndex: Integer;
  const ATitle: string);
begin
  (FDocument as TDocumentModel).Parents[AParentIndex].Title := ATitle;
end;

function TDocumentViewModel.AddChild(AParentIndex: Integer;
  const AName: string; AValue: Double): IChildModel;
begin
  Result := ((FDocument as TDocumentModel).Parents[AParentIndex] as TParentModel).AddChild(AName, AValue);
end;

procedure TDocumentViewModel.SetChildValue(AParentIndex, AChildIndex: Integer;
  AValue: Double);
begin
  (((FDocument as TDocumentModel).Parents[AParentIndex] as TParentModel).Children[AChildIndex] as IChildModel).Value := AValue;
end;

procedure TDocumentViewModel.SetChildEnabled(AParentIndex, AChildIndex: Integer;
  AEnabled: Boolean);
begin
  (((FDocument as TDocumentModel).Parents[AParentIndex] as TParentModel).Children[AChildIndex] as IChildModel).Enabled := AEnabled;
end;

procedure TDocumentViewModel.SetChildName(AParentIndex, AChildIndex: Integer;
  const AName: string);
begin
  (((FDocument as TDocumentModel).Parents[AParentIndex] as TParentModel).Children[AChildIndex] as IChildModel).Name := AName;
end;

procedure TDocumentViewModel.BeginBatch;
begin
  (FDocument as TDocumentModel).BeginBatchUpdate;
end;

procedure TDocumentViewModel.EndBatch;
begin
  (FDocument as TDocumentModel).EndBatchUpdate;
end;

end.
