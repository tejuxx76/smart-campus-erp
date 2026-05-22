import 'package:flutter/material.dart';

class GradientButton extends StatelessWidget {

  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: onPressed,

      child: Container(

        height: 55,

        decoration: BoxDecoration(

          gradient: const LinearGradient(
            colors: [
              Color(0xFF2563EB),
              Color(0xFF06B6D4),
            ],
          ),

          borderRadius: BorderRadius.circular(18),
        ),

        child: Center(

          child: isLoading
              ? const CircularProgressIndicator(
                  color: Colors.white,
                )
              : Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}