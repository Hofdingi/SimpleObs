unit Test.Model.Collection;

interface

uses
  TestFramework,
  System.SysUtils,
  Model.Base,
  Model.Types,
  Model.Collection,
  Interfaces.Notify;

type
  // Мок-объект для тестирования коллекции
  TMockItem = class(TBaseModel, INotifyChanged)
  public
    procedure Change;
  end;

  TTestModelCollection = class(TTestCase)
  private
    FCollection: TModelCollection<TMockItem>;
    FCallCount: Integer;
    FLastChange: TChangeType;
    procedure MockHandler(ASender: TObject; AChange: TChangeType);
  protected
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure TestAdd;
    procedure TestRemove;
    procedure TestClear;
    procedure TestEventBubbling;
    procedure TestDelete;
    procedure TestMove;
  end;

implementation

{ TMockItem }

procedure TMockItem.Change;
begin
  NotifyChanged(ctModified);
end;

{ TTestModelCollection }

procedure TTestModelCollection.MockHandler(ASender: TObject; AChange: TChangeType);
begin
  Inc(FCallCount);
  FLastChange := AChange;
end;

procedure TTestModelCollection.Setup;
begin
  inherited;
  FCollection := TModelCollection<TMockItem>.Create(True);
  FCollection.Subscribe(MockHandler);
  FCallCount := 0;
end;

procedure TTestModelCollection.TearDown;
begin
  FCollection.Free;
  inherited;
end;

procedure TTestModelCollection.TestAdd;
var
  Item: TMockItem;
begin
  Item := TMockItem.Create;
  FCollection.Add(Item);
  CheckEquals(1, FCollection.Count);
  CheckEquals(1, FCallCount, 'Должно быть уведомление ctAdded');
  Check(FLastChange = ctAdded);
end;

procedure TTestModelCollection.TestRemove;
var
  Item: TMockItem;
begin
  Item := TMockItem.Create;
  FCollection.Add(Item);
  FCallCount := 0;
  
  FCollection.Remove(Item);
  CheckEquals(0, FCollection.Count);
  CheckEquals(1, FCallCount, 'Должно быть уведомление ctRemoved');
  Check(FLastChange = ctRemoved);
end;

procedure TTestModelCollection.TestClear;
begin
  FCollection.Add(TMockItem.Create);
  FCollection.Add(TMockItem.Create);
  FCallCount := 0;
  
  FCollection.Clear;
  CheckEquals(0, FCollection.Count);
  CheckEquals(1, FCallCount, 'Должно быть уведомление ctCleared');
  Check(FLastChange = ctCleared);
end;

procedure TTestModelCollection.TestEventBubbling;
var
  Item: TMockItem;
begin
  Item := TMockItem.Create;
  FCollection.Add(Item);
  FCallCount := 0;
  
  // Изменяем элемент внутри коллекции
  Item.Change;
  
  CheckEquals(1, FCallCount, 'Событие от элемента должно всплыть к коллекции');
  Check(FLastChange = ctModified, 'Тип события должен быть ctModified');
end;

procedure TTestModelCollection.TestDelete;
begin
  FCollection.Add(TMockItem.Create);
  FCallCount := 0;
  
  FCollection.Delete(0);
  CheckEquals(0, FCollection.Count);
  CheckEquals(1, FCallCount);
  Check(FLastChange = ctRemoved);
end;

procedure TTestModelCollection.TestMove;
begin
  FCollection.Add(TMockItem.Create);
  FCollection.Add(TMockItem.Create);
  FCallCount := 0;
  
  FCollection.Move(0, 1);
  CheckEquals(1, FCallCount);
  Check(FLastChange = ctModified);
end;

initialization
  RegisterTest(TTestModelCollection.Suite);
end.
