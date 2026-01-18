import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tabs/overview_tab.dart';
import 'tabs/customer_wise_tab.dart';
import 'tabs/payments_tab.dart';
import 'tabs/trends_tab.dart';
import '../../widgets/reports/reports_filter_section.dart';

class AdvancedReportsScreen extends ConsumerStatefulWidget {
  const AdvancedReportsScreen({super.key});

  @override
  ConsumerState<AdvancedReportsScreen> createState() => _AdvancedReportsScreenState();
}

class _AdvancedReportsScreenState extends ConsumerState<AdvancedReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        elevation: 0,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // Filter Section
                  const ReportsFilterSection(),
                  
                  // Tab Bar
                  Material(
                    color: Theme.of(context).colorScheme.surface,
                    elevation: 1,
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: false,
                      tabs: const [
                        Tab(
                          icon: Icon(Icons.dashboard_outlined),
                          text: 'Overview',
                        ),
                        Tab(
                          icon: Icon(Icons.people_outlined),
                          text: 'Customers',
                        ),
                        Tab(
                          icon: Icon(Icons.payments_outlined),
                          text: 'Payments',
                        ),
                        Tab(
                          icon: Icon(Icons.trending_up_outlined),
                          text: 'Trends',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: const [
            OverviewTab(),
            CustomerWiseTab(),
            PaymentsTab(),
            TrendsTab(),
          ],
        ),
      ),
    );
  }
}
