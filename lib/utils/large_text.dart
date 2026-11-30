import 'package:flutter/widgets.dart';

/// Whether the phone's text size is very large. By request, the home screen
/// then centers its content instead of aligning it to the left.
bool isLargeText(BuildContext context) => MediaQuery.textScalerOf(context).scale(16) / 16 >= 1.3;
