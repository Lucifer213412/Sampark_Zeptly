import 'package:flutter/material.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';

class Monthlyui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;
  const Monthlyui({super.key, this.name, this.image, this.price});

  @override
  State<Monthlyui> createState() => _MonthlyuiState();
}

class _MonthlyuiState extends State<Monthlyui> {
  @override
  Set<int> selectedNumbers = Set(); // To store multiple selected numbers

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
      body: Column(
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
          const Text(
            "Select monthly date",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold, // Bold text
              fontSize: 18,
            ),
          ),
          Expanded(
              child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7, // 7 columns in a row
                    crossAxisSpacing: 10, // Horizontal space between grid items
                    mainAxisSpacing: 10, // Vertical space between grid items
                  ),
                  itemCount: 31, // Total items (1 to 31)
                  itemBuilder: (context, index) {
                    int number = index + 1; // Number to display (1 to 31)
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selectedNumbers.contains(number)) {
                            selectedNumbers
                                .remove(number); // Remove if already selected
                          } else {
                            selectedNumbers.add(number); // Add if not selected
                          }
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selectedNumbers.contains(number)
                              ? Colors.blueAccent // Change color when selected
                              : Colors
                                  .transparent, // Default transparent background
                          border: Border.all(
                            color: selectedNumbers.contains(number)
                                ? Colors
                                    .white // White border for selected number
                                : Colors
                                    .transparent, // No border when not selected
                            width: 2,
                          ),
                          borderRadius:
                              BorderRadius.circular(8), // Rounded corners
                        ),
                        child: Text(
                          '$number', // Display the number (1 to 31)
                          style: TextStyle(
                            color: selectedNumbers.contains(number)
                                ? Colors.white // White text for selected number
                                : Colors
                                    .black, // Black text for unselected numbers
                            fontSize: 18,
                            fontWeight: FontWeight.bold, // Bold text
                          ),
                        ),
                      ),
                    );
                  })),
        ],
      ),
    );
  }
}
