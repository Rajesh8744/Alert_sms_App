import 'package:flutter/material.dart';

class InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  const InfoCard({required this.title, required this.subtitle, this.trailing, Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical:6),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black12, blurRadius:6)]),
      child: Row(
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height:4),
            Text(subtitle, style: TextStyle(color: Colors.grey[700], fontSize:12)),
          ])),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
