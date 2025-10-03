import 'package:flutter/material.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_society_markets.dart';
import 'package:zapitly_store_at_door/util/images.dart';

class AllMarketsui extends StatefulWidget {
  final List<Homesocietymarkets>?
      homes; // Declare homes as List of Map<String, dynamic>
  const AllMarketsui({super.key, this.homes});

  @override
  State<AllMarketsui> createState() => _AllMarketsuiState();
}

class _AllMarketsuiState extends State<AllMarketsui> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Markets"),
      ),
      body: SafeArea(
          child: widget.homes?.length == 0
              ? const Center(
                  child: Text("No Markets found"),
                )
              : ListView.builder(
                  // itemCount: 4,
                  itemCount: widget.homes?.length ?? 0,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: Card(
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(width: 0.5, color: Colors.grey)),
                          child: Column(
                            children: [
                              index == 0
                                  ? Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(5),
                                        child: Image.network(
                                          'https://prateekgroup.com/Views/lp_grandcity/images/about_img1.jpg',
                                          height: 100,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    )
                                  : index == 1
                                      ? Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            child: Image.asset(
                                              Images.mar1,
                                              height: 100,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        )
                                      : Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            child: Image.asset(
                                              Images.mar2,
                                              height: 100,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                              const SizedBox(
                                height: 5,
                              ),
                              Align(
                                  alignment: Alignment.topLeft,
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(8, 0, 8, 0),
                                    child: Text(
                                      widget.homes?[0].name ?? "",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12),
                                    ),
                                  )),
                              const SizedBox(
                                height: 5,
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      widget.homes?[0].address ?? "",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.normal,
                                          fontSize: 12),
                                    )),
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      "Distance : ${widget.homes?[0].distance?.toStringAsFixed(2) ?? ""} km",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12),
                                    )),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })),
    );
  }
}
