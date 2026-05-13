program MvvmObserverVCL;

uses
  Vcl.Forms,
  Model.Types in '..\src\models\Model.Types.pas',
  Interfaces.Notify in '..\src\interfaces\Interfaces.Notify.pas',
  Model.Base in '..\src\models\Model.Base.pas',
  Model.Collection in '..\src\models\Model.Collection.pas',
  Model.Child in '..\src\models\Model.Child.pas',
  Model.Parent in '..\src\models\Model.Parent.pas',
  Model.Document in '..\src\models\Model.Document.pas',
  ViewModel.Document in '..\src\ViewModel\ViewModel.Document.pas',
  View.DocumentFrame in '..\src\view\View.DocumentFrame.pas' {DocumentFrame: TFrame},
  Demo.Main in '..\src\DEMO\Demo.Main.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Run;
end.
