import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money_manager/core/controller/i_controller.dart';
import 'package:money_manager/core/controller/saving_controller.dart';
import 'package:money_manager/platforms/pages/saving/money_transcation_detail_sheet.dart';
import 'package:money_manager/core/models/worker/my_work_site.dart';
import 'package:money_manager/core/models/saving/money_transcation.dart';
import 'package:money_manager/platforms/pages/saving/saving_transcation_sheet.dart';
import 'package:intl/intl.dart';
import 'package:money_manager/ui/index.dart';

class SavingHomePage extends StatefulWidget {
  const new({super.key, required this.site});
  final MyWorkSite site;

  @override
  State<SavingHomePage> createState() => _SavingHomePageState();
}

class _SavingHomePageState extends State<SavingHomePage> {
  ThemeData get theme => Theme.of(context);
  ColorScheme get colorScheme => theme.colorScheme;
  late MyWorkSite site;

  final con = ControllerManager.read<SavingController>();

  @override
  void initState() {
    site = widget.site;
    con.fetchList(site.id);
    super.initState();
  }

  final currentDate = DateTime.now();

  Future<void> init() async {
    await con.fetchList(widget.site.id);
  }

  double currentBlance(List<MoneyTransaction> list) {
    double amount = 0;
    for (var val in list) {
      if (val.isIncome) {
        amount += val.amount;
      }
      if (val.isExpense) {
        amount -= val.amount;
      }
    }
    return amount;
  }

  String formatMoney(double amount) {
    final formatter = NumberFormat('#,###', 'en_US');
    return formatter.format(amount);
  }

  void addTranscation(MoneyTransactionType type) async {
    await SavingTranscationSheet.show(
      context,
      type: type,
      site: widget.site,
      onSaved: (trans) {
        con.add(trans);
      },
    );
  }

  void editTranscation(MoneyTransaction trans) async {
    await SavingTranscationSheet.show(
      context,
      type: trans.type,
      site: widget.site,
      editTrans: trans,
      onSaved: (update) {
        con.update(trans.generatedId, update);
      },
    );
  }

  void delTrans(MoneyTransaction trans) async {
    final conf = await showConfirmDialog(
      context,
      'Want To Delete?',
      confirmColor: col.error,
      confirmForegroundColor: col.onError,
      confirmText: 'Delete Forever!',
    );
    if (!conf) return;
    if (trans.generatedId == -1) {
      return;
    }
    con.delete(trans);
  }

  void showItemDetail(MoneyTransaction trans) async {
    MoneyTranscationDetailSheet.show(context, transaction: trans);
  }

  void showItemMenu(MoneyTransaction trans) async {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            spacing: 12,
            children: [
              ListTile(
                tileColor: col.surfaceContainer,
                shape: RoundedRectangleBorder(borderRadius: .circular(14)),
                leading: Icon(Icons.edit_document),
                title: Text('Edit'),
                onTap: () {
                  context.pop();
                  editTranscation(trans);
                },
              ),
              ListTile(
                tileColor: col.errorContainer,
                shape: RoundedRectangleBorder(borderRadius: .circular(14)),
                leading: Icon(Icons.delete_forever_outlined),
                title: Text('Delete'),
                onTap: () {
                  context.pop();
                  delTrans(trans);
                },
              ),
              SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  ColorScheme get col => Theme.of(context).colorScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // final colorScheme = theme.colorScheme;

    return Scaffold(
      body: StreamBuilder(
        stream: con.events.whereType<SavingDataChanged>(),
        builder: (context, asyncSnapshot) {
          if (con.isLoading) {
            return Center(child: Loader.random());
          }

          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                title: Text(
                  site.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  if (TPlatform.isDesktop)
                    IconButton(
                      onPressed: init,
                      icon: const Icon(Icons.refresh_outlined),
                      tooltip: 'Refresh',
                    ),
                ],
              ),

              SliverToBoxAdapter(child: _header),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: _transList(con.list),
              ),
            ],
          );
        },
      ),
    );
  }

  Row _appbar() {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            site.type.typeIcon,
            color: colorScheme.onPrimaryContainer,
            size: 27,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                site.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                site.type.typeName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget get _header {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _appbar(),

          const SizedBox(height: 24),

          // Balance Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 19,
                      color: colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Current Balance',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Text(
                  '${formatMoney(currentBlance(con.list))} MMK',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Your current savings balance',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer.withValues(
                      alpha: 0.75,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.add_circle_outline,
                  label: 'Income',
                  isIncome: true,
                  onTap: () => addTranscation(.income),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.remove_circle_outline,
                  label: 'Expense',
                  isIncome: false,
                  onTap: () => addTranscation(.expense),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Text(
                'Transactions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${con.list.length} records',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _transList(List<MoneyTransaction> list) {
    if (list.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 42,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  'စာရင်း မရှိပါ...',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverList.separated(
      itemCount: list.length,
      itemBuilder: (context, index) {
        return _transListItem(list[index]);
      },
      separatorBuilder: (context, index) {
        return const SizedBox(height: 8);
      },
    );
  }

  Widget _transListItem(MoneyTransaction trans) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isIncome = trans.isIncome;

    final statusColor = isIncome
        ? (theme.brightness == Brightness.dark
              ? const Color(0xFF81C995)
              : const Color(0xFF27834A))
        : (theme.brightness == Brightness.dark
              ? const Color(0xFFFF8A80)
              : const Color(0xFFD13B36));

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showItemDetail(trans),
        onLongPress: () => showItemMenu(trans),
        onSecondaryTap: () => showItemMenu(trans),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(trans.category.icon, color: statusColor, size: 22),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trans.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      trans.description.isNotEmpty
                          ? trans.description
                          : trans.category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      trans.dateLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Flexible(
                child: Text(
                  '${isIncome ? '+' : '-'}${formatMoney(trans.amount)} ကျပ်',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isIncome;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final color = isIncome
        ? isDark
              ? const Color(0xFF81C995)
              : const Color(0xFF27834A)
        : isDark
        ? const Color(0xFFFF8A80)
        : const Color(0xFFD13B36);

    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 21),
              const SizedBox(width: 9),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
