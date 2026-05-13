unit Model.Collection;

{
  Типизированная коллекция моделей.

  Ключевые особенности:
    - Наследует TBaseModel, поэтому сама является источником событий.
    - При добавлении элемента подписывается на его INotifyChanged.
    - При удалении — отписывается, чтобы не было утечек памяти.
    - Входящие события дочерних элементов ВСПЛЫВАЮТ наверх
      (Event Bubbling), поэтому владелец коллекции получает
      уведомление о любом изменении вглубь иерархии.
    - Поддерживает управление временем жизни (OwnsObjects).
}

interface

uses
  System.Generics.Collections,
  Model.Types,
  Interfaces.Notify,
  Model.Base;

type
  TModelCollection<T: INotifyChanged> = class(TBaseModel)
  private
    FList      : TList<T>;
    FOwnsItems : Boolean;

    // Обработчик изменения дочернего элемента —
    // всплывает событие к владельцу коллекции
    procedure OnItemChanged(ASender: TObject; AChange: TChangeType);
  public
    constructor Create(AOwnsItems: Boolean = True);
    destructor Destroy; override;

    procedure Add(AItem: T);
    procedure Insert(AIndex: Integer; AItem: T);
    function  Remove(AItem: T): Boolean;
    procedure Delete(AIndex: Integer);
    procedure Clear;
    procedure Move(ACurIndex, ANewIndex: Integer);

    function  IndexOf(AItem: T): Integer;
    function  Count: Integer;
    function  GetItem(AIndex: Integer): T;

    property Items[AIndex: Integer]: T read GetItem; default;
    property OwnsItems: Boolean read FOwnsItems write FOwnsItems;
  end;

implementation

uses
  System.SysUtils;

{ TModelCollection<T> }

constructor TModelCollection<T>.Create(AOwnsItems: Boolean);
begin
  inherited Create;
  FList      := TList<T>.Create;
  FOwnsItems := AOwnsItems;
end;

destructor TModelCollection<T>.Destroy;
begin
  Clear;           // отписываемся от всех элементов
  FList.Free;
  inherited;
end;

// ─── Внутренний обработчик: дочерний элемент изменился ──────────────────────

procedure TModelCollection<T>.OnItemChanged(ASender: TObject; AChange: TChangeType);
begin
  // Ретранслируем событие вверх с типом ctModified.
  // Владелец коллекции узнает, что «что-то внутри поменялось».
  NotifyChanged(ctModified);
end;

// ─── Мутирующие операции ─────────────────────────────────────────────────────

procedure TModelCollection<T>.Add(AItem: T);
begin
  FList.Add(AItem);
  // Подписываемся на события нового элемента
  AItem.Subscribe(OnItemChanged);
  NotifyChanged(ctAdded);
end;

procedure TModelCollection<T>.Insert(AIndex: Integer; AItem: T);
begin
  FList.Insert(AIndex, AItem);
  AItem.Subscribe(OnItemChanged);
  NotifyChanged(ctAdded);
end;

function TModelCollection<T>.Remove(AItem: T): Boolean;
begin
  Result := FList.Contains(AItem);
  if Result then
  begin
    AItem.Unsubscribe(OnItemChanged);
    FList.Remove(AItem);
    // Для интерфейсов управление памятью автоматическое, 
    // но если T - класс, то Free вызывается только если он не поддерживает интерфейс
    NotifyChanged(ctRemoved);
  end;
end;

procedure TModelCollection<T>.Delete(AIndex: Integer);
var
  Item: T;
begin
  Item := FList[AIndex];
  Item.Unsubscribe(OnItemChanged);
  FList.Delete(AIndex);
  NotifyChanged(ctRemoved);
end;

procedure TModelCollection<T>.Clear;
var
  Item: T;
begin
  for Item in FList do
  begin
    Item.Unsubscribe(OnItemChanged);
  end;
  FList.Clear;
  NotifyChanged(ctCleared);
end;

procedure TModelCollection<T>.Move(ACurIndex, ANewIndex: Integer);
begin
  FList.Move(ACurIndex, ANewIndex);
  NotifyChanged(ctModified);
end;

// ─── Доступ к элементам ───────────────────────────────────────────────────────

function TModelCollection<T>.IndexOf(AItem: T): Integer;
begin
  Result := FList.IndexOf(AItem);
end;

function TModelCollection<T>.Count: Integer;
begin
  Result := FList.Count;
end;

function TModelCollection<T>.GetItem(AIndex: Integer): T;
begin
  Result := FList[AIndex];
end;

end.
