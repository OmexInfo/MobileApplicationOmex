import 'package:flutter/material.dart';

/// Used by [ApiClient] for global navigation on 401 without a [BuildContext].
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
