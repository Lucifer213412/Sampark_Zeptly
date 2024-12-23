import 'package:flutter/material.dart';

class alternatedaysui extends StatefulWidget {
  const alternatedaysui({super.key});

  @override
  State<alternatedaysui> createState() => _alternatedaysuiState();
}

class _alternatedaysuiState extends State<alternatedaysui> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Weekly",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: Container(
        child: ListView.builder(
            itemCount: 3,
            itemBuilder: (context, item) {
              return;
            }),
      ),
    );
  }
}
