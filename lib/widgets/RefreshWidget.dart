import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/RefreshViewModel.dart';


class RefreshWidget extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;

  RefreshWidget({required this.child, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final refreshViewModel = Provider.of<RefreshViewModel>(context, listen: false);

    return RefreshIndicator(
      onRefresh: () => refreshViewModel.performRefresh(onRefresh),
      child: child,
    );
  }
}
