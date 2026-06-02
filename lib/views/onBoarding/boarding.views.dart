import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lost_links/views/auth/login.views.dart';

class Boarding extends StatefulWidget {
  const Boarding({super.key});

  @override
  State<Boarding> createState() => _BoardingState();
}

class _BoardingState extends State<Boarding> {

@override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginViews()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF448AFF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20)
              ),
              child: Center(
                child: Icon(Icons.search, color: Color(0xFF448AFF), size: 60,)
              )
            ),
            SizedBox(height: 10,),
            Text("LostLink", style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500, 
                fontSize: 30
              ),),
            
            Text("Connecting the lost with the foud", style: GoogleFonts.poppins(
              color: Colors.white
            ),)
          ],
        ),
      )
    );
  }
}