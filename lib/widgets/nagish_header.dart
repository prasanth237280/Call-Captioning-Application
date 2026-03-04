import 'package:flutter/material.dart';

class NagishHeader extends StatelessWidget {
  final BuildContext context;
  final bool showProfileIcon;
  final VoidCallback? onProfileTap;

  const NagishHeader({
    required this.context,
    this.showProfileIcon = true,
    this.onProfileTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: showProfileIcon
                ? Padding(
                    padding: const EdgeInsets.only(top: 2.0, right: 8.0),
                    child: IconButton(
                      icon: Icon(Icons.account_circle, size: 26),
                      onPressed: onProfileTap ?? () {},
                    ),
                  )
                : SizedBox.shrink(),
          ),
          Align(
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 8),
                Image.asset('assets/nagish_logo.png', height: 32),
                SizedBox(height: 4),
                Text(
                  'NAGISH INDIA',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 1),
                Text(
                  'Accessible Communication Platform',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
