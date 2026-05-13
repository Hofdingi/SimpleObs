unit Model.Parent;

{
  Промежуточная модель.
  Хранит коллекцию TChildModel и всплывает их события наверх
  благодаря механизму TModelCollection.

  TParentModel сам является TBaseModel, поэтому DocumentModel
  может точно так же подписаться на него через коллекцию.
}

interface

uses
  System.SysUtils,
  Model.Types,
  Model.Base,
  Model.Collection,
  Interfaces.Notify;

type
  TParentModel = class(TBaseModel, IParentModel)
  private
    FTitle   : string;
    FChildren: TModelCollection<IChildModel>;

    procedure SetTitle(const AValue: string);
    function GetTitle: string;
  public
    constructor Create(const ATitle: string);
    destructor Destroy; override;

    { Удобный доступ к коллекции детей }
    property Title   : string read FTitle write SetTitle;
    property Children: TModelCollection<IChildModel> read FChildren;

    { Хелперы для работы с детьми }
    function AddChild(const AName: string; AValue: Double = 0): IChildModel;
    function ChildCount: Integer;

    function ToString: string; override;
  end;

implementation

uses
  Model.Child;

{ TParentModel }

constructor TParentModel.Create(const ATitle: string);
begin
  inherited Create;
  FTitle    := ATitle;
  FChildren := TModelCollection<IChildModel>.Create; // OwnsItems = True

  // Когда что-то изменяется в коллекции детей (или в самих детях),
  // всплываем событие вверх к DocumentModel.
  FChildren.Subscribe(Self.OnModelChanged);
end;

destructor TParentModel.Destroy;
begin
  FChildren.Free;
  inherited;
end;

procedure TParentModel.SetTitle(const AValue: string);
begin
  if FTitle <> AValue then
  begin
    FTitle := AValue;
    NotifyChanged(ctModified);
  end;
end;

function TParentModel.GetTitle: string;
begin
  Result := FTitle;
end;

function TParentModel.AddChild(const AName: string; AValue: Double): IChildModel;
begin
  Result := TChildModel.Create(AName, AValue);
  FChildren.Add(Result);
end;

function TParentModel.ChildCount: Integer;
begin
  Result := FChildren.Count;
end;

function TParentModel.ToString: string;
var
  I: Integer;
  SB: TStringBuilder;
begin
  SB := TStringBuilder.Create;
  try
    SB.AppendLine(Format('[Parent: %s | Children: %d]', [FTitle, FChildren.Count]));
    for I := 0 to FChildren.Count - 1 do
      SB.AppendLine('  ' + FChildren[I].ToString);
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

end.
