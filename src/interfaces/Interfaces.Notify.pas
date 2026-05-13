unit Interfaces.Notify;

{
  Интерфейсы, которым должны удовлетворять все модели.
  Зависит только от Model.Types.
}

interface

uses
  Model.Types;

type
  /// <summary>
  ///   Контракт: объект умеет уведомлять подписчиков об изменении своего
  ///   состояния. Реализуется базовым классом TBaseModel.
  /// </summary>
  INotifyChanged = interface
    ['{3A7F2C10-91BE-4D8A-BC34-F1E8A5D06C72}']
    procedure Subscribe(const AHandler: TChangeHandler);
    procedure Unsubscribe(const AHandler: TChangeHandler);
    procedure BeginUpdate;
    procedure EndUpdate;
  end;

  IChildModel = interface(INotifyChanged)
    ['{B8E7D6C5-A4B3-4C2D-9E1F-0A9B8C7D6E5F}']
    function GetName: string;
    procedure SetName(const AValue: string);
    function GetValue: Double;
    procedure SetValue(AValue: Double);
    function GetEnabled: Boolean;
    procedure SetEnabled(AValue: Boolean);

    property Name: string read GetName write SetName;
    property Value: Double read GetValue write SetValue;
    property Enabled: Boolean read GetEnabled write SetEnabled;
    function ToString: string;
  end;

  IParentModel = interface(INotifyChanged)
    ['{A1B2C3D4-E5F6-4A5B-8C7D-9E0F1A2B3C4D}']
    function GetTitle: string;
    procedure SetTitle(const AValue: string);
    property Title: string read GetTitle write SetTitle;
    function ToString: string;
  end;

  IDocumentModel = interface(INotifyChanged)
    ['{C1D2E3F4-A5B6-4C7D-8E9F-0A1B2C3D4E5F}']
    function GetTitle: string;
    procedure SetTitle(const AValue: string);
    property Title: string read GetTitle write SetTitle;
    function ToString: string;
  end;

implementation

end.
