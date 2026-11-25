import 'package:flutter/material.dart';
import 'Landing.dart';
import 'cart.dart';
import 'category.dart';
import 'profile.dart';
import '../data/cart_data.dart';
import 'features/authentication/presentation/widgets/mtonga_mart_logo.dart';

class Landingscreen extends StatefulWidget {
  const Landingscreen({super.key});

  @override
  State<Landingscreen> createState() => _LandingscreenState();
}

class _LandingscreenState extends State<Landingscreen> {
  int currentIndex = 0;

  final List<Widget> screen = [
    Landing(),
    CategoryScreen(),
    CartScreen(),
    Profile(),
  ];
  void onSelectedItem(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: authBackground,
      appBar: AppBar(
        backgroundColor: authBackground,
        foregroundColor: authNavy,
        elevation: 0,
        titleSpacing: 4,
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Open navigation menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded),
          ),
        ),
        title: const MtongaMartLogo(iconSize: 38, fontSize: 21),

        actions: [
          // Cart
          ListenableBuilder(
            listenable: cart,
            builder: (context, child) {
              return Stack(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFD9DEDC),
                        width: 1.5,
                      ),
                    ),
                    child: IconButton(
                      tooltip: 'Open cart',
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        onSelectedItem(2);
                      },
                      icon: const Icon(Icons.shopping_cart_outlined, size: 23),
                    ),
                  ),

                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      height: 20,
                      width: 20,
                      decoration: const BoxDecoration(
                        color: authGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          "${cart.items.length}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,

        elevation: 10,

        child: Column(
          children: [
            DrawerHeader(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [const MtongaMartLogo()],
              ),
            ),
            ListTile(
              leading: IconButton(
                onPressed: () {},
                icon: Icon(Icons.home, size: 30),
              ),
              title: Text(
                "Home",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              onTap: () {
                Navigator.pop(context);

                onSelectedItem(0);
              },
            ),
            ListTile(
              leading: IconButton(
                onPressed: () {},
                icon: Icon(Icons.grid_view_sharp, size: 30),
              ),
              title: Text(
                "Category",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              onTap: () {
                Navigator.pop(context);
                onSelectedItem(1);
              },
            ),
            ListTile(
              leading: IconButton(
                onPressed: () {},
                icon: Icon(Icons.shopping_cart, size: 30),
              ),
              title: Text(
                "Cart",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              onTap: () {
                Navigator.pop(context);
                onSelectedItem(2);
              },
            ),

            ListTile(
              // splashColor: Colors.teal.withOpacity(0.2),
              //hoverColor: Colors.teal.withOpacity(0.1),
              leading: IconButton(
                onPressed: () {},
                icon: Icon(Icons.person, size: 30),
              ),
              title: Text(
                "Profile",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              onTap: () {
                Navigator.pop(context);
                onSelectedItem(3);
              },
            ),
          ],
        ),
      ),
      body: screen[currentIndex],

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Color(0x120B2545),
                blurRadius: 18,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              _navItem(0, Icons.home_outlined, 'Home'),
              _navItem(1, Icons.grid_view_outlined, 'Category'),
              _navItem(2, Icons.shopping_cart_outlined, 'Cart'),
              _navItem(3, Icons.person_outline, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = currentIndex == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: () => onSelectedItem(index),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: EdgeInsets.symmetric(
              horizontal: selected ? 8 : 2,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE3F3EB) : Colors.transparent,
              borderRadius: BorderRadius.circular(32),
            ),
            child: selected
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: authGreen, size: 24),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: authGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: const Color(0xFF5B6B7C), size: 24),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF5B6B7C),
                          fontSize: 12,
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
