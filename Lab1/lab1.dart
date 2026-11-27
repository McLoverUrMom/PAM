// PAM, лабораторная работа № 1: упражнения E1–E6.
// Запуск: dart run lab1.dart

// E1. int.tryParse возвращает null при ошибке; ?? подставляет fallback.
int parseOrDefault(String? input, int fallback) =>
    int.tryParse(input ?? '') ?? fallback;

// E2. Только методы коллекций, без циклов for/while.
double promotedAverage(List<int> grades) {
  final passed = grades.where((grade) => grade >= 5).toList();
  if (passed.isEmpty) return 0.0;
  final sum = passed.fold<int>(0, (total, grade) => total + grade);
  return sum / passed.length;
}

// E3. Позиционный и именованные параметры со значениями по умолчанию.
String formatPrice(double amount, {String currency = 'MDL', int decimals = 2}) =>
    '${amount.toStringAsFixed(decimals)} $currency';

// E4. Два студента равны, если совпадают оба поля.
class Student {
  final String name;
  final String group;

  const Student(this.name, this.group);
  const Student.guest() : name = 'Guest', group = '—';

  @override
  String toString() => 'Student($name, $group)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Student && other.name == name && other.group == group;

  @override
  int get hashCode => Object.hash(name, group);
}

// E5. Один mixin выводит имя класса, который его использует.
mixin Loggable {
  void log(String msg) => print('[$runtimeType] $msg');
}

class CartService with Loggable {
  void addItem(String item) => log('товар добавлен: $item');
}

class AuthService with Loggable {
  void login(String username) => log('пользователь вошёл: $username');
}

// E6. Future завершается примерно через две секунды.
Future<String> fetchProfile(String username) async {
  await Future.delayed(const Duration(seconds: 2));
  return 'Профиль: $username, группа TI-231, решено упражнений: 42';
}

Future<void> main() async {
  print('E1 — null safety');
  print("parseOrDefault('42', 0) = ${parseOrDefault('42', 0)}");
  print("parseOrDefault('abc', 0) = ${parseOrDefault('abc', 0)}");
  print('parseOrDefault(null, 7) = ${parseOrDefault(null, 7)}');
  print("parseOrDefault('7.5', -1) = ${parseOrDefault('7.5', -1)}");

  print('\nE2 — коллекции');
  print('promotedAverage([9, 4, 7, 10, 3, 5]) = '
      '${promotedAverage([9, 4, 7, 10, 3, 5])}');
  print('promotedAverage([10, 10, 9]) = '
      '${promotedAverage([10, 10, 9])}');
  print('promotedAverage([3, 4, 2]) = '
      '${promotedAverage([3, 4, 2]).toStringAsFixed(1)}');

  print('\nE3 — параметры функции');
  print("formatPrice(12.5) = ${formatPrice(12.5)}");
  print("formatPrice(12.5, currency: 'MDL') = "
      "${formatPrice(12.5, currency: 'MDL')}");
  print("formatPrice(99.999, currency: 'EUR') = "
      "${formatPrice(99.999, currency: 'EUR')}");
  print("formatPrice(7.5, currency: 'USD', decimals: 1) = "
      "${formatPrice(7.5, currency: 'USD', decimals: 1)}");

  print('\nE4 — класс Student');
  print(Student('Ana Rusu', 'TI-231'));
  print(Student.guest());
  print(Student('Ana Rusu', 'TI-231') == Student('Ana Rusu', 'TI-231'));
  print({Student('Ana Rusu', 'TI-231'), Student('Ana Rusu', 'TI-231')}.length);

  print('\nE5 — mixin Loggable');
  CartService().addItem('Paracetamol');
  AuthService().login('ana.rusu');

  print('\nE6 — async/await');
  print('Загружается профиль пользователя ana.rusu...');
  print(await fetchProfile('ana.rusu'));
  print('Готово.');
}