// Общий просмотр трёх работ. Каждый codelabN.dart запускается и самостоятельно.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'codelab2.dart' as lab2;
import 'codelab3.dart' as lab3;
import 'codelab4.dart' as lab4;

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter · Дарчиев Хетаг',
      home: LabPicker(),
    ));

class LabPicker extends StatefulWidget {
  const LabPicker({super.key});
  @override
  State<LabPicker> createState() => _LabPickerState();
}

class _LabPickerState extends State<LabPicker> {
  int lab = 2;
  static const apps = [lab2.MountsApp(), lab3.MountsApp(), lab4.BridgesApp()];
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFEBEEF3),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: 450, maxHeight: 950),
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 5),
                          child: Row(children: [
                            for (int i = 2; i <= 4; i++)
                              Expanded(
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      child: TextButton(
                                          style: TextButton.styleFrom(
                                              backgroundColor: lab == i
                                                  ? const Color(0xFF242737)
                                                  : Colors.transparent,
                                              foregroundColor: lab == i
                                                  ? Colors.white
                                                  : const Color(0xFF484E62)),
                                          onPressed: () =>
                                              setState(() => lab = i),
                                          child: FittedBox(
                                              child: Text('Кодлаб $i',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700)))))),
                          ])),
                      Expanded(
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  MediaQuery.sizeOf(context).width > 460
                                      ? 22
                                      : 0),
                              child: apps[lab - 2])),
                    ])))),
      );
}
