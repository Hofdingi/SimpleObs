unit Model.Document;

{
  Корневая модель документа — точка входа в иерархию моделей.

  Хранит TModelCollection<TParentModel>.
  Благодаря Event Bubbling — любое изменение в любом потомке
  (на любом уровне вложенности) всплывёт сюда.

  ViewModel подписывается именно на DocumentModel и не знает
  о внутренней структуре иерархии.
}

interface

uses
  System.SysUtils,
  Model.Types,
  Model.Base,
  Model.Collection,
  Interfaces.Notify;

type
  TDocumentModel = class(TBaseModel, IDocumentModel)
  private
    FTitle  : string;
    FParents: TModelCollection<IParentModel>;

    procedure SetTitle(const AValue: string);
    function GetTitle: string;
  public
    constructor Create(const ATitle: string = 'Untitled');
    destructor Destroy; override;

    property Title  : string read FTitle write SetTitle;
    property Parents: TModelCollection<IParentModel> read FParents;

    { Хелперы }
    function AddParent(const ATitle: string): IParentModel;
    function ParentCount: Integer;

    { Пакетное обновление всей иерархии }
    procedure BeginBatchUpdate;
    procedure EndBatchUpdate;

    function ToString: string; override;
  end;

implementation

uses
  Model.Parent;

{ TDocumentModel }

constructor TDocumentModel.Create(const ATitle: string);
begin
  inherited Create;
  FTitle   := ATitle;
  FParents := TModelCollection<IParentModel>.Create; // OwnsItems = True

  // Любое изменение вглубь иерархии всплывёт через коллекцию сюда.
  // DocumentModel ретранслирует его своим подписчикам (ViewModel).
  FParents.Subscribe(Self.OnModelChanged);
end;

destructor TDocumentModel.Destroy;
begin
  FParents.Free;
  inherited;
end;

procedure TDocumentModel.SetTitle(const AValue: string);
begin
  if FTitle <> AValue then
  begin
    FTitle := AValue;
    NotifyChanged(ctModified);
  end;
end;

function TDocumentModel.GetTitle: string;
begin
  Result := FTitle;
end;

function TDocumentModel.AddParent(const ATitle: string): IParentModel;
begin
  Result := TParentModel.Create(ATitle);
  FParents.Add(Result);
end;

function TDocumentModel.ParentCount: Integer;
begin
  Result := FParents.Count;
end;

procedure TDocumentModel.BeginBatchUpdate;
begin
  // Блокируем уведомления на уровне DocumentModel.
  // Дочерние модели продолжают генерировать события, но они
  // поглощаются отложенным уведомлением на верхнем уровне.
  BeginUpdate;
end;

procedure TDocumentModel.EndBatchUpdate;
begin
  EndUpdate;
end;

function TDocumentModel.ToString: string;
var
  I: Integer;
  SB: TStringBuilder;
begin
  SB := TStringBuilder.Create;
  try
    SB.AppendLine(Format('=== Document: %s ===', [FTitle]));
    for I := 0 to FParents.Count - 1 do
      SB.Append(FParents[I].ToString);
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

end.
