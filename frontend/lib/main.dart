import 'package:flutter/material.dart';
import 'package:grpc/grpc_web.dart';
import 'generated/temperature.pbgrpc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Temperature Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TemperatureConverterPage(),
    );
  }
}

class TemperatureConverterPage extends StatefulWidget {
  const TemperatureConverterPage({super.key});

  @override
  State<TemperatureConverterPage> createState() => _TemperatureConverterPageState();
}

class _TemperatureConverterPageState extends State<TemperatureConverterPage> {
  final TextEditingController _controller = TextEditingController();
  String _result = '';
  bool _isLoading = false;
  late GrpcWebClientChannel _channel;
  late TemperatureConverterClient _client;

  @override
  void initState() {
    super.initState();
    _initializeGrpcClient();
  }

  void _initializeGrpcClient() {
    // For web, use the current origin
    final host = Uri.base.host.isEmpty ? 'localhost' : Uri.base.host;
    final port = Uri.base.port == 0 ? 80 : Uri.base.port;
    
    _channel = GrpcWebClientChannel.xhr(
      Uri(
        scheme: 'http',
        host: host,
        port: port,
      ),
    );
    _client = TemperatureConverterClient(_channel);
  }

  Future<void> _convertCelsiusToFahrenheit() async {
    if (_controller.text.isEmpty) {
      setState(() {
        _result = 'Please enter a value';
      });
      return;
    }

    // Validate if input is a valid number
    final inputValue = double.tryParse(_controller.text);
    if (inputValue == null) {
      setState(() {
        _result = 'Please enter a valid number';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      final request = TemperatureRequest()..value = inputValue;
      final response = await _client.celsiusToFahrenheit(request);
      
      setState(() {
        _result = '${inputValue.toStringAsFixed(2)}°C = ${response.value.toStringAsFixed(2)}°F';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _convertFahrenheitToCelsius() async {
    if (_controller.text.isEmpty) {
      setState(() {
        _result = 'Please enter a value';
      });
      return;
    }

    // Validate if input is a valid number
    final inputValue = double.tryParse(_controller.text);
    if (inputValue == null) {
      setState(() {
        _result = 'Please enter a valid number';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      final request = TemperatureRequest()..value = inputValue;
      final response = await _client.fahrenheitToCelsius(request);
      
      setState(() {
        _result = '${inputValue.toStringAsFixed(2)}°F = ${response.value.toStringAsFixed(2)}°C';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _channel.shutdown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Temperature Converter'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.thermostat,
              size: 80,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 40),
            Center(
              child: SizedBox(
                width: 500,
                child: TextField(
                  controller: _controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Enter Temperature',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _convertCelsiusToFahrenheit,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('C → F'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _convertFahrenheitToCelsius,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('F → C'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_result.isNotEmpty)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _result,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
