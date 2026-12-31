/// Tipos de evento do calendário que o filtro oferece. A chave é a da API.
const calendarCategories = [
  'Balanços',
  'Copom',
  'Fed',
  'Datas-Com',
  'Subscrições',
];

/// O tipo de evento como se escreve na tela.
String calendarCategoryLabel(String category) => switch (category) {
  'Datas-Com' => 'Data-com',
  _ => category,
};
