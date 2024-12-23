import 'package:flutter/material.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/features/home/screens/daily_order.dart';
import 'package:zapitly_store_at_door/features/home/screens/monthly_order.dart';
import 'package:zapitly_store_at_door/features/home/screens/weekly_order.dart';
import 'package:zapitly_store_at_door/util/images.dart';

class Subscriptiondailyui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;
  const Subscriptiondailyui({super.key, this.name, this.image, this.price});

  @override
  State<Subscriptiondailyui> createState() => _SubscriptiondailyuiState();
}

class _SubscriptiondailyuiState extends State<Subscriptiondailyui> {
  // List types = ['Daily', 'Weekly', 'Monthly', 'Alternate Days'];
  List types = ['Daily', 'Weekly', 'Monthly'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("Subscription"),
        automaticallyImplyLeading: true, // Back button remove karne ke liye
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const Padding(
              padding: EdgeInsets.fromLTRB(8.0, 0, 0, 8),
              child: Text(
                "Select your plan type",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: types.length ?? 0,
                  itemBuilder: (context, item) {
                    return InkWell(
                      onTap: () {
                        if (item == 0) {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => Dailyorderui(
                                        image: widget.image,
                                        name: widget.name,
                                        price: widget.price,
                                      )));
                        } else if (item == 1) {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => Weeklyorderui(
                                        image: widget.image,
                                        name: widget.name,
                                        price: widget.price,
                                      )));
                        } else if (item == 2) {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => Monthlyui(
                                        image: widget.image,
                                        name: widget.name,
                                        price: widget.price,
                                      )));
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
                        child: Container(
                          height: 50,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(
                                  20), // Applying border radius

                              border: Border.all(
                                color: Colors.grey,
                                width: 0.5, // Applying border radius
                              )),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${types[item]}',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
            )
          ],
        ),
      ),
    );
  }
}
