// Дарчиев Хетаг • Кодлаб 3 • Mounts of the World
// https://romanejaquez.github.io/flutter-codelab3/

import 'dart:ui' show PointerDeviceKind;
// Этот импорт работает и в версиях Flutter до выделения material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

// В DartPad загружаем фото по ссылкам. В архиве доступен режим offline.
const offline = bool.fromEnvironment('offline');

// Горизонтальные списки можно листать и мышью, и пальцем.
class TravelScroll extends MaterialScrollBehavior {
  const TravelScroll();
  @override
  Set<PointerDeviceKind> get dragDevices =>
      {...super.dragDevices, PointerDeviceKind.mouse};
}

const coral = Color(0xFFFF5656);
const ink = Color(0xFF202230);
const red = Color(0xFFC53642);

class MountModel {
  const MountModel(this.id, this.name, this.location, this.description,
      this.categories, this.url);
  final String id, name, location, description, url;
  final List<String> categories;
}

// Фотографии Wikimedia Commons. Авторы и лицензии указаны в README.
const mounts = [
  MountModel(
      'semeru',
      'Mount Semeru',
      'East Java',
      'Above the forests of East Java, Semeru rises to a nearly perfect cone. '
          'It is the highest peak on Java. A narrow plume of ash often marks its summit.',
      ['Mountain', 'Forest', 'Volcano'],
      'https://upload.wikimedia.org/wikipedia/commons/1/12/Semeru.jpg'),
  MountModel(
      'merbabu',
      'Mount Merbabu',
      'Central Java',
      'Broad grassy ridges lead up the slopes of Merbabu. Across the valley, '
          'the steeper cone of Mount Merapi stands above the fields of Central Java.',
      ['Mountain', 'Forest', 'Hiking', 'Volcano'],
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/Gunung_Merbabu.jpg/960px-Gunung_Merbabu.jpg'),
  MountModel(
      'maunaloa',
      'Mauna Loa',
      'Hawaii',
      'Mauna Loa is one of five volcanoes that make up the island of Hawaii. '
          'Many layers of lava have built a broad, gently sloping shield that '
          'stretches from the coast to a summit above the clouds.',
      ['Mountain', 'Beach', 'Hiking', 'Volcano', 'Island'],
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/'
          'Mauna_Loa_from_Mauna_Kea_-_Flickr_-_Joe_Parks.jpg/'
          '960px-Mauna_Loa_from_Mauna_Kea_-_Flickr_-_Joe_Parks.jpg'),
  MountModel(
      'vesuvius',
      'Mount Vesuvius',
      'Italy',
      'Vesuvius overlooks the Bay of Naples. The curved ridge of Monte Somma '
          'surrounds part of the younger cone. Pompeii and Herculaneum lie near '
          'the foot of the volcano.',
      ['Mountain', 'Beach', 'Hiking', 'Volcano'],
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/Vesuvius_seen_from_Naples.jpg/960px-Vesuvius_seen_from_Naples.jpg'),
  MountModel(
      'popo',
      'Popocatépetl',
      'Mexico',
      'Popocatépetl rises between the valleys of Mexico and Puebla. Its name '
          'comes from Nahuatl and means “smoking mountain”. The neighboring peak '
          'is Iztaccíhuatl.',
      ['Mountain', 'Forest', 'Volcano'],
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/PopoAmeca2zoom.jpg/960px-PopoAmeca2zoom.jpg'),
];

const categories = {
  'Mountain': Icons.terrain,
  'Forest': Icons.park,
  'Beach': Icons.beach_access,
  'Hiking': Icons.directions_walk,
  'Volcano': Icons.volcano,
  'Island': Icons.water,
};
const tabs = {
  'Home': Icons.home_rounded,
  'Explore': Icons.explore_outlined,
  'Tag': Icons.bookmark_border,
  'Profile': Icons.person_outline
};

void main() => runApp(const MountsApp());

class MountsApp extends StatelessWidget {
  const MountsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Mounts of the World',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const TravelScroll(),
        theme: ThemeData(
          colorScheme:
              ColorScheme.fromSeed(seedColor: coral).copyWith(primary: red),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: coral,
              scrolledUnderElevation: 0,
              centerTitle: true),
          inputDecorationTheme: const InputDecorationTheme(
              filled: true,
              fillColor: Color(0xFFF2F3F6),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none)),
        ),
        home: const SplashPage(),
      );
}

// Таймер создаётся один раз. После перехода кнопка «Назад» не вернёт заставку.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LandingPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: coral,
        body:
            Stack(alignment: Alignment.center, fit: StackFit.expand, children: [
          Icon(Icons.terrain, color: Colors.white, size: 96),
          Align(
              alignment: Alignment(0, .78),
              child: CircularProgressIndicator(
                  color: Colors.white, semanticsLabel: 'Loading mountains'))
        ]),
      );
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});
  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final search = TextEditingController();
  final saved = <String>{};
  int tab = 0;
  bool showMore = false;
  String? category;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  // Все фильтры применяются к исходному списку и не меняют его.
  List<MountModel> get visible {
    final query = search.text.trim().toLowerCase();
    final list = mounts
        .where((m) =>
            (tab != 2 || saved.contains(m.id)) &&
            (category == null || m.categories.contains(category)) &&
            '${m.name} ${m.location}'.toLowerCase().contains(query))
        .toList();
    if (tab == 1) list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  void select(int index) {
    FocusScope.of(context).unfocus();
    setState(() {
      tab = index;
      category = null;
      search.clear();
    });
  }

  void toggle(MountModel m) => setState(() {
        if (!saved.add(m.id)) saved.remove(m.id);
      });

  void open(MountModel m) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => DetailsPage(m,
            saved: saved.contains(m.id), onSave: () => toggle(m))));
  }

  Future<void> filters() async {
    final choice = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
              for (final name in ['All', ...categories.keys])
                ListTile(
                    leading: Icon(categories[name] ?? Icons.apps),
                    title: Text(name),
                    selected: (category ?? 'All') == name,
                    onTap: () => Navigator.pop(context, name)),
            ])));
    if (mounted && choice != null) {
      setState(() {
        category = choice == 'All' ? null : choice;
        if (category != null && !categories.keys.take(4).contains(category)) {
          showMore = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Icon(Icons.terrain, size: 38), actions: [
          IconButton(
              tooltip: 'Bookmarks',
              onPressed: () => select(2),
              icon:
                  Icon(saved.isEmpty ? Icons.bookmark_border : Icons.bookmark))
        ]),
        drawer: Drawer(
            child: SafeArea(
                child: ListView(children: [
          const DrawerHeader(
              decoration: BoxDecoration(color: coral),
              child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Icon(Icons.terrain, size: 78, color: Colors.white))),
          for (final (i, entry) in tabs.entries.indexed)
            ListTile(
                leading: Icon(entry.value),
                title: Text(entry.key),
                selected: tab == i,
                onTap: () {
                  Navigator.pop(context);
                  select(i);
                }),
        ]))),
        bottomNavigationBar: AppBottomBar(selected: tab, onSelect: select),
        body: SafeArea(
            top: false,
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 950),
                    child: tab == 3 ? profile() : catalog()))),
      );

  Widget profile() => ListView(padding: const EdgeInsets.all(24), children: [
        const AppHeader(),
        const SizedBox(height: 32),
        const Text('My collection',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
        ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.bookmark, color: coral),
            title: Text('Saved mountains (${saved.length})'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => select(2)),
        ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.terrain, color: coral),
            title: const Text('All mountains'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => select(0)),
      ]);

  Widget catalog() {
    final items = visible;
    final cardHeight =
        (MediaQuery.sizeOf(context).height * .32).clamp(222.0, 350.0);
    return ListView(
        key: ValueKey(tab),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(top: 14, bottom: 20),
        children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tab == 0) ...[
                      const AppHeader(),
                      const SizedBox(height: 22)
                    ],
                    Text(['Discover', 'Explore A–Z', 'Saved mountains'][tab],
                        style: const TextStyle(
                            fontSize: 28,
                            letterSpacing: -.8,
                            fontWeight: FontWeight.w900,
                            color: ink)),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: TextField(
                              controller: search,
                              onChanged: (_) => setState(() {}),
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                  hintText: 'Search',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: search.text.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'Clear search',
                                          icon: const Icon(Icons.close),
                                          onPressed: () =>
                                              setState(search.clear))))),
                      const SizedBox(width: 12),
                      IconButton.filled(
                          tooltip: 'Filter by category',
                          onPressed: filters,
                          style: IconButton.styleFrom(
                              backgroundColor: coral,
                              foregroundColor: Colors.white,
                              fixedSize: const Size.square(54),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14))),
                          icon: const Icon(Icons.tune)),
                    ]),
                  ])),
          const SizedBox(height: 22),
          SizedBox(
              height: cardHeight,
              child: items.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(tab == 2 && saved.isEmpty
                          ? 'No saved mountains yet'
                          : 'No matches'),
                      TextButton(
                          onPressed: () =>
                              select(tab == 2 && saved.isEmpty ? 0 : tab),
                          child: Text(tab == 2 && saved.isEmpty
                              ? 'Discover mountains'
                              : 'Clear filters')),
                    ]))
                  : ListView.separated(
                      key: ValueKey((tab, category, search.text)),
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      itemCount: items.length,
                      separatorBuilder: (_, i) => const SizedBox(width: 14),
                      itemBuilder: (_, i) {
                        final m = items[i];
                        return MountCard(m,
                            saved: saved.contains(m.id),
                            onTap: () => open(m),
                            onSave: () => toggle(m));
                      })),
          Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 12, 4),
              child: Row(children: [
                const Expanded(
                    child: Text('Category',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: ink))),
                TextButton(
                    onPressed: () => setState(() {
                          showMore = !showMore;
                          if (!showMore &&
                              !categories.keys.take(4).contains(category))
                            category = null;
                        }),
                    child: Text(showMore ? 'See Less' : 'See More')),
              ])),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: LayoutBuilder(builder: (_, size) {
                final width = ((size.maxWidth - 24) / 4).clamp(60.0, 112.0);
                return Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final c in categories.entries
                      .take(showMore ? categories.length : 4))
                    Semantics(
                        selected: category == c.key,
                        child: Material(
                            color: category == c.key
                                ? const Color(0xFFFFECEC)
                                : Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                                side: BorderSide(
                                    color: category == c.key
                                        ? coral
                                        : const Color(0xFFE7E8ED))),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                                onTap: () => setState(() => category =
                                    category == c.key ? null : c.key),
                                child: SizedBox(
                                    width: width,
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14, horizontal: 3),
                                        child: Column(children: [
                                          Icon(c.value, color: coral, size: 27),
                                          const SizedBox(height: 7),
                                          FittedBox(
                                              child: Text(c.key,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 12))),
                                        ])))))),
                ]);
              })),
        ]);
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});
  @override
  Widget build(BuildContext context) => const Row(children: [
        CircleAvatar(
            radius: 24,
            backgroundColor: Color(0xFFFFE7E7),
            foregroundColor: red,
            child: Text('HD', style: TextStyle(fontWeight: FontWeight.w800))),
        SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Hello, Hetag',
              style: TextStyle(
                  color: ink, fontWeight: FontWeight.bold, fontSize: 16)),
          Text('Good Morning', style: TextStyle(color: red, fontSize: 13)),
        ])),
      ]);
}

const shade = BoxDecoration(
    gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x46000000), Colors.transparent, Color(0xDC090A16)],
        stops: [0, .38, 1]));

class MountCard extends StatelessWidget {
  const MountCard(this.place,
      {super.key,
      required this.saved,
      required this.onTap,
      required this.onSave});
  final MountModel place;
  final bool saved;
  final VoidCallback onTap, onSave;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: (MediaQuery.sizeOf(context).width * .41).clamp(150.0, 220.0),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Stack(fit: StackFit.expand, children: [
            PlacePhoto(place),
            const DecoratedBox(decoration: shade),
            Positioned(
                left: 14,
                right: 14,
                bottom: 18,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(place.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.15)),
                      const SizedBox(height: 5),
                      Text(place.location,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.white)),
                    ])),
            Material(color: Colors.transparent, child: InkWell(onTap: onTap)),
            Positioned(
                right: 6,
                top: 6,
                child: IconButton(
                    tooltip:
                        saved ? 'Remove ${place.name}' : 'Save ${place.name}',
                    color: Colors.white,
                    style:
                        IconButton.styleFrom(backgroundColor: Colors.black26),
                    icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border,
                        size: 21),
                    onPressed: onSave)),
          ])));
}

class AppBottomBar extends StatelessWidget {
  const AppBottomBar(
      {super.key, required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) => Material(
      shape: const Border(top: BorderSide(color: Color(0xFFEDEEF2))),
      color: Colors.white,
      child: SafeArea(
          top: false,
          child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final (i, t) in tabs.entries.indexed)
                      if (selected == i)
                        Flexible(
                            flex: 2,
                            child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                    backgroundColor: coral,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    minimumSize: const Size(0, 46)),
                                onPressed: () => onSelect(i),
                                icon: Icon(t.value),
                                label: FittedBox(child: Text(t.key))))
                      else
                        IconButton(
                            tooltip: t.key,
                            icon: Icon(t.value, color: const Color(0xFF818596)),
                            onPressed: () => onSelect(i)),
                  ]))));
}

class PlacePhoto extends StatelessWidget {
  const PlacePhoto(this.place, {super.key});
  final MountModel place;
  @override
  Widget build(BuildContext context) {
    final ImageProvider provider = offline
        ? AssetImage('assets/${place.id}.jpg')
        : NetworkImage(place.url);
    return Image(
        image: provider,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, error, stack) => const ColoredBox(
            color: Color(0xFF52657B),
            child: Center(
                child: Icon(Icons.terrain, size: 56, color: Colors.white54))));
  }
}

class DetailsPage extends StatefulWidget {
  const DetailsPage(this.place,
      {super.key, required this.saved, required this.onSave});
  final MountModel place;
  final bool saved;
  final VoidCallback onSave;
  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  late bool saved = widget.saved;
  bool booked = false;

  void booking() async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: Text(widget.place.name),
                content: Text(booked
                    ? 'Remove this entry from your demo bookings?'
                    : 'Demo booking · 1 visitor · \$12\nNo payment or reservation will be made.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Back')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(booked ? 'Remove' : 'Confirm')),
                ]));
    if (ok == true && mounted) setState(() => booked = !booked);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.place;
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: ListView(padding: EdgeInsets.zero, children: [
                SizedBox(
                    height: (size.height * .50).clamp(245.0, 510.0),
                    child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(34)),
                        child: Stack(fit: StackFit.expand, children: [
                          PlacePhoto(m),
                          const DecoratedBox(decoration: shade),
                          Positioned(
                              left: 26,
                              bottom: 28,
                              right: 20,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            fontSize: 32,
                                            height: 1.15)),
                                    const SizedBox(height: 4),
                                    Text(m.location,
                                        style: const TextStyle(
                                            fontSize: 19, color: Colors.white)),
                                  ])),
                          Align(
                              alignment: Alignment.topCenter,
                              child: AppBar(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  title: const Icon(Icons.terrain, size: 38),
                                  actions: [
                                    IconButton(
                                        tooltip: 'Photo credits',
                                        icon:
                                            const Icon(Icons.pending, size: 30),
                                        onPressed: () => showDialog<void>(
                                            context: context,
                                            builder: (context) =>
                                                AlertDialog(
                                                    title: const Text(
                                                        'Wikimedia Commons'),
                                                    content:
                                                        Text(credits[m.id]!),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                  context),
                                                          child: const Text(
                                                              'Close'))
                                                    ])))
                                  ])),
                        ]))),
                const DetailsRatingBar(),
                Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                    child: Text('About ${m.name}',
                        style: const TextStyle(
                            color: ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w800))),
                Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
                    child: Text(m.description,
                        style: const TextStyle(
                            color: Color(0xFF515563),
                            fontSize: 15,
                            height: 1.5))),
              ]))),
      bottomNavigationBar: SafeArea(
          top: false,
          child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 850),
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                      child: Row(children: [
                        Expanded(
                            child: FilledButton(
                                onPressed: booking,
                                style: FilledButton.styleFrom(
                                    backgroundColor: coral,
                                    minimumSize: const Size(0, 55),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16))),
                                child: Text(
                                    booked ? 'Booked · Demo' : 'Book Now',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)))),
                        const SizedBox(width: 12),
                        IconButton.outlined(
                            tooltip: saved ? 'Remove bookmark' : 'Add bookmark',
                            style: IconButton.styleFrom(
                                side: const BorderSide(color: coral),
                                foregroundColor: coral,
                                fixedSize: const Size.square(55),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16))),
                            onPressed: () {
                              widget.onSave();
                              setState(() => saved = !saved);
                            },
                            icon: Icon(saved
                                ? Icons.bookmark
                                : Icons.bookmark_border)),
                      ]))))),
    );
  }
}

const credits = {
  'semeru': 'Thomas J. Casadevall / USGS · Public domain',
  'merbabu': 'Kondephy · CC BY-SA 4.0',
  'maunaloa': 'Joe Parks · CC BY 2.0',
  'vesuvius': 'Livioandronico2013 · CC BY-SA 4.0',
  'popo': 'AlejandroLinaresGarcia / Ricraider · CC BY-SA 3.0',
};

class DetailsRatingBar extends StatelessWidget {
  const DetailsRatingBar({super.key});
  // Показатели в макете учебные.
  static const facts = {'Rating': '4.6', 'Price': r'$12', 'Open': '24hrs'};
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(21),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        for (final fact in facts.entries)
          Flexible(
              child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  constraints: const BoxConstraints(maxWidth: 110),
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
                  decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E6EB)),
                      borderRadius: BorderRadius.circular(19)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(fact.key,
                            textAlign: TextAlign.center,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(fact.value,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: red,
                                fontSize: 16,
                                fontWeight: FontWeight.w800)),
                      ])))
      ]));
}
