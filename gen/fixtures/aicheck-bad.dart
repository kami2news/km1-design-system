// aicheck の悪い例（Flutter）。AI が既定で書きがちな形をわざと再現したもの。
// expect: DARTICON FAB GRADIENT DSHADOW DCOLOR RADIUS FONTSIZE WEIGHT SPACE DNULL EMOJI DIGIT FONT DPART DPAGE DMATIMPORT
import 'package:flutter/material.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Colors.purple, Colors.blue]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12)],
        ),
        child: Column(children: [
          const Text('今日の予定は3件 🎉', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
          ElevatedButton(onPressed: null, child: const Text('保存')),
          const Card(child: ListTile(title: Text('統計演習'))),
        ]),
      ),
    );
  }
}
