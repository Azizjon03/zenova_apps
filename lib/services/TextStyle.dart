import 'package:flutter/material.dart';

class RichTextWidget extends StatelessWidget {
  final String label;
  final String value;

  const RichTextWidget({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // Matnni yuqoriga qo'ydi
        children: [
          // Labelni chapga joylashtirish
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Color(0xFF626F86),
            ),
          ),
          const SizedBox(width: 10),
          // Value-ni o'ngga joylashtirish uchun Expanded qo'llash
          Expanded(
            child: Align(
              alignment: Alignment.centerRight, // Value o'ngda joylashadi
              child: Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF172B4D),
                ),
                softWrap: true, // Matn pastga o'tishini ta'minlaydi
                overflow:
                    TextOverflow.visible, // Matn ko'rsatilishini ta'minlaydi
              ),
            ),
          ),
        ],
      ),
    );
  }
}
