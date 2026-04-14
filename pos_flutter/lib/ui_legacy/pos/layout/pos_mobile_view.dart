import 'package:flutter/material.dart';
import '../widgets/mobile_header.dart';
import '../widgets/product_grid.dart';
import '../widgets/customer_selector.dart';
import '../../style/app_style.dart';

class PosMobileView extends StatelessWidget {
  const PosMobileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileHeader(),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(AppStyle.spaceS),
            child: CustomerSelector(),
          ),
          const Expanded(child: ProductGrid()),
        ],
      ),
    );
  }
}
