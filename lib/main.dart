import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:tp_016/update.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var collection;
  var box;
  var data = [];

  @override
  void initState() {
    super.initState();
    on_read();
  }

  Future<void> on_read() async {
    collection = await BoxCollection.open("db", {"box"});
    box = await collection.openBox("box");
    data = await box.get("data") ?? [];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("ToDo")),
      body: ListView(
        children: [
          for (var d in data)
            Row(
              children: [
                Text("${d["title"]}", style: TextStyle(fontSize: 20)),
                Spacer(),
                IconButton(
                  onPressed: () => on_update(d["id"]),
                  icon: Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () => on_delete(d["id"]),
                  icon: Icon(Icons.delete),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: on_create,
        child: Icon(Icons.add),
      ),
    );
  }

  void on_create() {
    var todo = {
      "id": "${DateTime.now().millisecondsSinceEpoch}",
      "title": "new todo ${DateTime.now().millisecondsSinceEpoch}",
    };
    data.add(todo);
    box.put("data", data); // update box
    setState(() {});
  }

  void on_delete(id) {
    data.removeWhere((e) => e["id"] == id);
    box.put("data", data); // update box
    setState(() {});
  }

  void on_update(id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return UpdatePage(id: "$id");
        },
      ),
    ).then((v) {
      if (v == true) {
        on_read();
      }
    });
  }
}
