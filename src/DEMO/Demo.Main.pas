unit Demo.Main;

{
  Консольная демонстрация архитектуры без VCL/FMX.

  Показывает полную цепочку:
    TChildModel → TCollection → TParentModel → TCollection
    → TDocumentModel → TDocumentViewModel → View (колбэк в консоль)

  Для запуска: создать консольный проект, добавить все юниты,
  вызвать RunDemo в DPR-файле.
}

interface

procedure RunDemo;

implementation

uses
  System.SysUtils,
  Model.Types,
  Interfaces.Notify,
  Model.Document,
  Model.Parent,
  Model.Child,
  ViewModel.Document;

// ─── Простой «View» для консоли ──────────────────────────────────────────────

type
  TConsoleView = class
  private
    FViewModel  : TDocumentViewModel;
    FRepaintCount: Integer;

    procedure OnInvalidate;
    procedure Render;
  public
    constructor Create(AViewModel: TDocumentViewModel);
    destructor Destroy; override;
  end;

constructor TConsoleView.Create(AViewModel: TDocumentViewModel);
begin
  inherited Create;
  FViewModel   := AViewModel;
  FRepaintCount := 0;
  FViewModel.OnViewInvalidate := OnInvalidate;
  Writeln('=== ConsoleView создан ===');
  Render;
end;

destructor TConsoleView.Destroy;
begin
  FViewModel.OnViewInvalidate := nil;
  inherited;
end;

procedure TConsoleView.OnInvalidate;
begin
  Inc(FRepaintCount);
  Writeln(Format('[Repaint #%d] ViewModel уведомил View', [FRepaintCount]));
  Render;
end;

procedure TConsoleView.Render;
var
  Data: TDocumentViewData;
  PI, CI: Integer;
begin
  Data := FViewModel.GetViewData;
  Writeln('┌─ Документ: ' + Data.Title);
  for PI := 0 to High(Data.Parents) do
  begin
    Writeln(Format('├── Группа[%d]: %s', [PI, Data.Parents[PI].Title]));
    for CI := 0 to High(Data.Parents[PI].Children) do
    begin
      with Data.Parents[PI].Children[CI] do
        Writeln(Format('│   ├── %s: Value=%.2f Enabled=%s',
          [Name, Value, BoolToStr(Enabled, True)]));
    end;
  end;
  Writeln('└────────────────────────────────');
end;

// ─── Сценарий демонстрации ────────────────────────────────────────────────────

procedure RunDemo;
var
  Document : IDocumentModel;
  VM       : TDocumentViewModel;
  View     : TConsoleView;
  ParentA  : IParentModel;
  Child1   : IChildModel;
begin
  Writeln('');
  Writeln('════════════════════════════════════════');
  Writeln(' Observer / Event Bubbling — Demo       ');
  Writeln('════════════════════════════════════════');

  Document := TDocumentModel.Create('Мой документ');
  VM       := TDocumentViewModel.Create(Document);
  View     := TConsoleView.Create(VM);    // регистрирует колбэк
  try

    // ── Шаг 1: добавляем группу ──────────────────────────────────────
    Writeln(#13#10'[Шаг 1] Добавляем группу "Раздел А"');
    ParentA := VM.AddParent('Раздел А');
    // View должен получить уведомление ctAdded через цепочку:
    // TModelCollection<IParentModel>.NotifyChanged →
    // TDocumentModel.NotifyChanged → TDocumentViewModel.OnModelChanged →
    // TConsoleView.OnInvalidate

    // ── Шаг 2: добавляем детей ───────────────────────────────────────
    Writeln(#13#10'[Шаг 2] Добавляем дочерние элементы');
    VM.AddChild(0, 'Элемент-1', 10.5);
    VM.AddChild(0, 'Элемент-2', 20.0);

    // ── Шаг 3: изменяем значение Child ───────────────────────────────
    Writeln(#13#10'[Шаг 3] Изменяем Value у Элемент-1');
    VM.SetChildValue(0, 0, 99.9);
    // Цепочка:
    // TChildModel.SetValue → NotifyChanged →
    // TModelCollection<IChildModel>.OnItemChanged → NotifyChanged →
    // TParentModel.NotifyChanged (через Subscribe на коллекции) →
    // TModelCollection<IParentModel>.OnItemChanged → NotifyChanged →
    // TDocumentModel.NotifyChanged → VM.OnModelChanged → View.OnInvalidate

    // ── Шаг 4: пакетное обновление ───────────────────────────────────
    Writeln(#13#10'[Шаг 4] BeginBatch — добавляем 3 группы по 2 ребёнка');
    Writeln('Ожидаем ОДИН вызов Repaint после EndBatch');
    VM.BeginBatch;
    try
      VM.AddParent('Раздел Б');
      VM.AddChild(1, 'B-1', 1);
      VM.AddChild(1, 'B-2', 2);

      VM.AddParent('Раздел В');
      VM.AddChild(2, 'В-1', 3);
      VM.AddChild(2, 'В-2', 4);

      VM.AddParent('Раздел Г');
      VM.AddChild(3, 'Г-1', 5);
    finally
      VM.EndBatch;
    end;

    // ── Шаг 5: отключаем элемент ─────────────────────────────────────
    Writeln(#13#10'[Шаг 5] Отключаем Элемент-2 (Enabled := False)');
    VM.SetChildEnabled(0, 1, False);

    // ── Шаг 6: переименование ─────────────────────────────────────────
    Writeln(#13#10'[Шаг 6] Переименовываем документ');
    VM.SetDocumentTitle('Обновлённый документ');

    Writeln(#13#10'════════════════════════════════════════');
    Writeln(Format('Итого перерисовок View: %d', [View.FRepaintCount]));
    Writeln('Без BeginBatch их было бы значительно больше');
    Writeln('════════════════════════════════════════');

  finally
    View.Free;
    VM.Free;
    Document := nil; // Интерфейс
  end;

  Writeln(#13#10'Нажмите Enter для выхода...');
  Readln;
end;

end.
