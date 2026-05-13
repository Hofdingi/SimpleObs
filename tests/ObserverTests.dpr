program ObserverTests;

{$APPTYPE CONSOLE}

uses
  TestFramework,
  GUITestRunner,
  TextTestRunner,
  Test.Model.Base in 'Test.Model.Base.pas',
  Test.Model.Collection in 'Test.Model.Collection.pas',
  Model.Base in '..\src\models\Model.Base.pas',
  Model.Collection in '..\src\models\Model.Collection.pas',
  Model.Types in '..\src\models\Model.Types.pas',
  Interfaces.Notify in '..\src\interfaces\Interfaces.Notify.pas';

begin
  if IsConsole then
    TextTestRunner.RunRegisteredTests
  else
    GUITestRunner.RunRegisteredTests;
end.
