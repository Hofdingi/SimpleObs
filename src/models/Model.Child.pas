unit Model.Child;

{
  Конечная (листовая) модель в иерархии.
  Хранит бизнес-данные и уведомляет об их изменении через TBaseModel.

  Правило: сеттеры свойств вызывают NotifyChanged.
  TChildModel ничего не знает о родителях — только о своих данных.
}

interface

uses
  System.SysUtils,
  Model.Types,
  Model.Base,
  Interfaces.Notify;

type
  TChildModel = class(TBaseModel, IChildModel)
  private
    FName    : string;
    FValue   : Double;
    FEnabled : Boolean;

    procedure SetName(const AValue: string);
    procedure SetValue(AValue: Double);
    procedure SetEnabled(AValue: Boolean);

    { IChildModel }
    function GetName: string;
    function GetValue: Double;
    function GetEnabled: Boolean;
  public
    constructor Create(const AName: string; AValue: Double = 0);

    property Name   : string  read FName    write SetName;
    property Value  : Double  read FValue   write SetValue;
    property Enabled: Boolean read FEnabled write SetEnabled;

    function ToString: string; override;
  end;

implementation

{ TChildModel }

constructor TChildModel.Create(const AName: string; AValue: Double);
begin
  inherited Create;
  FName    := AName;
  FValue   := AValue;
  FEnabled := True;
end;

procedure TChildModel.SetName(const AValue: string);
begin
  if FName <> AValue then
  begin
    FName := AValue;
    NotifyChanged(ctModified);
  end;
end;

procedure TChildModel.SetValue(AValue: Double);
begin
  if FValue <> AValue then
  begin
    FValue := AValue;
    NotifyChanged(ctModified);
  end;
end;

procedure TChildModel.SetEnabled(AValue: Boolean);
begin
  if FEnabled <> AValue then
  begin
    FEnabled := AValue;
    NotifyChanged(ctModified);
  end;
end;

function TChildModel.GetName: string;
begin
  Result := FName;
end;

function TChildModel.GetValue: Double;
begin
  Result := FValue;
end;

function TChildModel.GetEnabled: Boolean;
begin
  Result := FEnabled;
end;

function TChildModel.ToString: string;
begin
  Result := Format('[Child: %s | Value=%.2f | Enabled=%s]',
    [FName, FValue, BoolToStr(FEnabled, True)]);
end;

end.
