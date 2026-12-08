import 'package:flutter/material.dart';

class Model extends StatelessWidget {
  var list;

  Model({required this.list});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemBuilder: (context, index) {
        return ListTile(

          title: Column
            (
            children:
            [
              Text(list[index]["name"]),
              Text(list[index]["email"]),
              Text(list[index]["mobileno"]),

            ],
          ),

        );
      },
      itemCount: list.length,
    );
  }
}