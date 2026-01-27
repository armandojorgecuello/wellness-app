import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../molecules/login_header.dart';
import '../organisms/login_form.dart';

class LoginScaffold extends StatelessWidget {
  const LoginScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = context.getResponsiveHorizontalPadding();
    final padding = context.getResponsivePadding();
    
    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: padding,
          ),
          child: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LoginHeader(),
                LoginForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
