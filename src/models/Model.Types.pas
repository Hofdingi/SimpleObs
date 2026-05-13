unit Model.Types;

{
  Базовые типы и перечисления, используемые во всей архитектуре.
  Этот модуль не имеет зависимостей от других модулей проекта.
}

interface

type
  /// <summary>
  ///   Тип изменения, произошедшего в модели или коллекции.
  /// </summary>
  TChangeType = (
    ctAdded,      // Элемент добавлен в коллекцию
    ctRemoved,    // Элемент удалён из коллекции
    ctModified,   // Состояние элемента изменено
    ctReplaced,   // Элемент заменён другим
    ctCleared     // Коллекция полностью очищена
  );

  /// <summary>
  ///   Обобщённый обработчик уведомления об изменении.
  ///   ASender  — источник изменения (модель, коллекция).
  ///   AChange  — тип произошедшего изменения.
  /// </summary>
  TChangeHandler = procedure(ASender: TObject; AChange: TChangeType) of object;

implementation

end.
