import 'package:flutter/material.dart';
import '../widgets/category_card.dart';
import 'create_alert_screen.dart';
import '../widgets/theme.dart';

class AlertCategoriesScreen extends StatelessWidget {
  const AlertCategoriesScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final categories = [
      {"title":"Fire","icon":Icons.local_fire_department},
      {"title":"Accident","icon":Icons.car_crash},
      {"title":"Medical","icon":Icons.medical_services},
      {"title":"Crime","icon":Icons.report},
      {"title":"Missing","icon":Icons.search},
      {"title":"Flood","icon":Icons.water_damage},
      {"title":"Roadblock","icon":Icons.block},
      {"title":"SOS","icon":Icons.warning_amber_rounded},
    ];
    return Scaffold(
      appBar: AppBar(title: Text("Report an Alert"), backgroundColor: Colors.white, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: GridView.builder(
          itemCount: categories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2, childAspectRatio: 1.05, crossAxisSpacing:12, mainAxisSpacing:12),
          itemBuilder: (context, idx){
            final c = categories[idx];
            return CategoryCard(
              icon: c["icon"] as IconData,
              title: c["title"] as String,
              onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (_) => CreateAlertScreen(type: c["title"] as String)));
              },
            );
          },
        ),
      ),
    );
  }
}
