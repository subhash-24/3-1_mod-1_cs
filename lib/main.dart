import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ⚠️ PASTE YOUR GEMINI API KEY HERE
const String apiKey = "AQ.Ab8RN6In7PQQNvEgFwvO1KjvOqo4JDF3L6zDwlfJoYhaUeosyg";

void main() {
  runApp(const CaseStudiesApp());
}

class CaseStudiesApp extends StatelessWidget {
  const CaseStudiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agentic AI Case Studies',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const CaseStudy1AgentScreen(),
    const CaseStudy2EvaluationScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy),
            label: 'CS 1: Agent Workflow',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'CS 2: LLM Evaluation',
          ),
        ],
      ),
    );
  }
}

// ==========================================
// CASE STUDY 1: AGENT WORKFLOW (P -> R -> A)
// ==========================================
class CaseStudy1AgentScreen extends StatefulWidget {
  const CaseStudy1AgentScreen({super.key});

  @override
  State<CaseStudy1AgentScreen> createState() => _CaseStudy1AgentScreenState();
}

class _CaseStudy1AgentScreenState extends State<CaseStudy1AgentScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _logs = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runAgentCycle() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();

    final textLower = text.toLowerCase();

    // Reasoning Phase (Rule-based Intent Recognition)
    String intent = "UNKNOWN";
    if (textLower.contains("weather") || textLower.contains("temperature")) {
      intent = "CHECK_WEATHER";
    } else if (textLower.contains("light") || textLower.contains("dark")) {
      intent = "TOGGLE_LIGHTS";
    } else if (textLower.contains("time")) {
      intent = "CHECK_TIME";
    }

    // Action Phase
    String actionOutput = "";
    if (intent == "CHECK_WEATHER") {
      actionOutput = "[API Call] Weather is currently 28°C and sunny.";
    } else if (intent == "TOGGLE_LIGHTS") {
      actionOutput = "[IoT Trigger] Smart lights turned ON in Living Room.";
    } else if (intent == "CHECK_TIME") {
      actionOutput = "[System Clock] Current time is ${TimeOfDay.now().format(context)}.";
    } else {
      actionOutput = "[Fallback] Command not recognized. No action taken.";
    }

    setState(() {
      _logs.add("----------------------------------------");
      _logs.add("👁️ PERCEPTION (Input): '$text'");
      _logs.add("🧠 REASONING (Intent): Recognized '$intent'");
      _logs.add("⚙️ ACTION (Output): $actionOutput");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Case Study 1: Agent Loop'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Text(
              "Demonstrating Perception → Reasoning → Action Loop\nTry keywords like 'weather', 'lights', or 'time'.",
              textAlign: TextAlign.center,
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Text(
                        _logs[index],
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Enter command for agent...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  color: Colors.teal,
                  onPressed: _runAgentCycle,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// CASE STUDY 2: LLM EVALUATION STUDY
// ==========================================
class CaseStudy2EvaluationScreen extends StatefulWidget {
  const CaseStudy2EvaluationScreen({super.key});

  @override
  State<CaseStudy2EvaluationScreen> createState() =>
      _CaseStudy2EvaluationScreenState();
}

class _CaseStudy2EvaluationScreenState
    extends State<CaseStudy2EvaluationScreen> {
  final TextEditingController _promptController = TextEditingController(
    text:
    "A bat and a ball cost \$1.10 in total. The bat costs \$1.00 more than the ball. How much does the ball cost?",
  );

  String _responseA = "Awaiting model evaluation...";
  String _responseB = "Awaiting model evaluation...";
  bool _isLoading = false;

  double _accuracy = 5;
  double _coherence = 5;
  double _fluency = 5;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<String> _fetchModelResponse(String modelName, String prompt) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      return "Error: ${response.statusCode}";
    }
  }

  Future<void> _runEvaluation() async {
    if (apiKey == "AQ.Ab8RN6KEwTc2aSfGv0-VFqSR6qBWLIb1h8hQdQDlolVgm28nNg" || apiKey.isEmpty) {
      setState(() {
        _responseA = _responseB = "Error: Please update your API Key.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _responseA = "Generating output from gemini-2.0-flash...";
      _responseB = "Generating output from gemini-1.5-pro...";
    });

    try {
      // Execute both requests concurrently
      final results = await Future.wait([
        _fetchModelResponse("gemini-2.0-flash", _promptController.text),
        _fetchModelResponse("gemini-1.5-pro", _promptController.text),
      ]);

      if (!mounted) return;

      setState(() {
        _responseA = results[0];
        _responseB = results[1];
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _responseA = _responseB = "Failed to fetch: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Case Study 2: LLM Evaluation'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _promptController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Evaluation Prompt',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isLoading ? null : _runEvaluation,
              child: Text(_isLoading ? "Evaluating..." : "Run Side-by-Side Comparison"),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ModelCard(
                    title: "gemini-2.0-flash",
                    content: _responseA,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ModelCard(
                    title: "gemini-1.5-pro",
                    content: _responseB,
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            const Text(
              "Metric Scoring Sliders",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            _MetricSlider(
              label: "Accuracy",
              value: _accuracy,
              onChanged: (val) => setState(() => _accuracy = val),
            ),
            _MetricSlider(
              label: "Coherence",
              value: _coherence,
              onChanged: (val) => setState(() => _coherence = val),
            ),
            _MetricSlider(
              label: "Fluency (Perplexity)",
              value: _fluency,
              onChanged: (val) => setState(() => _fluency = val),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelCard extends StatelessWidget {
  final String title;
  final String content;

  const _ModelCard({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      height: 220,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                content,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricSlider extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _MetricSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label: ${value.toInt()}/10"),
        Slider(
          value: value,
          min: 0,
          max: 10,
          divisions: 10,
          activeColor: Colors.teal,
          onChanged: onChanged,
        ),
      ],
    );
  }
}