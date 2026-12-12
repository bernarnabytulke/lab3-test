/// Сутність, що має власний ідентифікатор.
abstract class Entity {
  const Entity();

  String get id;
}

/// Домішка: додає аудиторську мітку будь-якій сутності.
///
/// Обмеження `on Entity` робить дві речі: дозволяє підмішувати домішку лише
/// до нащадків Entity і відкриває доступ до члена [id] усередині домішки.
mixin Auditable on Entity {
  String get auditTag => 'audit:$id';
}
