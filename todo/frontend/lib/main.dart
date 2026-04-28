import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: TodoPage(),
    );
  }
}

class TodoPage extends StatefulWidget {
  @override
  _TodoPageState createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List tasks = [];
  final controller = TextEditingController();
  final String baseUrl = "http://10.0.2.2:5000/tasks";

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  void fetchTasks() async {
    final res = await http.get(Uri.parse(baseUrl));
    setState(() {
      tasks = json.decode(res.body);
    });
  }

  void addTask() async {
    await http.post(Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"title": controller.text}));
    controller.clear();
    fetchTasks();
  }

  void toggleTask(int id) async {
    await http.put(Uri.parse("$baseUrl/$id"));
    fetchTasks();
  }

  void deleteTask(int id) async {
    await http.delete(Uri.parse("$baseUrl/$id"));
    fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("To-Do App")),
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(controller: controller),
              ),
              IconButton(
                icon: Icon(Icons.add),
                onPressed: addTask,
              )
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return ListTile(
                  title: Text(task["title"]),
                  leading: Checkbox(
                    value: task["completed"],
                    onChanged: (_) => toggleTask(task["id"]),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () => deleteTask(task["id"]),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
