import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/cart.dart';
import 'screens/checkout_screen.dart';
import 'screens/restaurant_list_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const FoodDeliveryApp());
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Single Cart instance shared across the whole app
    final cart = Cart();

    return MaterialApp(
      title: 'FoodRush',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: RestaurantListScreen(cart: cart),
      onGenerateRoute: (settings) {
        if (settings.name == '/checkout') {
          final c = settings.arguments as Cart;
          return MaterialPageRoute(
            builder: (_) => CheckoutScreen(cart: c),
          );
        }
        return null;
      },
    );
  }
}
