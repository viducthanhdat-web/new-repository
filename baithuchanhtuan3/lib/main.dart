import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
debugShowCheckedModeBanner: false,
      title: 'MY First App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor:Color.white),
        useMaterial3: true,
      ),
      home: const MyHomeScreen(),

      );
  }
}
class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key});
@override
  State<MyHomeSrceen> createState() extends State<MyHomeScreen>{
  bool _isGreetingchanged = !_isgreetingChanged;

});
}
@override Widget build(BuildContext context){
  return Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 14),
      child: column(
          children:[
            const SizedBox(height:60),
            const Text(
              'My First App',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              )
            )
          ]
      ))
    ),
  )
}

