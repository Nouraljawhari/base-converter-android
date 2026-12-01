import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'converter.dart';

const navy = Color(0xFF0A1F44);
const teal = Color(0xFF00BFA5);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int base = 16;
  String input = '';

  void changeBase(int b) => setState(() {
        input = input.isEmpty ? '' : convert(input, base, b);
        base = b;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Base Converter',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: SizedBox(
          width: 380,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              SegmentedButton<int>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: teal,
                  selectedForegroundColor: Colors.white,
                ),
                segments: [
                  for (final e in bases.entries)
                    ButtonSegment(value: e.key, label: Text(e.value)),
                ],
                selected: {base},
                onSelectionChanged: (s) => changeBase(s.first),
              ),
              const SizedBox(height: 8),
              for (final b in bases.keys.where((b) => b != base))
                Card(
                  color: const Color(0xFFF1F3F6),
                  elevation: 0,
                  child: ListTile(
                    dense: true,
                    title: Text(bases[b]!,
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    subtitle: Text(convert(input, base, b),
                        style: const TextStyle(
                            fontSize: 18, color: Colors.black)),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () => Clipboard.setData(
                          ClipboardData(text: convert(input, base, b))),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: navy, width: 1.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(input.isEmpty ? '0' : input,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w500)),
              ),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  childAspectRatio: 1.5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    for (var i = 0; i < 16; i++)
                      ElevatedButton(
                        onPressed: i < base
                            ? () => setState(() => input += digits[i])
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(digits[i]),
                      ),
                  ],
                ),
              ),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: input.isEmpty
                        ? null
                        : () => setState(
                            () => input = input.substring(0, input.length - 1)),
                    icon: const Icon(Icons.backspace_outlined, size: 16),
                    label: const Text('Delete'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => input = ''),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Clear'),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}