unit Test.Model.Base;

interface

uses
  TestFramework,
  System.SysUtils,
  Model.Base,
  Model.Types;

type
  // Наследник для доступа к защищенному методу NotifyChanged
  TModelBaseExposed = class(TBaseModel)
  public
    procedure DoNotify(AChange: TChangeType = ctModified);
  end;

  TTestModelBase = class(TTestCase)
  private
    FModel: TModelBaseExposed;
    FCallCount: Integer;
    FLastChange: TChangeType;
    procedure MockHandler(ASender: TObject; AChange: TChangeType);
  protected
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure TestSubscribe;
    procedure TestUnsubscribe;
    procedure TestNotifyChanged;
    procedure TestBeginEndUpdate;
    procedure TestNestedUpdate;
    procedure TestUnsubscribeInsideNotify;
    procedure TestEndUpdateWithoutBegin;
  end;

implementation

{ TModelBaseExposed }

procedure TModelBaseExposed.DoNotify(AChange: TChangeType);
begin
  NotifyChanged(AChange);
end;

{ TTestModelBase }

procedure TTestModelBase.MockHandler(ASender: TObject; AChange: TChangeType);
begin
  Inc(FCallCount);
  FLastChange := AChange;
end;

procedure TTestModelBase.Setup;
begin
  inherited;
  FModel := TModelBaseExposed.Create;
  FCallCount := 0;
end;

procedure TTestModelBase.TearDown;
begin
  FModel.Free;
  inherited;
end;

procedure TTestModelBase.TestSubscribe;
begin
  FModel.Subscribe(MockHandler);
  FModel.DoNotify;
  CheckEquals(1, FCallCount, 'Обработчик должен быть вызван после подписки');
end;

procedure TTestModelBase.TestUnsubscribe;
begin
  FModel.Subscribe(MockHandler);
  FModel.Unsubscribe(MockHandler);
  FModel.DoNotify;
  CheckEquals(0, FCallCount, 'Обработчик не должен вызываться после отписки');
end;

procedure TTestModelBase.TestNotifyChanged;
begin
  FModel.Subscribe(MockHandler);
  FModel.DoNotify(ctAdded);
  CheckEquals(1, FCallCount);
  Check(FLastChange = ctAdded, 'Тип изменения должен быть ctAdded');
end;

procedure TTestModelBase.TestBeginEndUpdate;
begin
  FModel.Subscribe(MockHandler);
  FModel.BeginUpdate;
  FModel.DoNotify(ctAdded);
  FModel.DoNotify(ctModified);
  CheckEquals(0, FCallCount, 'Уведомления должны быть отложены во время BeginUpdate');
  
  FModel.EndUpdate;
  CheckEquals(1, FCallCount, 'Должно быть отправлено только одно уведомление после EndUpdate');
  Check(FLastChange = ctModified, 'Последний тип изменения должен иметь приоритет');
end;

procedure TTestModelBase.TestNestedUpdate;
begin
  FModel.Subscribe(MockHandler);
  FModel.BeginUpdate;
  FModel.BeginUpdate;
  FModel.DoNotify(ctModified);
  FModel.EndUpdate;
  CheckEquals(0, FCallCount, 'Уведомление все еще должно быть отложено после первого EndUpdate');
  
  FModel.EndUpdate;
  CheckEquals(1, FCallCount, 'Уведомление должно быть отправлено после финального EndUpdate');
end;

type
  TUnsubscribeHandlerObj = class
    Model: TBaseModel;
    procedure Handler(ASender: TObject; AChange: TChangeType);
  end;

procedure TUnsubscribeHandlerObj.Handler(ASender: TObject; AChange: TChangeType);
begin
  Model.Unsubscribe(Handler);
end;

procedure TTestModelBase.TestUnsubscribeInsideNotify;
var
  LObj: TUnsubscribeHandlerObj;
begin
  LObj := TUnsubscribeHandlerObj.Create;
  try
    LObj.Model := FModel;
    FModel.Subscribe(LObj.Handler);
    FModel.Subscribe(MockHandler);
    
    FModel.DoNotify(ctModified);
    
    CheckEquals(1, FCallCount, 'MockHandler должен быть вызван, даже если предыдущий обработчик отписался во время итерации');
  finally
    LObj.Free;
  end;
end;

procedure TTestModelBase.TestEndUpdateWithoutBegin;
begin
  try
    FModel.EndUpdate;
    Fail('Должно быть вызвано исключение EInvalidOpException при вызове EndUpdate без BeginUpdate');
  except
    on E: EInvalidOpException do ; // OK
    on E: Exception do 
      Fail('Ожидалось EInvalidOpException, но получено ' + E.ClassName);
  end;
end;

initialization
  RegisterTest(TTestModelBase.Suite);
end.
