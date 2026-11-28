import 'package:flutter/material.dart'; //  UI library
import 'package:flutter/services.dart';

void main() => runApp(const BaseConverterApp()); 

const navy = Color(0xFF0A1F44); 

class BaseConverterApp extends StatelessWidget { never changes
  const BaseConverterApp({super.key});

  @override
  Widget build(BuildContext context) { 
    return MaterialApp( // wraps the  app
      debugShowCheckedModeBanner: false, // hides the red "debug" label
      title: 'Base Converter', 
      themeMode: ThemeMode.system,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white, 
        colorScheme: const ColorScheme.light(primary: navy, onPrimary: Colors.white, surface: Colors.white),
      ),
      darkTheme: ThemeData( 
        scaffoldBackgroundColor: navy, 
        colorScheme: const ColorScheme.dark(primary: Colors.white, onPrimary: navy, surface: navy),
      ),
      home: const HomePage(), 
    );
  }
}

class HomePage extends StatefulWidget { //  changes over time
  const HomePage({super.key}); 

  @override
  State<HomePage> createState() => _HomePageState(); 
}

class _HomePageState extends State<HomePage> {
  static const bases = {2: 'BIN', 8: 'OCT', 10: 'DEC', 16: 'HEX'}; 
  static const digits = '0123456789ABCDEF'; 
  int base = 10; 
  String input = ''; 

  String convert(int to) {
    if (input.isEmpty) return '0'; 
    return BigInt.parse(input, radix: base).toRadixString(to).toUpperCase();
  }

  void press(String key) => setState(() => input += key); // 

  void backspace() => setState(() { // removes the last digit
    if (input.isNotEmpty) input = input.substring(0, input.length - 1); 
  });

  void clear() { // wipes everything
    setState(() => input = '');
    show('Cleared'); 
  }

  void changeBase(int newBase) => setState(() { 
    input = input.isEmpty ? '' : convert(newBase); 
    base = newBase; 
  });

  void copy(String value) { 
    Clipboard.setData(ClipboardData(text: value)); 
    show('Copied $value');
  }

  void show(String message) { 
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar() // remove any old message
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 1))); // show new one
  }

  @override
  Widget build(BuildContext context) { // draws the screen
    final c = Theme.of(context).colorScheme;
    return Scaffold( 
      appBar: AppBar( 
        title: const Text('Base Converter', style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent, 
        elevation: 0, // no shadow
      ),
      body: SafeArea( // avoids notches and edges
        child: Padding(
          padding: const EdgeInsets.all(16), // space around everything
          child: Column( // stacks widgets vertically
            children: [
              SegmentedButton<int>( // base selector (BIN / OCT / DEC / HEX)
                showSelectedIcon: false, 
                segments: bases.entries.map((e) => ButtonSegment(value: e.key, label: Text(e.value))).toList(), 
                selected: {base}, 
                onSelectionChanged: (s) => changeBase(s.first), 
              ),
              const SizedBox(height: 16), // empty gap
              Expanded( // results take the free space
                child: ListView( // scrollable list on small screens
                  children: bases.entries.where((e) => e.key != base).map((e) { // all bases except the input one
                    final value = convert(e.key); // converted value
                    return Card( // one result card
                      elevation: 0, // flat look
                      color: c.primary.withValues(alpha: 0.08), // soft tint of the main color
                      child: ListTile(
                        title: Text(e.value, style: TextStyle(color: c.primary.withValues(alpha: 0.6), fontSize: 12)), // base name
                        subtitle: Text(value, style: TextStyle(color: c.primary, fontSize: 22, fontWeight: FontWeight.w600)), // result
                        trailing: IconButton(icon: const Icon(Icons.copy), onPressed: () => copy(value)), // copy button
                      ),
                    );
                  }).toList(), // turn into a list of widgets
                ),
              ),
              Container( // input display box
                width: double.infinity, // full width
                padding: const EdgeInsets.all(16), // inner space
                margin: const EdgeInsets.only(bottom: 12), // space below
                decoration: BoxDecoration(border: Border.all(color: c.primary, width: 2), borderRadius: BorderRadius.circular(16)), // rounded border
                child: Text(input.isEmpty ? '0' : input, textAlign: TextAlign.right, style: TextStyle(color: c.primary, fontSize: 32, fontWeight: FontWeight.bold)), // typed number
              ),
              GridView.count( // keypad grid
                crossAxisCount: 4, // 4 buttons per row
                shrinkWrap: true, // takes only needed height
                physics: const NeverScrollableScrollPhysics(), // grid itself doesn't scroll
                mainAxisSpacing: 8, crossAxisSpacing: 8, // gaps between buttons
                childAspectRatio: 1.6, // button shape (wider than tall)
                children: [
                  for (var i = 0; i < 16; i++) // one key for each digit 0-F
                    FilledButton(
                      onPressed: i < base ? () => press(digits[i]) : null, // null = disabled if digit is invalid for the base
                      child: Text(digits[i], style: const TextStyle(fontSize: 20)), // key label
                    ),
                ],
              ),
              const SizedBox(height: 8), // small gap
              Row( // bottom row with delete and clear
                children: [
                  Expanded(child: OutlinedButton.icon(onPressed: backspace, icon: const Icon(Icons.backspace_outlined), label: const Text('Delete'))), // delete last digit
                  const SizedBox(width: 8), // gap between buttons
                  Expanded(child: OutlinedButton.icon(onPressed: clear, icon: const Icon(Icons.delete_outline), label: const Text('Clear'))), // clear all
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
