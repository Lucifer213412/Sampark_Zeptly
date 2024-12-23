import 'package:flutter/material.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:table_calendar/table_calendar.dart';

class Weeklyorderui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;
  Weeklyorderui({super.key, this.price, this.name, this.image});

  @override
  State<Weeklyorderui> createState() => _WeeklyorderuiState();
}

class _WeeklyorderuiState extends State<Weeklyorderui> {
  // List of full day names
  List<String> dayNames = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday'
  ];

  Map<String, bool> selectedDays = {}; // To track selection of each day
  Map<String, int> dayQuantities = {}; // To track quantity for each day
  var click = 0; // 0 for no selection, 1 for weekdays, 2 for weekends

  late DateTime selectedDate;
  late List<DateTime> markedDates;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    markedDates = [];

    // Initially, all days are unselected and quantity is 1
    selectedDays = {
      'Sunday': false,
      'Monday': false,
      'Tuesday': false,
      'Wednesday': false,
      'Thursday': false,
      'Friday': false,
      'Saturday': false,
    };
    dayQuantities = {
      'Sunday': 1,
      'Monday': 1,
      'Tuesday': 1,
      'Wednesday': 1,
      'Thursday': 1,
      'Friday': 1,
      'Saturday': 1,
    };
  }

  // Function to toggle day selection
  void toggleDay(String day) {
    setState(() {
      // Unselect all days before selecting the new one
      selectedDays = {
        'Sunday': false,
        'Monday': false,
        'Tuesday': false,
        'Wednesday': false,
        'Thursday': false,
        'Friday': false,
        'Saturday': false,
      };
      // Now select the clicked day
      selectedDays[day] = true;

      // Reset quantity to 1 if day is selected
      dayQuantities[day] = 1;

      // Update the marked dates
      _updateMarkedDates();
    });
  }

  // Function to select weekdays (Mon-Fri)
  void selectWeekdays() {
    setState(() {
      selectedDays = {
        'Sunday': false,
        'Monday': true,
        'Tuesday': true,
        'Wednesday': true,
        'Thursday': true,
        'Friday': true,
        'Saturday': false,
      };
      dayQuantities = {
        'Sunday': 1,
        'Monday': 1,
        'Tuesday': 1,
        'Wednesday': 1,
        'Thursday': 1,
        'Friday': 1,
        'Saturday': 1,
      };
      click = 1; // Set click to 1 for weekdays selection
    });
    _updateMarkedDates();
  }

  // Function to select weekends (Sat-Sun)
  void selectWeekends() {
    setState(() {
      selectedDays = {
        'Sunday': true,
        'Monday': false,
        'Tuesday': false,
        'Wednesday': false,
        'Thursday': false,
        'Friday': false,
        'Saturday': true,
      };
      dayQuantities = {
        'Sunday': 1,
        'Monday': 1,
        'Tuesday': 1,
        'Wednesday': 1,
        'Thursday': 1,
        'Friday': 1,
        'Saturday': 1,
      };
      click = 2; // Set click to 2 for weekends selection
    });
    _updateMarkedDates();
  }

  // Function to update quantity for a day
  void updateQuantity(String day, int change) {
    setState(() {
      // Prevent quantity from going below 1
      dayQuantities[day] = (dayQuantities[day]! + change).clamp(1, 10);
    });
  }

  // Function to display "Every <day>" for selected days with quantity control
  Widget buildSelectedDayMessage(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            'Every $day',
            style: const TextStyle(
                fontWeight: FontWeight.normal,
                color: Colors.grey,
                fontSize: 16),
          ),
          const Text(
            '  of every week',
            style: TextStyle(
                fontWeight: FontWeight.normal,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
                fontSize: 14),
          ),
          Spacer(),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed:
                    selectedDays[day]! ? () => updateQuantity(day, -1) : null,
              ),
              Text(
                '${dayQuantities[day]}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed:
                    selectedDays[day]! ? () => updateQuantity(day, 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Function to update the marked dates based on selected days
  void _updateMarkedDates() {
    markedDates.clear();
    if (selectedDays.isNotEmpty) {
      // Loop through the days of the current month (30 days)
      for (var i = 1; i <= 31; i++) {
        DateTime dayOfMonth =
            DateTime(selectedDate.year, selectedDate.month, i);
        String weekday = dayNames[dayOfMonth.weekday % 7];

        if (selectedDays[weekday]!) {
          markedDates.add(dayOfMonth); // Add this date to markedDates
        }
      }
    }
  }

  // Function to get events for specific day (to mark dates)
  List<DateTime> _getEventsForDay(DateTime day) {
    return markedDates
        .where((date) => date.day == day.day && date.month == day.month)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        centerTitle: true,
        title: const Text(
          "Weekly",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(0.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(0.0),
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

                const SizedBox(height: 100),
                const Text(
                  "Select day(s) for Delivery",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                // Day selection UI
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: dayNames.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: GestureDetector(
                          onTap: () => toggleDay(dayNames[index]),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: selectedDays[dayNames[index]]!
                                  ? Colors.blue.shade200
                                  : Colors.blue.shade50,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                dayNames[index],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Quick selection (remains unchanged)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: selectWeekdays,
                        child: Container(
                          decoration: BoxDecoration(
                            color: click == 1
                                ? const Color.fromARGB(255, 102, 166, 218)
                                : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                "Weekdays",
                                style: TextStyle(
                                    color: click == 1
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 50),
                      InkWell(
                        onTap: selectWeekends,
                        child: Container(
                          decoration: BoxDecoration(
                            color: click == 2
                                ? const Color.fromARGB(255, 102, 166, 218)
                                : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                "Weekends",
                                style: TextStyle(
                                    color: click == 2
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      "Selected Days",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                // Display selected days with quantity control
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: selectedDays.entries
                        .where((entry) => entry.value) // Filter selected days
                        .map((entry) => buildSelectedDayMessage(entry.key))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20),
                // Calendar with date selection
                TableCalendar(
                  focusedDay: selectedDate,
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  selectedDayPredicate: (day) {
                    return selectedDays[dayNames[day.weekday % 7]]!;
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    if (selectedDays[dayNames[selectedDay.weekday % 7]]!) {
                      setState(() {
                        selectedDate = selectedDay;
                      });
                    }
                  },
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    selectedTextStyle: TextStyle(
                        color: Colors.red), // Red color for selected day text
                  ),
                  eventLoader: _getEventsForDay,
                ),
                // Display the selected date
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Selected Date: ${selectedDate.toLocal()}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
