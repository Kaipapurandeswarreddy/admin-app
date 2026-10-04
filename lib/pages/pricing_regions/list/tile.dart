import 'package:admin/models/pricing_region.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

class PricingRegionTile extends StatelessWidget {
  const PricingRegionTile({super.key, required this.region, required this.onPrices, required this.onRefresh, required this.onDelete});

  final PricingRegion region;
  final VoidCallback onPrices;
  final VoidCallback onRefresh;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(onPressed: (_) => onRefresh(), icon: Icons.refresh, label: "Refresh"),
          SlidableAction(onPressed: (_) => onDelete(), icon: Icons.delete, label: "Delete"),
        ],
      ),
      child: ListTile(
        leading: Icon(Icons.map, color: context.theme.colorScheme.primary),
        title: Text(region.name, style: context.textTheme.titleMedium),
        subtitle: Text("${region.level.isNotEmpty ? region.level : 'area'} · ${region.cellCount} boxes (res ${region.cellRes})${region.displayName.isNotEmpty ? '\n${region.displayName}' : ''}",
            style: context.textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
        isThreeLine: true,
        trailing: TextButton(onPressed: onPrices, child: Text("Prices".tr)),
        onTap: onPrices,
      ),
    );
  }
}
