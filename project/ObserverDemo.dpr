program ObserverDemo;

{$APPTYPE CONSOLE}
{$R *.res}

uses
  System.SysUtils,
  Model.Types in '..\src\models\Model.Types.pas',
  Interfaces.Notify in '..\src\interfaces\Interfaces.Notify.pas',
  Model.Base in '..\src\models\Model.Base.pas',
  Model.Collection in '..\src\models\Model.Collection.pas',
  Model.Child in '..\src\models\Model.Child.pas',
  Model.Parent in '..\src\models\Model.Parent.pas',
  Model.Document in '..\src\models\Model.Document.pas',
  ViewModel.Document in '..\src\ViewModel\ViewModel.Document.pas',
  Demo.Main in '..\src\DEMO\Demo.Main.pas';

begin
  try
    RunDemo;
  except
    on E: Exception do
    begin
      Writeln('ОШИБКА: ' + E.Message);
      Readln;
    end;
  end;
end.
