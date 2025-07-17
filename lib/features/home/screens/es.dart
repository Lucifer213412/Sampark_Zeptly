import 'package:flutter/material.dart';

class ScrollToSectionExample extends StatefulWidget {
  @override
  _ScrollToSectionExampleState createState() => _ScrollToSectionExampleState();
}

class _ScrollToSectionExampleState extends State<ScrollToSectionExample> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _section1Key = GlobalKey();
  final GlobalKey _section2Key = GlobalKey();

  void _scrollToSection(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(context,
          duration: Duration(seconds: 1), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scroll to Section Example'),
      ),
      body: Column(
        children: [
          // Buttons to scroll to sections
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => _scrollToSection(_section1Key),
                child: Text('Go to Section 1'),
              ),
              SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => _scrollToSection(_section2Key),
                child: Text('Go to Section 2'),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  Container(
                    key: _section1Key,
                    height: 600,
                    color: Colors.red,
                    child: Center(
                        child: Text('Section 1',
                            style:
                                TextStyle(fontSize: 24, color: Colors.white))),
                  ),
                  Container(
                    key: _section2Key,
                    height: 600,
                    color: Colors.blue,
                    child: Center(
                        child: Text('Section 2',
                            style:
                                TextStyle(fontSize: 24, color: Colors.white))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
