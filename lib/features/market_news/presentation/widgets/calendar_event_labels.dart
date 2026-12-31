/// A situação da data de um evento, a partir do `confirmation` da API.
String calendarConfirmation(String value) => switch (value) {
  'scheduled' => 'Agendado',
  'estimated' => 'Estimativa',
  _ => 'A confirmar',
};
