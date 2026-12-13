import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money_manager/core/controller/i_controller.dart';
import 'package:money_manager/core/controller/my_work_site_controller.dart';
import 'package:t_widgets/t_widgets.dart';

class MoneyHomeMenu extends StatefulWidget {
  const new({super.key});

  @override
  State<MoneyHomeMenu> createState() => _MoneyHomeMenuState();

  static Future<void> show(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => MoneyHomeMenu(),
    );
  }
}

class _MoneyHomeMenuState extends State<MoneyHomeMenu> {
  final con = ControllerManager.read<MyWorkSiteController>();

  @override
  Widget build(BuildContext context) {
    return TScrollableColumn(
      children: [
        StreamBuilder(
          stream: con.db.events.all,
          builder: (context, asyncSnapshot) {
            return ListTile(
              title: Text(
                'Clean Database',
                style: TextStyle(fontSize: 16, fontWeight: .bold),
              ),
              subtitle: Text(
                'Deleted Count: ${con.db.state.deletedCount}\nDeleted Sized: ${con.db.state.deletedSize.fileSizeLabel()}',
                style: TextStyle(fontSize: 12, fontWeight: .w300),
              ),
              onTap: con.db.state.deletedCount == 0
                  ? null
                  : () {
                      con.db.compact();
                    },
            );
          },
        ),
        SizedBox(height: 80),
      ],
    );
  }
}
