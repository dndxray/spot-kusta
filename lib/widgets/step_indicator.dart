import 'package:flutter/material.dart';

class StepIndicator extends StatelessWidget {
  final int currentStep;

  const StepIndicator({
    super.key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _step(
            number: 1,
            title: 'Foto',
            active: currentStep >= 1,
          ),
        ),
        Container(
          width: 40,
          height: 2,
          color: currentStep >= 2
              ? const Color(0xff1560D4)
              : Colors.grey.shade300,
        ),
        Expanded(
          child: _step(
            number: 2,
            title: 'Data',
            active: currentStep >= 2,
          ),
        ),
        Container(
          width: 40,
          height: 2,
          color: currentStep >= 3
              ? const Color(0xff1560D4)
              : Colors.grey.shade300,
        ),
        Expanded(
          child: _step(
            number: 3,
            title: 'Hasil',
            active: currentStep >= 3,
          ),
        ),
      ],
    );
  }

  Widget _step({
    required int number,
    required String title,
    required bool active,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? const Color(0xff1560D4)
                : Colors.grey.shade300,
          ),
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            color: active
                ? const Color(0xff1560D4)
                : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}