import 'package:flutter/material.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:table_calendar/table_calendar.dart';

class Dailyorderui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;
  const Dailyorderui({super.key, this.name, this.image, this.price});

  @override
  State<Dailyorderui> createState() => _DailyorderuiState();
}

class _DailyorderuiState extends State<Dailyorderui> {
  DateTime _selectedDay = DateTime.now(); // Initially set to today
  DateTime _focusedDay = DateTime.now(); // Initially set to today
  DateTime _today = DateTime.now(); // Reference to today's date

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        centerTitle: true,
        title: const Text(
          "Daily",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(0.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                    child: CustomImage(
                      image: '${widget.image}',
                      height: 200,
                      width: MediaQuery.of(context).size.width,
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "${widget.name}",
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 18),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        "Amount : ${widget.price}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                "*Price of products on subscription may change as per market changes",
                style: TextStyle(
                    fontWeight: FontWeight.normal,
                    color: Colors.orange,
                    fontSize: 16),
              ),
            ),
            Center(
              child: TableCalendar(
                firstDay:
                    DateTime.utc(2020, 1, 1), // First day of the calendar range
                lastDay: DateTime.now()
                    .add(Duration(days: 365)), // Future dates till 1 year
                focusedDay:
                    _focusedDay, // The day to focus on when the calendar first opens
                selectedDayPredicate: (day) {
                  return isSameDay(
                      _selectedDay, day); // Predicate to check the selected day
                },
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                calendarBuilders: CalendarBuilders(
                  // Customizing the appearance of the day cells
                  disabledBuilder: (context, date, _) {
                    return Text(
                      '${date.day}',
                      style: TextStyle(
                        color: Colors.grey, // Grey color for past date text
                      ),
                    );
                  },
                  // Customizing the selected day
                  selectedBuilder: (context, date, _) {
                    return Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors
                              .blue.shade100, // Blue color for selected date
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                              color: Colors
                                  .white), // White text color for selected date
                        ),
                      ),
                    );
                  },
                  // Customizing future dates after selected date
                  defaultBuilder: (context, date, _) {
                    if (date.isAfter(_selectedDay)) {
                      // Highlight future dates after the selected day in red
                      return Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 205, 176,
                                225), // Red color for future dates
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '${date.day}',
                            style: TextStyle(
                                color: Colors.black), // Black text color
                          ),
                        ),
                      );
                    }
                    return null; // Default behavior for other dates
                  },
                ),
                // Disable all the past dates (so they cannot be selected)
                enabledDayPredicate: (day) {
                  return day.isAfter(_today) ||
                      isSameDay(
                          day, _today); // Allow today and future dates only
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        // currentIndex: _selectedIndex,
        // onTap: _onItemTapped,
      ),
    );
  }
}
