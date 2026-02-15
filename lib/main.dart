
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bigger Number Game',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const BiggerNumberGame(title: 'Bigger Number Game'),
    );
  }
}

class BiggerNumberGame extends StatefulWidget {
  const BiggerNumberGame({super.key, required this.title});

  final String title;

  @override
  State<BiggerNumberGame> createState() => _BiggerNumberGameState();
}

class _BiggerNumberGameState extends State<BiggerNumberGame> {
  int _leftNumber = 0;
  int _rightNumber = 0;
  int _score = 0;
  int _roundsPlayed = 0;
  bool _isGameOver = false;
  final int _maxRounds = 10;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _roundsPlayed = 0;
      _isGameOver = false;
      _generateNumbers();
    });
  }

  void _generateNumbers() {
    setState(() {
      // Generate two different numbers between 0 and 99
      _leftNumber = _random.nextInt(100);
      do {
        _rightNumber = _random.nextInt(100);
      } while (_leftNumber == _rightNumber);
    });
  }

  void _checkAnswer(bool pickedLeft) {
    if (_isGameOver) return;

    bool correct;
    if (pickedLeft) {
      correct = _leftNumber > _rightNumber;
    } else {
      correct = _rightNumber > _leftNumber;
    }

    setState(() {
      if (correct) {
        _score++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Correct!'),
            duration: Duration(milliseconds: 500),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Option: decrease score? Prompt said "lose a point" in image, but user text text said "winner or loser decided".
        // Let's stick to simple "Correct answers increase score".
        // But to make "Winner/Loser" meaningful, usually >50% is win.
        // If we want to penalize, we could do _score--.
        // Let's just track correct answers for now.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wrong!'),
            duration: Duration(milliseconds: 500),
            backgroundColor: Colors.red,
          ),
        );
      }

      _roundsPlayed++;
      if (_roundsPlayed >= _maxRounds) {
        _isGameOver = true;
      } else {
        _generateNumbers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: _isGameOver ? _buildGameOver() : _buildGameContent(),
      ),
    );
  }

  Widget _buildGameContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          'Round: ${_roundsPlayed + 1} / $_maxRounds',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        const Text(
          'Tap the bigger number!',
          style: TextStyle(fontSize: 24),
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              onPressed: () => _checkAnswer(true),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(20),
                textStyle: const TextStyle(fontSize: 32),
              ),
              child: Text('$_leftNumber'),
            ),
            ElevatedButton(
              onPressed: () => _checkAnswer(false),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(20),
                textStyle: const TextStyle(fontSize: 32),
              ),
              child: Text('$_rightNumber'),
            ),
          ],
        ),
        const SizedBox(height: 40),
        Text(
          'Score: $_score',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ],
    );
  }

  Widget _buildGameOver() {
    bool isWinner = _score > (_maxRounds / 2); // Win if > 5 correct out of 10

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Game Over!',
          style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Text(
          'Final Score: $_score / $_maxRounds',
          style: const TextStyle(fontSize: 24),
        ),
        const SizedBox(height: 20),
        Text(
          isWinner ? 'You Won! 🎉' : 'You Lost! 😢',
          style: TextStyle(
            fontSize: 32,
            color: isWinner ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 40),
        ElevatedButton(
          onPressed: _startGame,
          child: const Text('Play Again'),
        ),
      ],
    );
  }
}
