import 'package:flutter/material.dart';
import '../widgets/mobile_header.dart';
import '../widgets/product_grid.dart';

class PosMobileView extends StatelessWidget {
  const PosMobileView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: MobileHeader(),
      body: ProductGrid(),
    );
  }
}
