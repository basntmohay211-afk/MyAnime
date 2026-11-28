import 'package:flutter/rendering.dart';

/// The same grid shape for Home and Favourites.
const animeGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 200,
  childAspectRatio: 0.52,
  crossAxisSpacing: 8,
  mainAxisSpacing: 8,
);
