import 'package:flutter/material.dart';
import 'landing.dart';
import 'cart.dart';
import 'category.dart';
import 'profile.dart';
import 'data/cart_data.dart';
import 'theme/app_theme.dart';
import 'widgets/store_widgets.dart';

class Landingscreen extends StatefulWidget {
  const Landingscreen({super.key});
  @override
  State<Landingscreen> createState() => _LandingscreenState();
}

class _LandingscreenState extends State<Landingscreen> {
  int currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<Widget> screen = const [
    Landing(),
    CategoryScreen(),
    CartScreen(),
    Profile(),
  ];

  void onSelectedItem(int index) => setState(() => currentIndex = index);

  @override
  Widget build(BuildContext context) => Scaffold(
    key: _scaffoldKey,
    appBar: PreferredSize(
      preferredSize: const Size.fromHeight(68),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: AppHeader(
            onNotificationTap: () => onSelectedItem(2),
            onLogoTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ),
      ),
    ),
    drawer: Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'MtongaMart',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            for (final item in [
              (0, Icons.home_outlined, 'Home'),
              (1, Icons.grid_view_outlined, 'Categories'),
              (2, Icons.shopping_cart_outlined, 'Cart'),
              (3, Icons.person_outline, 'Profile'),
            ])
              ListTile(
                leading: Icon(
                  item.$2,
                  color: currentIndex == item.$1
                      ? AppColors.green
                      : AppColors.muted,
                ),
                title: Text(
                  item.$3,
                  style: TextStyle(
                    color: currentIndex == item.$1
                        ? AppColors.green
                        : AppColors.ink,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onSelectedItem(item.$1);
                },
              ),
          ],
        ),
      ),
    ),
    body: IndexedStack(index: currentIndex, children: screen),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Container(
        height: 68,
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            _navItem(0, Icons.home_outlined, 'Home'),
            _navItem(1, Icons.grid_view_outlined, 'Categories'),
            _navItem(2, Icons.shopping_cart_outlined, 'Cart'),
            _navItem(3, Icons.person_outline, 'Profile'),
          ],
        ),
      ),
    ),
  );

  Widget _navItem(int index, IconData icon, String label) {
    final selected = currentIndex == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: () => onSelectedItem(index),
          child: SizedBox(
            height: 68,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 30,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        icon,
                        color: selected ? AppColors.green : AppColors.muted,
                        size: 24,
                      ),
                      if (index == 2)
                        ListenableBuilder(
                          listenable: cart,
                          builder: (context, _) => Positioned(
                            right: -12,
                            top: -7,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 17,
                                minHeight: 17,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${cart.items.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: selected ? AppColors.green : AppColors.muted,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
