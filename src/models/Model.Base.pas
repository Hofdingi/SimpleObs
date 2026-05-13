unit Model.Base;

{
  Базовый класс для всех моделей.

  Ответственности:
    - Хранит список подписчиков (TChangeHandler).
    - Рассылает уведомления через NotifyChanged.
    - Поддерживает пакетные обновления через BeginUpdate / EndUpdate,
      чтобы при массовых изменениях не генерировать лавину событий.
}

interface

uses
  System.Generics.Collections,
  Model.Types,
  Interfaces.Notify;

type
  TBaseModel = class(TInterfacedObject, INotifyChanged)
  private
    FHandlers   : TList<TChangeHandler>;
    FUpdateCount: Integer;   // глубина вложенных BeginUpdate
    FPending    : Boolean;   // есть отложенное уведомление?
    FPendingType: TChangeType;
  protected
    /// <summary>
    ///   Рассылает уведомление всем подписчикам.
    ///   Если идёт пакетное обновление — откладывает до EndUpdate.
    /// </summary>
    procedure NotifyChanged(AChangeType: TChangeType = ctModified);
  public
    constructor Create;
    destructor Destroy; override;

    { INotifyChanged }
    procedure Subscribe(const AHandler: TChangeHandler);
    procedure Unsubscribe(const AHandler: TChangeHandler);

    /// <summary>
    ///   Начать пакетное обновление. Все вызовы NotifyChanged внутри
    ///   Begin/EndUpdate будут отложены и схлопнуты в одно уведомление.
    /// </summary>
    procedure BeginUpdate;

    /// <summary>
    ///   Завершить пакетное обновление. Если были отложенные уведомления —
    ///   отправляет одно итоговое.
    /// </summary>
    procedure EndUpdate;
    procedure OnModelChanged(ASender: TObject; AChange: TChangeType); virtual;
  end;

implementation

uses
  System.SysUtils;

{ TBaseModel }

constructor TBaseModel.Create;
begin
  inherited Create;
  FHandlers    := TList<TChangeHandler>.Create;
  FUpdateCount := 0;
  FPending     := False;
  FPendingType := ctModified;
end;

destructor TBaseModel.Destroy;
begin
  FHandlers.Free;
  inherited;
end;

procedure TBaseModel.Subscribe(const AHandler: TChangeHandler);
begin
  if not FHandlers.Contains(AHandler) then
    FHandlers.Add(AHandler);
end;

procedure TBaseModel.Unsubscribe(const AHandler: TChangeHandler);
begin
  FHandlers.Remove(AHandler);
end;

procedure TBaseModel.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TBaseModel.EndUpdate;
begin
  if FUpdateCount = 0 then
    raise EInvalidOpException.Create('EndUpdate без парного BeginUpdate');

  Dec(FUpdateCount);

  // Если счётчик дошёл до нуля и было отложено уведомление — рассылаем
  if (FUpdateCount = 0) and FPending then
  begin
    FPending := False;
    NotifyChanged(FPendingType);
  end;
end;

procedure TBaseModel.NotifyChanged(AChangeType: TChangeType);
var
  Handler: TChangeHandler;
  // Копия списка на случай, если в обработчике произойдёт Unsubscribe
  Snapshot: TArray<TChangeHandler>;
begin
  if FUpdateCount > 0 then
  begin
    // Режим пакетного обновления: откладываем
    FPending     := True;
    FPendingType := AChangeType;   // последний тип «побеждает»
    Exit;
  end;

  // Делаем снимок списка, чтобы безопасно итерировать
  Snapshot := FHandlers.ToArray;
  for Handler in Snapshot do
    Handler(Self, AChangeType);
end;

procedure TBaseModel.OnModelChanged(ASender: TObject; AChange: TChangeType);
begin
  NotifyChanged(AChange);
end;

end.
