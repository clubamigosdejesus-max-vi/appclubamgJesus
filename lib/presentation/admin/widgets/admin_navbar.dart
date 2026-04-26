import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminNavbar extends StatelessWidget {
  final int currentIndex;
  const AdminNavbar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(context, 0, Icons.download),
          _buildNavItem(context, 1, Icons.home),
          _buildNavItem(context, 2, Icons.bar_chart),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () {
        switch (index) {
          case 0:
            context.go('/admin/descargas');
            break;
          case 1:
            context.go('/admin/home');
            break;
          case 2:
            context.go('/admin/graficos');
            break;
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 32),
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              )
            : null,
        child: Icon(
          icon,
          color: isSelected ? Colors.blueAccent : Colors.black45,
          size: 28,
        ),
      ),
    );
  }
}
