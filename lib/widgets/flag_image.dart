import 'package:flutter/material.dart';
import '../screens/flag_web_view_screen.dart';

class FlagImage extends StatelessWidget {
  final String url;
  final String countryName;
  final double width;

  const FlagImage({
    super.key,
    required this.url,
    this.countryName = 'Flag',
    this.width = 40,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FlagWebViewScreen(
              title: '$countryName Flag',
              url: url,
            ),
          ),
        );
      },
      child: Tooltip(
        message: 'Tap to view flag web preview',
        child: Image.network(
          url,
          width: width,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }
            return SizedBox(
              width: width,
              height: width * 0.75,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.flag_outlined,
              size: width * 0.75,
            );
          },
        ),
      ),
    );
  }
}
