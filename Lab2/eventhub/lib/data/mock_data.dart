/// Локальные демонстрационные данные для статического интерфейса EventHub.
class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.venue,
    required this.dateLabel,
    required this.price,
    required this.description,
  });

  final int id;
  final String title;
  final String category;
  final String venue;
  final String dateLabel;
  final int price;
  final String description;
}

const mockEvents = <Event>[
  Event(
    id: 1,
    title: 'Вечер живой музыки',
    category: 'Музыка',
    venue: 'Artcor, Кишинёв',
    dateLabel: '12 декабря · 19:00',
    price: 180,
    description: 'Местные исполнители, камерная сцена и новые знакомства.',
  ),
  Event(
    id: 2,
    title: 'Городской забег',
    category: 'Спорт',
    venue: 'Парк Валя Морилор',
    dateLabel: '14 декабря · 09:00',
    price: 100,
    description: 'Маршрут на 5 км для участников любого уровня подготовки.',
  ),
  Event(
    id: 3,
    title: 'Выставка молодых художников',
    category: 'Искусство',
    venue: 'Национальный музей искусств',
    dateLabel: '16 декабря · 11:00',
    price: 80,
    description: 'Работы начинающих авторов и разговоры об искусстве.',
  ),
  Event(
    id: 4,
    title: 'Фестиваль уличной еды',
    category: 'Еда',
    venue: 'Площадь Великого Национального Собрания',
    dateLabel: '19 декабря · 12:00',
    price: 0,
    description: 'Локальные кухни, дегустации и встречи с поварами.',
  ),
  Event(
    id: 5,
    title: 'Киновечер под звёздами',
    category: 'Кино',
    venue: 'Дворик Artcor',
    dateLabel: '21 декабря · 20:00',
    price: 120,
    description: 'Показ фильма и обсуждение после сеанса.',
  ),
  Event(
    id: 6,
    title: 'Мастер-класс по керамике',
    category: 'Искусство',
    venue: 'Atelier 34',
    dateLabel: '23 декабря · 15:00',
    price: 250,
    description: 'Создайте собственную чашку под руководством мастера.',
  ),
  Event(
    id: 7,
    title: 'Зимний книжный клуб',
    category: 'Образование',
    venue: 'Библиотека им. Хашдеу',
    dateLabel: '27 декабря · 17:00',
    price: 0,
    description: 'Обсуждаем любимые книги года в дружеской атмосфере.',
  ),
  Event(
    id: 8,
    title: 'Технологический митап',
    category: 'Образование',
    venue: 'Tekwill, Кишинёв',
    dateLabel: '29 декабря · 18:30',
    price: 50,
    description: 'Короткие выступления и обмен опытом в сообществе.',
  ),
];

class Ticket {
  const Ticket({
    required this.id,
    required this.eventId,
    required this.quantity,
  });

  final int id;
  final int eventId;
  final int quantity;

  Event get event => mockEvents.firstWhere((event) => event.id == eventId);

  int get totalPrice => event.price * quantity;
}

const mockTickets = <Ticket>[
  Ticket(id: 101, eventId: 1, quantity: 2),
  Ticket(id: 102, eventId: 3, quantity: 1),
];
