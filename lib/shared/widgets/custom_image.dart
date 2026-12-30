import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class CustomImage extends StatelessWidget {
  final String imgPath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final double? radius;

  const CustomImage({
    super.key,
    required this.imgPath,
    this.height,
    this.width,
    this.fit,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return CachedNetworkImage(
      width: width,
      height: height,
      imageUrl: imgPath,

      errorWidget: (context, _, err) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius ?? 10),
            image: DecorationImage(
              fit: fit ?? BoxFit.contain,
              image: AssetImage('assets/icons/logo.png'),
            ),
          ),
        );
      },
      imageBuilder: (context, image) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius ?? 10),
            image: DecorationImage(fit: fit ?? BoxFit.contain, image: image),
          ),
        );
      },
    );
  }
}
