import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/widgets/seek_bar.dart';

void main() {
  testWidgets('SeekBar shows position and total time', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SeekBar(
            positionStream: Stream.value(const Duration(seconds: 5)),
            total: const Duration(seconds: 10),
            onSeek: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('0:05'), findsOneWidget);
    expect(find.text('0:10'), findsOneWidget);
  });
}
