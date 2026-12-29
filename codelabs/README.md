# Практические работы по Flutter · Дарчиев Хетаг

Три самостоятельных приложения по [мастер-классам Roman Jaquez](https://romanjustcodes.web.app/#/workshops). В каждом файле есть своя функция `main()`. Интерфейс на английском, как в заданиях.

| Работа | Исходный код | Что проверить |
| --- | --- | --- |
| 2 · Главный экран | [codelab2.dart](lib/codelab2.dart) | Введите `Hawaii` в поиск. Появится Mauna Loa. Добавьте её в закладки и откройте вкладку Tag. |
| 3 · Горы мира | [codelab3.dart](lib/codelab3.dart) | После двухсекундной заставки выберите гору. Откроются фотография, описание, рейтинг, цена и время работы. |
| 4 · Мосты мира | [codelab4.dart](lib/codelab4.dart) | Выберите мост, нажмите на сердце, затем выберите Use Itinerary и Save itinerary. Маршрут появится в профиле. |

Галерея листается пальцем или перетаскиванием мышью. Состояние хранится в памяти и сбрасывается при перезапуске работы. Комментарии видны только в приложении. Цены и рейтинг условные. Кнопка Book Now показывает учебное подтверждение без оплаты и бронирования.

## Запуск в DartPad

1. Откройте нужный файл из таблицы и скопируйте весь код.
2. В [DartPad](https://dartpad.dev/) выберите пример Flutter, замените его код и нажмите **Run**.
3. Для загрузки фотографий нужен интернет. Если источник недоступен, вместо снимка появится значок.

## Запуск с Flutter SDK

Запускайте команды в каталоге `codelabs`, где лежит этот README. Для просмотра всех работ с локальными фотографиями выполните

```sh
flutter pub get
flutter run -d chrome --dart-define=offline=true
```

Чтобы открыть одну работу с сетевыми фотографиями, выберите одну из команд

```sh
flutter run -d chrome -t lib/codelab2.dart
flutter run -d chrome -t lib/codelab3.dart
flutter run -d chrome -t lib/codelab4.dart
```

Проверено на Flutter 3.50.4 и Dart 3.14.4. Тесты проверяют поиск, фильтры, переходы, закладки, учебную бронь, маршруты, комментарии и вёрстку на экранах разного размера.

```sh
flutter analyze
flutter test --dart-define=offline=true
```

## Материалы

- [Главная страница каталога гор](https://romanejaquez.github.io/flutter-codelab2/) и [экран подробностей](https://romanejaquez.github.io/flutter-codelab3/).
- [Каталог мостов](https://romanejaquez.github.io/flutter-codelab-s1/), [карточка моста](https://romanejaquez.github.io/flutter-codelab-s2/) и [заставка](https://romanejaquez.github.io/flutter-codelab-s3/).

Фотографии гор с Wikimedia Commons приведены в том же порядке, что и в приложении. Используются исходные снимки или их уменьшенные версии с сайта. Обрезка по размеру карточки и затемнение выполняются виджетами Flutter.

| Снимок | Автор | Лицензия |
| --- | --- | --- |
| [Semeru](https://commons.wikimedia.org/wiki/File:Semeru.jpg) | Thomas J. Casadevall, USGS | Public domain |
| [Gunung Merbabu](https://commons.wikimedia.org/wiki/File:Gunung_Merbabu.jpg) | Kondephy | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| [Mauna Loa](https://commons.wikimedia.org/wiki/File:Mauna_Loa_from_Mauna_Kea_-_Flickr_-_Joe_Parks.jpg) | Joe Parks | [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) |
| [Vesuvius](https://commons.wikimedia.org/wiki/File:Vesuvius_seen_from_Naples.jpg) | Livioandronico2013 | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| [Popocatépetl](https://commons.wikimedia.org/wiki/File:PopoAmeca2zoom.jpg) | AlejandroLinaresGarcia, обработка Ricraider | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |

Фотографии мостов из задания по [лицензии Pexels](https://www.pexels.com/license/) — [Golden Gate](https://www.pexels.com/photo/260590/), [Manhattan Bridge](https://www.pexels.com/photo/5627275/), [Tower Bridge](https://www.pexels.com/photo/5241381/) и [Harbour Bridge](https://www.pexels.com/photo/1680247/).
