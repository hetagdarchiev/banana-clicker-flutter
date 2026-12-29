// Дарчиев Хетаг • Кодлаб 4 • Bridges of the World
// https://romanejaquez.github.io/flutter-codelab-s3/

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

const yellow = Color(0xFFFFB02F);
const charcoal = Color(0xFF313131);
const night = Color(0xFF1C1C1C);
const grey = Color(0xFF3B3B3B);

class AttractionModel {
  const AttractionModel(this.id, this.name, this.location, this.description,
      this.stops, this.photo);
  final String id, name, location, description;
  final List<String> stops;
  final int photo;
  String get url =>
      'https://images.pexels.com/photos/$photo/pexels-photo-$photo.jpeg'
      '?auto=compress&cs=tinysrgb&w=1000';
}

const bridges = [
  AttractionModel(
      'golden',
      'Golden Gate Bridge',
      'San Francisco, CA',
      'Two orange towers rise above the strait between San Francisco and Marin County. '
          'From the waterfront, watch the fog roll under the span and over the headlands.',
      ['Crissy Field', 'Fort Point', 'Golden Gate Overlook'],
      260590),
  AttractionModel(
      'brooklyn',
      'Manhattan Bridge',
      'Brooklyn, NY',
      'From Washington Street in Brooklyn, brick warehouses frame the Manhattan '
          'Bridge. Look through the steel arch to see the Empire State Building in the distance.',
      ['Washington Street', 'Main Street Park', 'Manhattan Bridge'],
      5627275),
  AttractionModel(
      'london',
      'Tower Bridge',
      'London, UK',
      'Two stone-clad towers flank a movable crossing of the Thames beside the Tower '
          'of London. The central spans lift to let tall vessels pass.',
      ['Tower of London', 'Tower Bridge', 'Potters Fields Park'],
      5241381),
  AttractionModel(
      'sydney',
      'Harbour Bridge',
      'Sydney, AU',
      'A single steel arch spans Sydney Harbour. From the southern shore, the '
          'walkway opens onto views of the Opera House, ferries and North Sydney.',
      ['The Rocks', 'Sydney Harbour Bridge', 'Milsons Point'],
      1680247),
];

void main() => runApp(const BridgesApp());

class BridgesApp extends StatelessWidget {
  const BridgesApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Bridges of the World',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const TravelScroll(),
        theme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
                primary: yellow, onPrimary: night, surface: charcoal),
            scaffoldBackgroundColor: night,
            appBarTheme: const AppBarTheme(
                backgroundColor: charcoal,
                foregroundColor: yellow,
                centerTitle: true,
                scrolledUnderElevation: 0)),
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
        backgroundColor: yellow,
        body:
            Stack(alignment: Alignment.center, fit: StackFit.expand, children: [
          Icon(Icons.airplanemode_on, color: Colors.black, size: 82),
          Center(
              child: SizedBox.square(
                  dimension: 160,
                  child: CircularProgressIndicator(
                      strokeWidth: 10,
                      color: Colors.black26,
                      semanticsLabel: 'Loading bridges'))),
        ]),
      );
}

const sections = {
  'Explore': Icons.explore_outlined,
  'Favorites': Icons.favorite_border,
  'Comments': Icons.chat_bubble_outline,
  'Profile': Icons.account_circle_outlined
};

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});
  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  int tab = 0;
  final search = TextEditingController();
  final favorites = <String>{};
  final routes = <String>{};
  final notes = <String, List<String>>{};

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void select(int i) {
    FocusScope.of(context).unfocus();
    setState(() {
      tab = i;
      search.clear();
    });
  }

  void open(AttractionModel b) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => DetailsPage(b,
            favorite: favorites.contains(b.id),
            inPlan: routes.contains(b.id),
            onFavorite: () => setState(() {
                  if (!favorites.add(b.id)) favorites.remove(b.id);
                }),
            onRoute: () => setState(() {
                  if (!routes.add(b.id)) routes.remove(b.id);
                }),
            onComments: () => comments(b))));
  }

  // У каждого моста свой список записей. Данные хранятся до перезапуска.
  Future<void> comments(AttractionModel b) async {
    final list = notes.putIfAbsent(b.id, () => []);
    await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (context) => Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: CommentSheet(b.name, list)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Icon(Icons.airplanemode_on, size: 30),
            actions: [
              IconButton(
                  tooltip: 'My itineraries',
                  icon: Badge(
                      isLabelVisible: routes.isNotEmpty,
                      backgroundColor: yellow,
                      child: const Icon(Icons.notifications_none_rounded,
                          color: Colors.white70)),
                  onPressed: () => select(3))
            ]),
        drawer: Drawer(
            child: SafeArea(
                child: ListView(children: [
          const DrawerHeader(
              decoration: BoxDecoration(color: yellow),
              child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Icon(Icons.airplanemode_on,
                      color: Colors.black, size: 78))),
          for (final (i, s) in sections.entries.indexed)
            ListTile(
                leading: Icon(s.value),
                title: Text(s.key),
                selected: tab == i,
                onTap: () {
                  Navigator.pop(context);
                  select(i);
                }),
        ]))),
        bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final (i, s) in sections.entries.indexed)
                        IconButton(
                            tooltip: s.key,
                            isSelected: tab == i,
                            icon: Icon(s.value,
                                color: tab == i ? yellow : Colors.white54,
                                size: 27),
                            onPressed: () => select(i)),
                    ]))),
        body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [charcoal, night])),
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1050),
                    child: tab < 2 ? catalog() : collection()))),
      );

  Widget catalog() {
    final query = search.text.trim().toLowerCase();
    final list = bridges
        .where((b) =>
            (tab == 0 || favorites.contains(b.id)) &&
            '${b.name} ${b.location}'.toLowerCase().contains(query))
        .toList();
    return ListView(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tab == 0 ? 'Where do you' : 'Your favorite',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 33,
                            height: 1.15,
                            letterSpacing: -.7)),
                    Text(tab == 0 ? 'want to go?' : 'bridges',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 33,
                            color: yellow,
                            height: 1.2,
                            letterSpacing: -.7)),
                    const SizedBox(height: 22),
                    TextField(
                        controller: search,
                        onChanged: (_) => setState(() {}),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                            filled: true,
                            fillColor: grey,
                            hintText: 'Search',
                            prefixIcon:
                                const Icon(Icons.search, color: Colors.white54),
                            suffixIcon: search.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.close),
                                    tooltip: 'Clear search',
                                    onPressed: () => setState(search.clear)),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(35),
                                borderSide: BorderSide.none))),
                  ])),
          const SizedBox(height: 25),
          SizedBox(
              height:
                  (MediaQuery.sizeOf(context).height - 375).clamp(268.0, 540.0),
              child: list.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(tab == 1 && favorites.isEmpty
                          ? 'No favorites yet'
                          : 'No matches'),
                      TextButton(
                          onPressed: () => select(0),
                          child: const Text('Explore bridges')),
                    ]))
                  : ListView.separated(
                      key: ValueKey((tab, query)),
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      scrollDirection: Axis.horizontal,
                      itemCount: list.length,
                      separatorBuilder: (_, i) => const SizedBox(width: 16),
                      itemBuilder: (_, i) =>
                          AttractionCard(list[i], onTap: () => open(list[i])))),
        ]);
  }

  Widget collection() => ListView(padding: const EdgeInsets.all(24), children: [
        Text(tab == 2 ? 'Comments' : 'My itineraries',
            style: const TextStyle(
                color: yellow, fontWeight: FontWeight.bold, fontSize: 28)),
        const SizedBox(height: 20),
        if (tab == 2)
          for (final b in bridges)
            ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: Text(b.name),
                trailing: Text('${notes[b.id]?.length ?? 0}'),
                onTap: () => comments(b))
        else ...[
          const Text('Hetag Darchiev',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          if (routes.isEmpty) ...[
            const Text(
                'Choose a bridge and tap “Use Itinerary” to save a route.'),
            TextButton(
                onPressed: () => select(0),
                child: const Text('Explore bridges')),
          ],
          for (final b in bridges.where((b) => routes.contains(b.id)))
            ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(b.name),
                subtitle: Text(b.stops.join(' → ')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(b)),
        ],
      ]);
}

const shade = BoxDecoration(
    gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x70000000), Colors.transparent, Color(0xF508090C)],
        stops: [0, .28, 1]));

class AttractionCard extends StatelessWidget {
  const AttractionCard(this.bridge, {super.key, required this.onTap});
  final AttractionModel bridge;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: (MediaQuery.sizeOf(context).width * .50).clamp(178.0, 238.0),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(fit: StackFit.expand, children: [
            PlacePhoto(bridge),
            const DecoratedBox(decoration: shade),
            Positioned(
                left: 20,
                right: 16,
                bottom: 28,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bridge.name,
                          style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.15)),
                      const SizedBox(height: 9),
                      Text(bridge.location,
                          style: const TextStyle(
                              color: yellow, fontWeight: FontWeight.w600)),
                    ])),
            Material(color: Colors.transparent, child: InkWell(onTap: onTap)),
          ])));
}

class PlacePhoto extends StatelessWidget {
  const PlacePhoto(this.place, {super.key});
  final AttractionModel place;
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
                child: Icon(Icons.flight, size: 56, color: Colors.white54))));
  }
}

class DetailsPage extends StatefulWidget {
  const DetailsPage(this.bridge,
      {super.key,
      required this.favorite,
      required this.inPlan,
      required this.onFavorite,
      required this.onRoute,
      required this.onComments});
  final AttractionModel bridge;
  final bool favorite, inPlan;
  final VoidCallback onFavorite, onRoute, onComments;
  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  late bool favorite = widget.favorite;
  late bool inPlan = widget.inPlan;

  Future<void> itinerary() async {
    final ok = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
                child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    children: [
                  Text(widget.bridge.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 24)),
                  for (final (i, stop) in widget.bridge.stops.indexed)
                    ListTile(
                        leading: Text('0${i + 1}',
                            style: const TextStyle(color: yellow)),
                        title: Text(stop)),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child:
                          Text(inPlan ? 'Remove itinerary' : 'Save itinerary')),
                ])));
    if (ok == true && mounted) {
      widget.onRoute();
      setState(() => inPlan = !inPlan);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bridge;
    return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: const Icon(Icons.airplanemode_on),
            actions: [
              IconButton(
                  tooltip: favorite ? 'Remove favorite' : 'Add favorite',
                  icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                  onPressed: () {
                    widget.onFavorite();
                    setState(() => favorite = !favorite);
                  })
            ]),
        body: Stack(fit: StackFit.expand, children: [
          PlacePhoto(b),
          const DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                Color(0xB0000000),
                Colors.transparent,
                Color(0x9C000000),
                Color(0xF9000000)
              ],
                      stops: [
                0,
                .28,
                .59,
                1
              ]))),
          SafeArea(
              child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.name,
                                    style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15)),
                                const SizedBox(height: 8),
                                Text(b.location,
                                    style: const TextStyle(
                                        color: yellow,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16)),
                                const SizedBox(height: 20),
                                Text(b.description,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.5,
                                        color: Color(0xFFE9E9EC))),
                                const SizedBox(height: 32),
                                SizedBox(
                                    width: double.infinity,
                                    child: Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        spacing: 6,
                                        runSpacing: 8,
                                        children: [
                                          TextButton(
                                              onPressed: widget.onComments,
                                              style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      Colors.white),
                                              child:
                                                  const Text('View Comments')),
                                          FilledButton(
                                              onPressed: itinerary,
                                              child: Text(inPlan
                                                  ? 'Itinerary saved'
                                                  : 'Use Itinerary')),
                                        ])),
                              ]))))),
        ]));
  }
}

class CommentSheet extends StatefulWidget {
  const CommentSheet(this.title, this.notes, {super.key});
  final String title;
  final List<String> notes;
  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final draft = TextEditingController();
  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  void add() {
    final value = draft.text.trim();
    if (value.isEmpty) return;
    setState(() {
      widget.notes.insert(0, value);
      draft.clear();
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 25),
              children: [
            Text(widget.title,
                style: const TextStyle(
                    color: yellow, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            TextField(
                controller: draft,
                maxLength: 240,
                onSubmitted: (_) => add(),
                decoration: InputDecoration(
                    hintText: 'Add a comment',
                    suffixIcon: IconButton(
                        tooltip: 'Add',
                        icon: const Icon(Icons.send),
                        onPressed: add))),
            if (widget.notes.isEmpty) const Text('No comments yet'),
            for (final note in widget.notes)
              ListTile(
                  title: Text(note),
                  leading: const Icon(Icons.chat_bubble_outline)),
          ]));
}
