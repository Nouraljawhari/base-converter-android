import 'package:flutter/material.dart'; // Flutter UI library
import 'package:flutter/services.dart'; // gives access to the clipboard

void main() => runApp(const BaseConverterApp()); // starts the app

const navy = Color(0xFF0A1F44); // our main navy color

class BaseConverterApp extends StatelessWidget { // root widget (never changes)
  const BaseConverterApp({super.key}); // constructor

  @override
  Widget build(BuildContext context) { // builds the app
    return MaterialApp( // wraps the whole app
      debugShowCheckedModeBanner: false, // hides the red "debug" label
      title: 'Base Converter', // app name
      themeMode: ThemeMode.system, // follows phone light/dark mode
      theme: ThemeData( // light theme: white background, navy items
        scaffoldBackgroundColor: Colors.white, // page color
        colorScheme: const ColorScheme.light(primary: navy, onPrimary: Colors.white, surface: Colors.white),
      ),
      darkTheme: ThemeData( // dark theme: navy background, white items
        scaffoldBackgroundColor: navy, // page color
        colorScheme: const ColorScheme.dark(primary: Colors.white, onPrimary: navy, surface: navy),
      ),
      home: const HomePage(), // first screen
            builder: (context, child) => Center(child: SizedBox(width: 400, child: child)), // phone width on wide screens
    );
  }
}

class HomePage extends StatefulWidget { // screen that changes over time
  const HomePage({super.key}); // constructor

  @override
  State<HomePage> createState() => _HomePageState(); // links to its state class
}

class _HomePageState extends State<HomePage> {
  static const bases = {2: 'BIN', 8: 'OCT', 10: 'DEC', 16: 'HEX'}; // supported bases and their names
  static const digits = '0123456789ABCDEF'; // all possible keys in order
  int base = 10; // currently selected input base
  String input = ''; // what the user typed so far

  String convert(int to) { // converts the input into base "to"
    if (input.isEmpty) return '0'; // nothing typed -> show 0
    return BigInt.parse(input, radix: base).toRadixString(to).toUpperCase(); // parse then rewrite in new base
  }

  void press(String key) => setState(() => input += key); // adds a digit and redraws instantly

  void backspace() => setState(() { // removes the last digit
    if (input.isNotEmpty) input = input.substring(0, input.length - 1); // only if not empty
  });

  void clear() { // wipes everything
    setState(() => input = ''); // empty the input
    show('Cleared'); // feedback message
  }

  void changeBase(int newBase) => setState(() { // switch the input base
    input = input.isEmpty ? '' : convert(newBase); // keep the same value in the new base
    base = newBase; // save the new base
  });

  void copy(String value) { // copies a result
    Clipboard.setData(ClipboardData(text: value)); // puts text in the clipboard
    show('Copied $value'); // feedback message
  }

  void show(String message) { // shows a small message at the bottom
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar() // remove any old message
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 1))); // show new one
  }

  @override
  Widget build(BuildContext context) { // draws the screen
    final c = Theme.of(context).colorScheme; // shortcut to theme colors
    return Scaffold( // basic page structure
      appBar: AppBar( // top bar
        title: const Text('Base Converter', style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1)),
        centerTitle: true, // title in the middle
        backgroundColor: Colors.transparent, // blends with the page
        elevation: 0, // no shadow
      ),
      body: SafeArea( // avoids notches and edges
        child: Padding(
          padding: const EdgeInsets.all(16), // space around everything
          child: Column( // stacks widgets vertically
            children: [
              SegmentedButton<int>( // base selector (BIN / OCT / DEC / HEX)
                showSelectedIcon: false, // hides the check icon
                segments: bases.entries.map((e) => ButtonSegment(value: e.key, label: Text(e.value))).toList(), // one button per base
                selected: {base}, // highlights the current base
                onSelectionChanged: (s) => changeBase(s.first), // runs when user taps one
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
