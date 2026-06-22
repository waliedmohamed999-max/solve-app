// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../orders/presentation/bloc/order_details_cubit.dart';
import '../../../orders/presentation/pages/order_details_page.dart';

class MerchantShellPage extends StatefulWidget {
  const MerchantShellPage({required this.session, super.key});

  final AuthSession session;

  @override
  State<MerchantShellPage> createState() => _MerchantShellPageState();
}

class _MerchantShellPageState extends State<MerchantShellPage> {
  var _index = 0;
  late final List<_ProductSummary> _products =
      List.of(_defaultMerchantProducts);
  late final List<_OrderSummary> _orders =
      _buildMerchantOrders(widget.session.defaultOrderId);
  late final _MerchantPlan _plan = _MerchantPlan.fromRole(widget.session.role);

  void _addProduct(_ProductSummary product) {
    setState(() => _products.insert(0, product));
  }

  void _updateProduct(_ProductSummary product) {
    final index = _products.indexWhere((item) => item.sku == product.sku);
    if (index == -1) return;
    setState(() => _products[index] = product);
  }

  Future<void> _openAddProduct() async {
    setState(() => _index = 2);
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    await _showProductForm(context, onSave: _addProduct);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeDashboard(
        session: widget.session,
        products: _products,
        orders: _orders,
        plan: _plan,
        onAddProduct: _openAddProduct,
      ),
      _OrdersPreview(session: widget.session, orders: _orders),
      _ProductsPreview(
        products: _products,
        plan: _plan,
        onAddProduct: _addProduct,
        onUpdateProduct: _updateProduct,
      ),
      _MorePage(session: widget.session),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: _Brand.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: pages[_index],
          ),
          const Positioned(left: 18, bottom: 88, child: _AssistantBubble()),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _index,
        onChanged: (value) => setState(() => _index = value),
      ),
    );
  }
}

class _Brand {
  const _Brand._();

  static const bg = Color(0xFFF3F7F6);
  static const navy = Color(0xFF0B1F33);
  static const teal = Color(0xFF0F766E);
  static const bright = Color(0xFF14B8A6);
  static const mint = Color(0xFFDFF7EF);
  static const gold = Color(0xFFF4B740);
  static const ink = Color(0xFF102027);
  static const muted = Color(0xFF667985);
  static const border = Color(0xFFE2ECE8);
}

enum _MerchantPlan {
  starter('Starter', 'مجاني', 20, false, false, false),
  growth('Growth', 'SAR 49', 250, true, true, false),
  pro('Pro', 'SAR 149', 1000, true, true, true);

  const _MerchantPlan(
    this.title,
    this.price,
    this.productLimit,
    this.canEditProducts,
    this.canUseReports,
    this.canManageTeam,
  );

  final String title;
  final String price;
  final int productLimit;
  final bool canEditProducts;
  final bool canUseReports;
  final bool canManageTeam;

  static _MerchantPlan fromRole(String? role) {
    final value = (role ?? '').toLowerCase();
    if (value.contains('pro')) return _MerchantPlan.pro;
    if (value.contains('growth')) return _MerchantPlan.growth;
    if (value.contains('starter')) return _MerchantPlan.starter;
    return _MerchantPlan.growth;
  }

  String get permissionSummary {
    if (this == _MerchantPlan.pro) return 'كل الصلاحيات مفعّلة';
    if (this == _MerchantPlan.growth) return 'منتجات وتقارير بدون فريق';
    return 'تشغيل أساسي وحد منتجات محدود';
  }
}

class _HomeDashboard extends StatelessWidget {
  const _HomeDashboard({
    required this.session,
    required this.products,
    required this.orders,
    required this.plan,
    required this.onAddProduct,
  });

  final AuthSession session;
  final List<_ProductSummary> products;
  final List<_OrderSummary> orders;
  final _MerchantPlan plan;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _CommandHeader(session: session)),
        SliverToBoxAdapter(
          child: Transform.translate(
            offset: const Offset(0, -44),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TodayCard(products: products, orders: orders),
                  const SizedBox(height: 14),
                  _QuickToolsCard(onAddProduct: onAddProduct),
                  const SizedBox(height: 14),
                  _StoreHealthCard(products: products, plan: plan),
                  const SizedBox(height: 14),
                  _PlanAccessCard(plan: plan, products: products),
                  const SizedBox(height: 18),
                  const _SectionTitle(
                      title: 'مساعد التاجر', action: 'كل الاقتراحات'),
                  const _SmartSuggestions(),
                  const SizedBox(height: 18),
                  const _SectionTitle(title: 'طلبات تحتاج إجراء'),
                  _LatestOrders(orders: orders),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CommandHeader extends StatelessWidget {
  const _CommandHeader({required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 288,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_Brand.navy, Color(0xFF123F45), _Brand.teal],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(
              left: -54,
              top: 24,
              child: Container(
                width: 155,
                height: 155,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      width: 24, color: Colors.white.withValues(alpha: .06)),
                ),
              ),
            ),
            Positioned(
              right: -28,
              bottom: -28,
              child: Container(
                width: 172,
                height: 172,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .055),
                  borderRadius: BorderRadius.circular(48),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      const _HeaderChip(
                          icon: Icons.notifications_active_outlined,
                          label: '3',
                          badge: true),
                      const SizedBox(width: 8),
                      const _HeaderChip(
                          icon: Icons.account_balance_wallet_outlined,
                          label: '345.40 ﷼'),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.keyboard_arrow_down_rounded,
                                    color: Colors.white, size: 20),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _cleanStoreName(session.storeName),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'حساب تاجر موثّق',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: .68),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const _BrandMark(),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const _OpenStoreBadge(),
                      const Spacer(),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'مركز قيادة متجرك',
                              textAlign: TextAlign.right,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'تابع التشغيل، المبيعات، المخزون، والتنبيهات من مكان واحد.',
                              textAlign: TextAlign.right,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: .72),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: .14),
              blurRadius: 18,
              offset: const Offset(0, 10)),
        ],
      ),
      child: const Center(
        child: Text('نوى',
            style: TextStyle(color: _Brand.teal, fontWeight: FontWeight.w900)),
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip(
      {required this.icon, required this.label, this.badge = false});

  final IconData icon;
  final String label;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              if (badge)
                Positioned(
                  right: -4,
                  top: -5,
                  child: Container(
                    width: 14,
                    height: 14,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: _Brand.gold, shape: BoxShape.circle),
                    child: const Text('3',
                        style: TextStyle(
                            fontSize: 8, fontWeight: FontWeight.w900)),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11)),
        ],
      ),
    );
  }
}

class _OpenStoreBadge extends StatelessWidget {
  const _OpenStoreBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration:
                const BoxDecoration(color: _Brand.gold, shape: BoxShape.circle),
            child: const Icon(Icons.flash_on_rounded, color: _Brand.navy),
          ),
          const SizedBox(height: 8),
          const Text('المتجر مفتوح',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12)),
          const SizedBox(height: 3),
          Text('استقبال الطلبات نشط',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: .64), fontSize: 10)),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.products, required this.orders});

  final List<_ProductSummary> products;
  final List<_OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    final totalSales =
        orders.fold<double>(0, (sum, order) => sum + order.numericAmount);
    final activeOrders =
        orders.where((order) => !order.status.contains('مكتمل')).length;
    final urgentOrders = orders
        .where((order) =>
            order.priority.contains('عاجل') || order.status.contains('تأكيد'))
        .length;
    final lowStock = products.where((product) => product.stock <= 5).length;
    final readyRatio = products.isEmpty
        ? 0
        : (((products.length - lowStock) / products.length) * 100).round();

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const _LiveDot(),
              const SizedBox(width: 8),
              Expanded(
                child: Text('محسوب من بيانات المتجر الحالية',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _Brand.muted, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Text('ملخص اليوم',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900, color: _Brand.ink)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _MainMetric(
                      icon: Icons.payments_outlined,
                      label: 'صافي المبيعات',
                      value: totalSales.toStringAsFixed(
                          totalSales.truncateToDouble() == totalSales ? 0 : 2),
                      suffix: 'SAR',
                      tag: '${orders.length} طلب')),
              const SizedBox(width: 10),
              Expanded(
                  child: _MainMetric(
                      icon: Icons.shopping_bag_outlined,
                      label: 'طلبات تحتاج إجراء',
                      value: '$activeOrders',
                      tag: '$urgentOrders عاجلة')),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: _SmallMetric(
                      title: 'منتجات',
                      value: '${products.length}',
                      icon: Icons.inventory_2_outlined)),
              const SizedBox(width: 8),
              Expanded(
                  child: _SmallMetric(
                      title: 'منخفض',
                      value: '$lowStock',
                      icon: Icons.warning_amber_rounded)),
              const SizedBox(width: 8),
              Expanded(
                  child: _SmallMetric(
                      title: 'جاهزية',
                      value: '$readyRatio%',
                      icon: Icons.verified_outlined)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: _Brand.bright,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: _Brand.bright.withValues(alpha: .45),
              blurRadius: 12,
              spreadRadius: 2)
        ],
      ),
    );
  }
}

class _MainMetric extends StatelessWidget {
  const _MainMetric(
      {required this.icon,
      required this.label,
      required this.value,
      required this.tag,
      this.suffix});

  final IconData icon;
  final String label;
  final String value;
  final String tag;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _Brand.mint.withValues(alpha: .72),
          borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: _Brand.teal, size: 19),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999)),
                child: Text(tag,
                    style: const TextStyle(
                        color: _Brand.teal,
                        fontSize: 10,
                        fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: _Brand.muted)),
          const SizedBox(height: 2),
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              if (suffix != null)
                Text(suffix!,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: _Brand.muted)),
              Text(value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: _Brand.ink, fontWeight: FontWeight.w900)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallMetric extends StatelessWidget {
  const _SmallMetric(
      {required this.title, required this.value, required this.icon});

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: const Color(0xFFF8FAFA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _Brand.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(icon, color: _Brand.teal, size: 18),
          const SizedBox(height: 8),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: _Brand.muted)),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900, color: _Brand.ink)),
        ],
      ),
    );
  }
}

class _QuickToolsCard extends StatelessWidget {
  const _QuickToolsCard({required this.onAddProduct});

  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    final tools = [
      _Tool(Icons.add_box_outlined, 'إضافة منتج', 'صور وسعر ومخزون'),
      _Tool(Icons.local_shipping_outlined, 'تجهيز شحنة', 'طباعة بوليصة'),
      _Tool(Icons.sell_outlined, 'كوبون سريع', 'خصم خلال دقيقة'),
      _Tool(Icons.campaign_outlined, 'حملة واتساب', 'استهداف العملاء'),
    ];

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardHeader(
              title: 'أدوات التاجر السريعة',
              subtitle: 'إجراءات يومية بضغطة واحدة',
              icon: Icons.dashboard_customize_outlined),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tools.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.65),
            itemBuilder: (context, index) => _ToolTile(
              tool: tools[index],
              dark: index == 0,
              onTap: index == 0
                  ? onAddProduct
                  : () => _showComingSoon(context, tools[index].title),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tool {
  const _Tool(this.icon, this.title, this.subtitle,
      [this.badge = 'جاهز', this.color = _Brand.teal]);
  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final Color color;
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.tool,
    required this.dark,
    required this.onTap,
  });

  final _Tool tool;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: dark ? _Brand.navy : const Color(0xFFF8FAFA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: dark ? Colors.transparent : _Brand.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(tool.icon, color: dark ? _Brand.gold : _Brand.teal, size: 22),
            const SizedBox(height: 7),
            Text(tool.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: dark ? Colors.white : _Brand.ink,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(tool.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: dark
                        ? Colors.white.withValues(alpha: .68)
                        : _Brand.muted)),
          ],
        ),
      ),
    );
  }
}

class _StoreHealthCard extends StatelessWidget {
  const _StoreHealthCard({required this.products, required this.plan});

  final List<_ProductSummary> products;
  final _MerchantPlan plan;

  @override
  Widget build(BuildContext context) {
    final lowStock = products
        .where((product) => product.stock > 0 && product.stock <= 5)
        .length;
    final outOfStock = products.where((product) => product.stock == 0).length;
    final stockDetail = outOfStock == 0
        ? '$lowStock منتجات منخفضة تحتاج متابعة'
        : '$lowStock منخفضة و $outOfStock نفدت من المخزون';

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardHeader(
              title: 'صحة التشغيل',
              subtitle: 'جاهزية متجرك لاستقبال الطلبات',
              icon: Icons.health_and_safety_outlined),
          const SizedBox(height: 14),
          const _HealthRow(
              title: 'بوابة الدفع',
              detail: 'Mada و Apple Pay يعملان بدون مشاكل',
              icon: Icons.verified_outlined,
              status: 'ممتاز',
              progress: .96,
              color: _Brand.teal),
          const SizedBox(height: 12),
          _HealthRow(
              title: 'المخزون',
              detail: stockDetail,
              icon: Icons.inventory_2_outlined,
              status: outOfStock > 0 ? 'عاجل' : 'تابع',
              progress: products.isEmpty
                  ? 0
                  : (products.length - lowStock - outOfStock) / products.length,
              color: outOfStock > 0 ? AppTheme.danger : _Brand.gold),
          const SizedBox(height: 12),
          const _HealthRow(
              title: 'الشحن',
              detail: 'متوسط التجهيز 4 ساعات',
              icon: Icons.local_shipping_outlined,
              status: 'سريع',
              progress: .84,
              color: Color(0xFF38BDF8)),
        ],
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  const _HealthRow(
      {required this.title,
      required this.detail,
      required this.icon,
      required this.status,
      required this.progress,
      required this.color});

  final String title;
  final String detail;
  final IconData icon;
  final String status;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(status,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: color, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: color,
                    backgroundColor: color.withValues(alpha: .14)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: _Brand.ink, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(detail,
                  textAlign: TextAlign.right,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: _Brand.muted)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: color, size: 21),
        ),
      ],
    );
  }
}

class _PlanAccessCard extends StatelessWidget {
  const _PlanAccessCard({required this.plan, required this.products});

  final _MerchantPlan plan;
  final List<_ProductSummary> products;

  @override
  Widget build(BuildContext context) {
    final usage = products.length / plan.productLimit;
    final permissions = [
      _PermissionView('إضافة وتعديل المنتجات', plan.canEditProducts),
      _PermissionView('تقارير تفصيلية', plan.canUseReports),
      _PermissionView('إدارة فريق وصلاحيات', plan.canManageTeam),
    ];

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(child: _TinyChip(text: plan.price, color: _Brand.mint)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('باقة ${plan.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: _Brand.ink, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Text(plan.permissionSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: _Brand.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.workspace_premium_outlined, color: _Brand.gold),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: usage.clamp(0, 1),
              minHeight: 8,
              color: usage > .85 ? _Brand.gold : _Brand.teal,
              backgroundColor: const Color(0xFFEAF1EF),
            ),
          ),
          const SizedBox(height: 8),
          Text('${products.length} / ${plan.productLimit} منتج',
              textAlign: TextAlign.right,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: _Brand.muted, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          for (final permission in permissions) ...[
            _PermissionLine(permission: permission),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _PermissionView {
  const _PermissionView(this.label, this.enabled);
  final String label;
  final bool enabled;
}

class _PermissionLine extends StatelessWidget {
  const _PermissionLine({required this.permission});

  final _PermissionView permission;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          permission.enabled
              ? Icons.check_circle_rounded
              : Icons.lock_outline_rounded,
          size: 18,
          color: permission.enabled ? _Brand.teal : _Brand.muted,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(permission.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: permission.enabled ? _Brand.ink : _Brand.muted,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class _SmartSuggestions extends StatelessWidget {
  const _SmartSuggestions();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _SuggestionTile(
            icon: Icons.auto_awesome_rounded,
            title: 'مساعد التاجر يقترح',
            body:
                'أرسل حملة واتساب للعملاء الذين تركوا السلة خلال آخر 48 ساعة.',
            action: 'أنشئ الحملة',
            color: _Brand.navy),
        SizedBox(height: 10),
        _SuggestionTile(
            icon: Icons.warning_amber_rounded,
            title: 'مخزون يحتاج قرار',
            body:
                'لا توجد منتجات بعد. أضف أول منتج ليبدأ حساب المخزون والتنبيهات.',
            action: 'راجع المخزون',
            color: _Brand.gold,
            dark: true),
      ],
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile(
      {required this.icon,
      required this.title,
      required this.body,
      required this.action,
      required this.color,
      this.dark = false});

  final IconData icon;
  final String title;
  final String body;
  final String action;
  final Color color;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? _Brand.ink : Colors.white;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: .18),
              blurRadius: 18,
              offset: const Offset(0, 8))
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.arrow_back_rounded, color: fg.withValues(alpha: .82)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(color: fg, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(body,
                    textAlign: TextAlign.right,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: fg.withValues(alpha: .72))),
                const SizedBox(height: 9),
                Text(action,
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: fg, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: dark ? .48 : .13),
                borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: fg),
          ),
        ],
      ),
    );
  }
}

List<_OrderSummary> _buildMerchantOrders(String? defaultOrderId) {
  return const <_OrderSummary>[];
}

class _LatestOrders extends StatelessWidget {
  const _LatestOrders({required this.orders, this.expanded = false});

  final List<_OrderSummary> orders;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final visible = expanded ? orders : orders.take(3).toList();
    return Column(
      children: [
        for (var i = 0; i < visible.length; i++) ...[
          _OrderTile(order: visible[i]),
          if (i != visible.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _OrderSummary {
  const _OrderSummary({
    required this.number,
    required this.status,
    required this.amount,
    required this.customer,
    required this.payment,
    required this.city,
    required this.minutesAgo,
    required this.priority,
    required this.products,
    required this.color,
  });

  final String number;
  final String status;
  final String amount;
  final String customer;
  final String payment;
  final String city;
  final String minutesAgo;
  final String priority;
  final String products;
  final Color color;

  double get numericAmount =>
      double.tryParse(amount.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final _OrderSummary order;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => _openOrderDetails(context, order.number),
      child: _Card(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _Brand.mint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: _Brand.teal, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.amount,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900, color: _Brand.ink)),
                const SizedBox(height: 3),
                _TinyChip(
                    text: order.priority,
                    color: order.color.withValues(alpha: .14)),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: order.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(order.number,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: _Brand.ink)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                      '${order.customer} • ${order.city} • ${order.minutesAgo}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: _Brand.muted)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    alignment: WrapAlignment.end,
                    children: [
                      _TinyChip(
                          text: order.status, color: const Color(0xFFFFF4D6)),
                      _TinyChip(
                          text: 'مدفوع ${order.payment}', color: _Brand.mint),
                      _TinyChip(
                          text: order.products, color: const Color(0xFFF1F5F9)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersPreview extends StatelessWidget {
  const _OrdersPreview({required this.session, required this.orders});

  final AuthSession session;
  final List<_OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    return _SimplePage(
      title: 'مركز الطلبات',
      subtitle: 'راقب الأولويات، جهّز الشحنات، وقلّل زمن المعالجة.',
      icon: Icons.shopping_bag_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrdersCommandCard(orders: orders),
          const SizedBox(height: 14),
          _OrderStats(orders: orders),
          const SizedBox(height: 12),
          _OrderFilterBar(orders: orders),
          const SizedBox(height: 12),
          _FulfillmentCard(orders: orders),
          const SizedBox(height: 16),
          const _SectionTitle(title: 'قائمة الطلبات', action: 'تصدير'),
          _LatestOrders(
              orders: _buildMerchantOrders(session.defaultOrderId),
              expanded: true),
          const SizedBox(height: 16),
          _OrderPipeline(orders: orders),
        ],
      ),
    );
  }
}

class _OrdersCommandCard extends StatelessWidget {
  const _OrdersCommandCard({required this.orders});

  final List<_OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [_Brand.navy, Color(0xFF14393D), _Brand.teal],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.flash_on_rounded, color: _Brand.gold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('أولوية التشغيل الآن',
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text(' طلبات حالية ولا توجد نافذة شحن مجدولة',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: Colors.white.withValues(alpha: .72))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: const [
                Expanded(
                    child: _OrderCommandMetric(
                        label: 'متوسط التجهيز',
                        value: '3.4س',
                        icon: Icons.timer_outlined)),
                SizedBox(width: 10),
                Expanded(
                    child: _OrderCommandMetric(
                        label: 'ملتزم بالوقت',
                        value: '94%',
                        icon: Icons.verified_outlined)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCommandMetric extends StatelessWidget {
  const _OrderCommandMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: _Brand.gold, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w900)),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: Colors.white.withValues(alpha: .70))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderFilterBar extends StatelessWidget {
  const _OrderFilterBar({required this.orders});

  final List<_OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    final filters = [
      _OrderFilter('الكل', '17'),
      _OrderFilter('جديد', '4'),
      _OrderFilter('تجهيز', '7'),
      _OrderFilter('شحن', '3'),
      _OrderFilter('مرتجع', '1'),
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        reverse: true,
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selected = index == 0;
          final filter = filters[index];
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _showComingSoon(context, 'تم اختيار ${filter.label}'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected ? _Brand.teal : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: selected ? _Brand.teal : _Brand.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(filter.count,
                      style: TextStyle(
                          color: selected ? Colors.white : _Brand.teal,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(width: 6),
                  Text(filter.label,
                      style: TextStyle(
                          color: selected ? Colors.white : _Brand.ink,
                          fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderFilter {
  const _OrderFilter(this.label, this.count);
  final String label;
  final String count;
}

class _FulfillmentCard extends StatelessWidget {
  const _FulfillmentCard({required this.orders});

  final List<_OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardHeader(
            title: 'جاهزية التشغيل',
            subtitle: 'تقدم تجهيز طلبات اليوم',
            icon: Icons.fact_check_outlined,
          ),
          const SizedBox(height: 16),
          const _HealthRow(
            icon: Icons.inventory_2_outlined,
            title: 'تجهيز المنتجات',
            detail: '7 من 9 طلبات جاهزة للملصقات',
            status: '78%',
            progress: .78,
            color: _Brand.teal,
          ),
          const SizedBox(height: 12),
          const _HealthRow(
            icon: Icons.local_shipping_outlined,
            title: 'استلام شركة الشحن',
            detail: 'نافذة الاستلام التالية 5:30 م',
            status: '64%',
            progress: .64,
            color: _Brand.gold,
          ),
        ],
      ),
    );
  }
}

class _OrderPipeline extends StatelessWidget {
  const _OrderPipeline({required this.orders});

  final List<_OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    final steps = [
      _PipelineStep('استلام', '12', _Brand.navy),
      _PipelineStep('تجهيز', '7', _Brand.gold),
      _PipelineStep('شحن', '3', _Brand.teal),
      _PipelineStep('اكتمل', '18', AppTheme.success),
    ];

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardHeader(
            title: 'مسار اليوم',
            subtitle: 'توزيع الطلبات حسب المرحلة',
            icon: Icons.route_outlined,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                Expanded(child: _PipelinePill(step: steps[i])),
                if (i != steps.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PipelineStep {
  const _PipelineStep(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;
}

class _PipelinePill extends StatelessWidget {
  const _PipelinePill({required this.step});

  final _PipelineStep step;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: step.color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(step.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: step.color,
                    fontWeight: FontWeight.w900,
                  )),
          const SizedBox(height: 2),
          Text(step.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: _Brand.muted,
                    fontWeight: FontWeight.w800,
                  )),
        ],
      ),
    );
  }
}

class _OrderStats extends StatelessWidget {
  const _OrderStats({required this.orders});

  final List<_OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _OrderStat(
          '${orders.length}', 'جديد', Icons.fiber_new_rounded, _Brand.teal),
      const _OrderStat('0', 'تجهيز', Icons.inventory_2_outlined, _Brand.gold),
      const _OrderStat(
          '0', 'شحن', Icons.local_shipping_outlined, Color(0xFF0EA5E9)),
      const _OrderStat(
          '0', 'مرتجع', Icons.assignment_return_outlined, AppTheme.danger),
    ];

    return _Card(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            Expanded(child: _OrderStatTile(stat: stats[i])),
            if (i != stats.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _OrderStat {
  const _OrderStat(this.value, this.label, this.icon, this.color);
  final String value;
  final String label;
  final IconData icon;
  final Color color;
}

class _OrderStatTile extends StatelessWidget {
  const _OrderStatTile({required this.stat});

  final _OrderStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: stat.color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(stat.icon, color: stat.color, size: 19),
          const SizedBox(height: 6),
          Text(stat.value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: stat.color, fontWeight: FontWeight.w900)),
          Text(stat.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: _Brand.muted,
                    fontWeight: FontWeight.w800,
                  )),
        ],
      ),
    );
  }
}

class _ProductsPreview extends StatelessWidget {
  const _ProductsPreview({
    required this.products,
    required this.plan,
    required this.onAddProduct,
    required this.onUpdateProduct,
  });

  final List<_ProductSummary> products;
  final _MerchantPlan plan;
  final ValueChanged<_ProductSummary> onAddProduct;
  final ValueChanged<_ProductSummary> onUpdateProduct;

  bool get _canAddProduct =>
      plan.canEditProducts && products.length < plan.productLimit;

  void _showPermissionMessage(BuildContext context) {
    final message = plan.canEditProducts
        ? 'وصلت للحد الأقصى في باقة ${plan.title}'
        : 'إضافة وتعديل المنتجات غير متاحة في باقة ${plan.title}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openProductFormWithPermission(BuildContext context) async {
    if (!_canAddProduct) {
      _showPermissionMessage(context);
      return;
    }
    await _showProductForm(context, onSave: onAddProduct);
  }

  void _saveProductWithPermission(
      BuildContext context, _ProductSummary product) {
    if (!_canAddProduct) {
      _showPermissionMessage(context);
      return;
    }
    onAddProduct(product);
  }

  @override
  Widget build(BuildContext context) {
    return _SimplePage(
      title: 'مركز المنتجات',
      subtitle: 'تحكم بالمخزون، التسعير، والظهور من شاشة واحدة.',
      icon: Icons.inventory_2_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProductCommandCard(
              products: products,
              onAddProduct: () => _openProductFormWithPermission(context)),
          const SizedBox(height: 14),
          _InventoryStatsCard(products: products),
          const SizedBox(height: 14),
          const _ProductSearchCard(),
          const SizedBox(height: 14),
          const _SectionTitle(title: 'تنبيهات المخزون', action: 'توريد سريع'),
          _StockAlertsCard(products: products),
          const SizedBox(height: 16),
          _SectionTitle(
            title: 'المنتجات النشطة',
            action: 'إضافة منتج',
            onAction: () => _openProductFormWithPermission(context),
          ),
          _ProductListCard(
            products: products,
            onAddProduct: (product) =>
                _saveProductWithPermission(context, product),
            onOpenAddProduct: () => _openProductFormWithPermission(context),
            onUpdateProduct: onUpdateProduct,
          ),
          const SizedBox(height: 16),
          const _ProductToolsGrid(),
        ],
      ),
    );
  }
}

class _ProductCommandCard extends StatelessWidget {
  const _ProductCommandCard(
      {required this.products, required this.onAddProduct});

  final List<_ProductSummary> products;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    final lowStock = products
        .where((product) => product.stock > 0 && product.stock <= 5)
        .length;
    final outOfStock = products.where((product) => product.stock == 0).length;
    final inventoryValue = products.fold<int>(
        0, (sum, product) => sum + product.numericPrice * product.stock);

    return _Card(
      padding: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [_Brand.navy, Color(0xFF123F45), _Brand.teal],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child:
                      const Icon(Icons.auto_graph_rounded, color: _Brand.gold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('أداء كتالوج اليوم',
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text('$lowStock منخفضة و $outOfStock نافدة تحتاج قرار',
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: Colors.white.withValues(alpha: .72))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _ProductHeroMetric(
                        label: 'إجمالي المنتجات',
                        value: '${products.length}',
                        trend: 'نشط')),
                const SizedBox(width: 10),
                Expanded(
                    child: _ProductHeroMetric(
                        label: 'قيمة المخزون',
                        value: '${(inventoryValue / 1000).toStringAsFixed(1)}K',
                        trend: 'SAR')),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onAddProduct,
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('إضافة منتج'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _Brand.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductHeroMetric extends StatelessWidget {
  const _ProductHeroMetric({
    required this.label,
    required this.value,
    required this.trend,
  });

  final String label;
  final String value;
  final String trend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.white.withValues(alpha: .68))),
          const SizedBox(height: 4),
          Row(
            children: [
              Flexible(child: _TinyChip(text: trend, color: _Brand.gold)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InventoryStatsCard extends StatelessWidget {
  const _InventoryStatsCard({required this.products});

  final List<_ProductSummary> products;

  @override
  Widget build(BuildContext context) {
    final lowStock = products
        .where((product) => product.stock > 0 && product.stock <= 5)
        .length;
    final outOfStock = products.where((product) => product.stock == 0).length;
    final hidden =
        products.where((product) => product.visibility.contains('مخفي')).length;
    final stats = [
      _ProductStat('${products.length}', 'منتج', Icons.inventory_2_outlined,
          _Brand.teal),
      _ProductStat(
          '$lowStock', 'منخفض', Icons.warning_amber_rounded, _Brand.gold),
      _ProductStat('$hidden', 'مخفي', Icons.visibility_off_outlined,
          const Color(0xFF64748B)),
      _ProductStat('$outOfStock', 'نفد', Icons.remove_shopping_cart_outlined,
          AppTheme.danger),
    ];

    return _Card(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            Expanded(child: _ProductStatTile(stat: stats[i])),
            if (i != stats.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _ProductStat {
  const _ProductStat(this.value, this.label, this.icon, this.color);
  final String value;
  final String label;
  final IconData icon;
  final Color color;
}

class _ProductStatTile extends StatelessWidget {
  const _ProductStatTile({required this.stat});

  final _ProductStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: stat.color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(stat.icon, color: stat.color, size: 19),
          const SizedBox(height: 6),
          Text(stat.value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: stat.color, fontWeight: FontWeight.w900)),
          Text(stat.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: _Brand.muted,
                    fontWeight: FontWeight.w800,
                  )),
        ],
      ),
    );
  }
}

class _ProductSearchCard extends StatelessWidget {
  const _ProductSearchCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.search_rounded, color: _Brand.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text('ابحث باسم المنتج أو SKU',
                    textAlign: TextAlign.right,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: _Brand.muted)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(child: _FilterPill(label: 'الكل', selected: true)),
              SizedBox(width: 8),
              Expanded(child: _FilterPill(label: 'منخفض')),
              SizedBox(width: 8),
              Expanded(child: _FilterPill(label: 'الأكثر مبيعاً')),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => _showComingSoon(context, 'فلتر $label'),
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _Brand.teal : const Color(0xFFF8FAFA),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? _Brand.teal : _Brand.border),
        ),
        child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? Colors.white : _Brand.ink,
                  fontWeight: FontWeight.w900,
                )),
      ),
    );
  }
}

class _StockAlertsCard extends StatelessWidget {
  const _StockAlertsCard({required this.products});

  final List<_ProductSummary> products;

  @override
  Widget build(BuildContext context) {
    final alerts = products.where((product) => product.stock <= 5).toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));

    return _Card(
      padding: const EdgeInsets.all(12),
      child: alerts.isEmpty
          ? const _EmptyState(
              icon: Icons.verified_outlined,
              title: 'المخزون مستقر',
              subtitle: 'لا توجد منتجات منخفضة أو نافدة حالياً.',
            )
          : Column(
              children: [
                for (var i = 0; i < alerts.take(3).length; i++) ...[
                  _StockAlertTile(
                    icon: alerts[i].stock == 0
                        ? Icons.visibility_off_outlined
                        : Icons.warning_amber_rounded,
                    title: alerts[i].name,
                    subtitle: alerts[i].stock == 0
                        ? 'مخفي من المتجر بسبب نفاد المخزون'
                        : 'باقي ${alerts[i].stock} قطع فقط، راجع التوريد',
                    action: alerts[i].stock == 0 ? 'توريد الآن' : 'توريد',
                    progress: alerts[i].stock == 0
                        ? .04
                        : (alerts[i].stock / 20).clamp(.08, .9),
                    color: alerts[i].color,
                  ),
                  if (i != alerts.take(3).length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }
}

class _StockAlertTile extends StatelessWidget {
  const _StockAlertTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.progress,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String action;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _showComingSoon(context, action),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .80),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      _TinyChip(text: action, color: Colors.white),
                      const Spacer(),
                      Flexible(
                        child: Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                    color: _Brand.ink,
                                    fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: _Brand.muted)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: color,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _defaultMerchantProducts = <_ProductSummary>[];

class _ProductListCard extends StatelessWidget {
  const _ProductListCard({
    required this.products,
    required this.onAddProduct,
    required this.onOpenAddProduct,
    required this.onUpdateProduct,
  });

  final List<_ProductSummary> products;
  final ValueChanged<_ProductSummary> onAddProduct;
  final VoidCallback onOpenAddProduct;
  final ValueChanged<_ProductSummary> onUpdateProduct;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return _Card(
        padding: const EdgeInsets.all(18),
        child: _EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'لا توجد منتجات بعد',
          subtitle: 'أضف أول منتج ليظهر هنا وفي الداشبورد مباشرة.',
          actionLabel: 'إضافة منتج',
          onAction: onOpenAddProduct,
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < products.length; i++) ...[
          _ProductRow(
            product: products[i],
            onEdit: () => _showProductForm(
              context,
              product: products[i],
              onSave: onUpdateProduct,
            ),
          ),
          if (i != products.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ProductSummary {
  const _ProductSummary({
    required this.name,
    required this.sku,
    required this.price,
    required this.stock,
    required this.sales,
    required this.reserved,
    required this.category,
    required this.status,
    required this.visibility,
    required this.margin,
    required this.lastUpdate,
    required this.supplier,
    required this.description,
    required this.color,
    required this.icon,
  });

  final String name;
  final String sku;
  final String price;
  final int stock;
  final int sales;
  final int reserved;
  final String category;
  final String status;
  final String visibility;
  final String margin;
  final String lastUpdate;
  final String supplier;
  final String description;
  final Color color;
  final IconData icon;

  int get availableStock => stock - reserved < 0 ? 0 : stock - reserved;
  int get numericPrice =>
      int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  String get stockLabel => stock == 0 ? 'نفد المخزون' : '$stock قطعة';

  _ProductSummary copyWith({
    String? name,
    String? sku,
    String? price,
    int? stock,
    int? sales,
    int? reserved,
    String? category,
    String? status,
    String? visibility,
    String? margin,
    String? lastUpdate,
    String? supplier,
    String? description,
    Color? color,
    IconData? icon,
  }) {
    return _ProductSummary(
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      sales: sales ?? this.sales,
      reserved: reserved ?? this.reserved,
      category: category ?? this.category,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      margin: margin ?? this.margin,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      supplier: supplier ?? this.supplier,
      description: description ?? this.description,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product, required this.onEdit});

  final _ProductSummary product;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final stockProgress =
        product.stock == 0 ? .03 : (product.stock / 30).clamp(.08, 1.0);

    return _Card(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _openProductDetails(context, product, onEdit: onEdit),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 19),
                    tooltip: 'تعديل المنتج',
                  ),
                  const SizedBox(width: 8),
                  _TinyChip(
                      text: product.status,
                      color: product.color.withValues(alpha: .16)),
                  const Spacer(),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: product.color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(product.icon, color: product.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: _Brand.ink)),
                        const SizedBox(height: 3),
                        Text('${product.sku} • ${product.category}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: _Brand.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ProductMiniMetric(label: 'السعر', value: product.price),
                  const SizedBox(width: 8),
                  _ProductMiniMetric(
                      label: 'مبيعات', value: '${product.sales}'),
                  const SizedBox(width: 8),
                  _ProductMiniMetric(
                      label: 'متاح', value: '${product.availableStock}'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: stockProgress.toDouble(),
                        minHeight: 7,
                        color: product.color,
                        backgroundColor: const Color(0xFFEAF1EF),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(product.stockLabel,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: product.color, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductMiniMetric extends StatelessWidget {
  const _ProductMiniMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _Brand.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: _Brand.ink, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: _Brand.muted)),
          ],
        ),
      ),
    );
  }
}

Future<void> _showProductForm(
  BuildContext context, {
  _ProductSummary? product,
  required ValueChanged<_ProductSummary> onSave,
}) async {
  final result = await showModalBottomSheet<_ProductSummary>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ProductFormSheet(product: product),
  );

  if (result != null) onSave(result);
}

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({this.product});

  final _ProductSummary? product;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _categoryController;
  late final TextEditingController _supplierController;
  late final TextEditingController _descriptionController;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _skuController = TextEditingController(
        text: product?.sku ??
            'SKU-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}');
    _priceController =
        TextEditingController(text: product?.numericPrice.toString() ?? '');
    _stockController =
        TextEditingController(text: product?.stock.toString() ?? '');
    _categoryController = TextEditingController(text: product?.category ?? '');
    _supplierController = TextEditingController(text: product?.supplier ?? '');
    _descriptionController =
        TextEditingController(text: product?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _categoryController.dispose();
    _supplierController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .92),
        decoration: const BoxDecoration(
          color: Color(0xFFF6FAF9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            18,
            12,
            18,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4DEDD),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _Brand.mint,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.inventory_2_outlined,
                          color: _Brand.teal),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_isEditing ? 'تعديل المنتج' : 'إضافة منتج',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                      color: _Brand.ink,
                                      fontWeight: FontWeight.w900)),
                          const SizedBox(height: 3),
                          Text(
                              'البيانات ستظهر فوراً في مركز المنتجات والداشبورد',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: _Brand.muted, height: 1.4)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _ProductFormField(
                  controller: _nameController,
                  label: 'اسم المنتج',
                  icon: Icons.sell_outlined,
                  validator: _required('اكتب اسم المنتج'),
                ),
                const SizedBox(height: 12),
                _ProductFormField(
                  controller: _skuController,
                  label: 'SKU',
                  icon: Icons.qr_code_2_rounded,
                  enabled: !_isEditing,
                  validator: _required('اكتب رمز SKU'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ProductFormField(
                        controller: _priceController,
                        label: 'السعر SAR',
                        icon: Icons.payments_outlined,
                        keyboardType: TextInputType.number,
                        validator: _number('اكتب السعر'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ProductFormField(
                        controller: _stockController,
                        label: 'المخزون',
                        icon: Icons.inventory_outlined,
                        keyboardType: TextInputType.number,
                        validator: _number('اكتب المخزون'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ProductFormField(
                  controller: _categoryController,
                  label: 'التصنيف',
                  icon: Icons.category_outlined,
                  validator: _required('اكتب التصنيف'),
                ),
                const SizedBox(height: 12),
                _ProductFormField(
                  controller: _supplierController,
                  label: 'المورد',
                  icon: Icons.local_shipping_outlined,
                  validator: _required('اكتب اسم المورد'),
                ),
                const SizedBox(height: 12),
                _ProductFormField(
                  controller: _descriptionController,
                  label: 'وصف المنتج',
                  icon: Icons.notes_outlined,
                  maxLines: 3,
                  validator: _required('اكتب وصف المنتج'),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _save,
                  icon: Icon(_isEditing
                      ? Icons.save_outlined
                      : Icons.add_box_outlined),
                  label: Text(_isEditing ? 'حفظ التعديل' : 'إضافة المنتج'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: _Brand.navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? Function(String?) _required(String message) {
    return (value) => (value?.trim() ?? '').isEmpty ? message : null;
  }

  String? Function(String?) _number(String message) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return message;
      if (int.tryParse(text) == null) return 'اكتب رقم صحيح';
      return null;
    };
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final stock = int.parse(_stockController.text.trim());
    final status = stock == 0
        ? 'نفد'
        : stock <= 5
            ? 'منخفض'
            : 'نشط';
    final visibility = stock == 0 ? 'مخفي بسبب نفاد المخزون' : 'ظاهر في المتجر';
    final color = stock == 0
        ? AppTheme.danger
        : stock <= 5
            ? _Brand.gold
            : _Brand.teal;
    final icon = _iconForCategory(_categoryController.text.trim());
    final price = '${int.parse(_priceController.text.trim())} SAR';

    final base = widget.product;
    final product = (base ??
            _ProductSummary(
              name: '',
              sku: '',
              price: '',
              stock: 0,
              sales: 0,
              reserved: 0,
              category: '',
              status: '',
              visibility: '',
              margin: '30%',
              lastUpdate: '',
              supplier: '',
              description: '',
              color: _Brand.teal,
              icon: Icons.inventory_2_outlined,
            ))
        .copyWith(
      name: _nameController.text.trim(),
      sku: _skuController.text.trim(),
      price: price,
      stock: stock,
      category: _categoryController.text.trim(),
      supplier: _supplierController.text.trim(),
      description: _descriptionController.text.trim(),
      status: status,
      visibility: visibility,
      lastUpdate: _isEditing ? 'الآن' : 'أضيف الآن',
      color: color,
      icon: icon,
    );

    Navigator.of(context).pop(product);
  }

  IconData _iconForCategory(String category) {
    if (category.contains('أزياء')) return Icons.checkroom_outlined;
    if (category.contains('جمال') || category.contains('عناية')) {
      return Icons.spa_outlined;
    }
    if (category.contains('إكس')) return Icons.shopping_bag_outlined;
    return Icons.inventory_2_outlined;
  }
}

class _ProductFormField extends StatelessWidget {
  const _ProductFormField({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.enabled = true,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool enabled;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _Brand.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _Brand.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _Brand.teal, width: 1.4),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: _Brand.teal, size: 32),
        const SizedBox(height: 10),
        Text(title,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: _Brand.ink, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: _Brand.muted, height: 1.4)),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_rounded),
            label: Text(actionLabel!),
          ),
        ],
      ],
    );
  }
}

void _openProductDetails(BuildContext context, _ProductSummary product,
    {required VoidCallback onEdit}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>
        _ProductDetailsSheet(product: product, onEdit: onEdit),
  );
}

class _ProductDetailsSheet extends StatelessWidget {
  const _ProductDetailsSheet({required this.product, required this.onEdit});

  final _ProductSummary product;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .88,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFF6FAF9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4DEDD),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: product.color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(product.icon, color: product.color, size: 30),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('تفاصيل المنتج',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    color: _Brand.muted,
                                    fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text(product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                    color: _Brand.ink,
                                    fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _ProductStatusBanner(product: product),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _ProductDetailMetric(
                      label: 'السعر',
                      value: product.price,
                      icon: Icons.payments_outlined,
                      color: _Brand.teal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProductDetailMetric(
                      label: 'المخزون',
                      value: product.stockLabel,
                      icon: Icons.inventory_2_outlined,
                      color: product.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ProductDetailMetric(
                      label: 'المبيعات',
                      value: '${product.sales} طلب',
                      icon: Icons.trending_up_rounded,
                      color: _Brand.navy,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProductDetailMetric(
                      label: 'المتاح',
                      value: '${product.availableStock} قطعة',
                      icon: Icons.fact_check_outlined,
                      color: _Brand.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Card(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProductInfoLine(label: 'SKU', value: product.sku),
                    _ProductInfoLine(label: 'التصنيف', value: product.category),
                    _ProductInfoLine(
                        label: 'الظهور', value: product.visibility),
                    _ProductInfoLine(label: 'الهامش', value: product.margin),
                    _ProductInfoLine(label: 'المورد', value: product.supplier),
                    _ProductInfoLine(
                        label: 'آخر تحديث', value: product.lastUpdate),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Card(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('وصف المنتج',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: _Brand.ink, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(product.description,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: _Brand.muted, height: 1.5)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onEdit();
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('تعديل'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _showComingSoon(context, 'توريد ${product.name}'),
                      icon: const Icon(Icons.add_box_outlined),
                      label: const Text('توريد'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductStatusBanner extends StatelessWidget {
  const _ProductStatusBanner({required this.product});

  final _ProductSummary product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: product.color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: product.color.withValues(alpha: .18)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: product.color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.status,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: _Brand.ink, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(product.visibility,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: _Brand.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductDetailMetric extends StatelessWidget {
  const _ProductDetailMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 8),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: _Brand.ink, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: _Brand.muted)),
        ],
      ),
    );
  }
}

class _ProductInfoLine extends StatelessWidget {
  const _ProductInfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: _Brand.muted, fontWeight: FontWeight.w700)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.left,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: _Brand.ink, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _ProductToolsGrid extends StatelessWidget {
  const _ProductToolsGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ProductTool(
            icon: Icons.qr_code_2_rounded,
            title: 'ماسح SKU',
            body: 'أضف أو عدّل المنتج من الباركود مباشرة.',
            color: _Brand.teal),
        SizedBox(height: 10),
        _ProductTool(
            icon: Icons.bolt_outlined,
            title: 'تسعير سريع',
            body: 'طبّق خصم مؤقت على المنتجات البطيئة.',
            color: _Brand.gold),
        SizedBox(height: 10),
        _ProductTool(
            icon: Icons.photo_camera_outlined,
            title: 'تحسين الصور',
            body: 'راجع المنتجات التي تحتاج صورة أو وصف أوضح.',
            color: Color(0xFF0EA5E9)),
      ],
    );
  }
}

class _ProductTool extends StatelessWidget {
  const _ProductTool({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => _showComingSoon(context, title),
      child: _Card(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.arrow_back_rounded, color: _Brand.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: _Brand.muted)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(18)),
                child: Icon(icon, color: color)),
          ],
        ),
      ),
    );
  }
}

class _MorePage extends StatelessWidget {
  const _MorePage({required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ToolsHeader(session: session),
                  const SizedBox(height: 14),
                  const _ToolsCommandCard(),
                  const SizedBox(height: 14),
                  const _SearchTool(),
                  const SizedBox(height: 12),
                  const _ToolsFilterRow(),
                  const SizedBox(height: 14),
                  const _ToolGrid(),
                  const SizedBox(height: 14),
                  const _AutomationCard(),
                  const SizedBox(height: 14),
                  _MenuCard(
                    title: 'إدارة المتجر',
                    items: [
                      _MenuItem(Icons.storefront_outlined, 'إعدادات المتجر',
                          subtitle: 'البيانات، الفروع، وسياسات المتجر',
                          onTap: () => _showComingSoon(
                              context, 'إعدادات المتجر جاهزة للربط')),
                      _MenuItem(Icons.palette_outlined, 'هوية وثيم المتجر',
                          subtitle: 'الألوان، الشعار، وصفحات الواجهة',
                          onTap: () => _showComingSoon(context, 'هوية المتجر')),
                      _MenuItem(Icons.star_border_rounded, 'التقييمات',
                          subtitle: 'ردود العملاء ونقاط التحسين',
                          onTap: () => _showComingSoon(context, 'التقييمات')),
                      _MenuItem(Icons.people_outline_rounded, 'العملاء',
                          subtitle: 'شرائح العملاء وسجل الشراء',
                          onTap: () => _showComingSoon(context, 'العملاء')),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _MenuCard(
                    title: 'الحساب والأمان',
                    items: [
                      _MenuItem(
                          Icons.account_balance_wallet_outlined, 'المحفظة',
                          subtitle: 'الرصيد، التسويات، وطلبات السحب',
                          onTap: () => _showComingSoon(context, 'المحفظة')),
                      _MenuItem(Icons.receipt_long_outlined, 'إدارة الاشتراك',
                          subtitle: 'الخطة والفواتير وحدود الاستخدام',
                          onTap: () =>
                              _showComingSoon(context, 'إدارة الاشتراك')),
                      _MenuItem(Icons.security_outlined, 'الصلاحيات والأمان',
                          subtitle: 'الموظفون، الأدوار، وسجل الدخول',
                          onTap: () =>
                              _showComingSoon(context, 'الصلاحيات والأمان')),
                      _MenuItem(Icons.logout_rounded, 'تسجيل الخروج',
                          subtitle: 'إنهاء الجلسة من هذا الجهاز',
                          danger: true,
                          onTap: () => context.read<AuthCubit>().logout()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolsHeader extends StatelessWidget {
  const _ToolsHeader({required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _Brand.border),
          ),
          child: const Icon(Icons.tune_rounded, color: _Brand.teal),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('مركز الأدوات',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _Brand.ink, fontWeight: FontWeight.w900)),
              Text(session.storeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: _Brand.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ToolsCommandCard extends StatelessWidget {
  const _ToolsCommandCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [_Brand.navy, Color(0xFF123F45), _Brand.teal],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.widgets_rounded, color: _Brand.gold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('لوحة تشغيل الأدوات',
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text('اختصارات ذكية لإدارة الدعم، العروض، والتكاملات',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: Colors.white.withValues(alpha: .72))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: const [
                Expanded(
                  child: _ToolCommandMetric(
                    icon: Icons.auto_mode_rounded,
                    value: '6',
                    label: 'أتمتة نشطة',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _ToolCommandMetric(
                    icon: Icons.extension_rounded,
                    value: '12',
                    label: 'تكامل متاح',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolCommandMetric extends StatelessWidget {
  const _ToolCommandMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: _Brand.gold, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w900)),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: Colors.white.withValues(alpha: .70))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchTool extends StatelessWidget {
  const _SearchTool();

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: _Brand.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text('ابحث عن أداة: منتج، كوبون، شحنة، موظف...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: _Brand.muted)),
          ),
        ],
      ),
    );
  }
}

class _ToolsFilterRow extends StatelessWidget {
  const _ToolsFilterRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _ToolFilterPill(label: 'الكل', selected: true)),
        SizedBox(width: 8),
        Expanded(child: _ToolFilterPill(label: 'تشغيل')),
        SizedBox(width: 8),
        Expanded(child: _ToolFilterPill(label: 'تسويق')),
      ],
    );
  }
}

class _ToolFilterPill extends StatelessWidget {
  const _ToolFilterPill({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => _showComingSoon(context, 'فلتر $label'),
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _Brand.teal : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? _Brand.teal : _Brand.border),
        ),
        child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? Colors.white : _Brand.ink,
                  fontWeight: FontWeight.w900,
                )),
      ),
    );
  }
}

class _ToolGrid extends StatelessWidget {
  const _ToolGrid();

  @override
  Widget build(BuildContext context) {
    final tools = [
      _Tool(Icons.headset_mic_outlined, 'الدعم', 'تذاكر ومحادثات', '4 مفتوحة',
          _Brand.teal),
      _Tool(Icons.analytics_outlined, 'التقارير', 'مبيعات وقنوات', 'تحديث الآن',
          const Color(0xFF0EA5E9)),
      _Tool(Icons.local_offer_outlined, 'العروض', 'كوبونات وباقات', '2 نشطة',
          _Brand.gold),
      _Tool(Icons.integration_instructions_outlined, 'التكاملات', 'دفع وشحن',
          '8 متصلة', AppTheme.success),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tools.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) => _ToolGridTile(tool: tools[index]),
    );
  }
}

class _ToolGridTile extends StatelessWidget {
  const _ToolGridTile({required this.tool});

  final _Tool tool;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => _showComingSoon(context, tool.title),
      child: _Card(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Flexible(
                  child: _TinyChip(
                      text: tool.badge,
                      color: tool.color.withValues(alpha: .12)),
                ),
                const SizedBox(width: 6),
                Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                        color: tool.color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(15)),
                    child: Icon(tool.icon, color: tool.color)),
              ],
            ),
            const Spacer(),
            Text(tool.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(tool.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: _Brand.muted)),
          ],
        ),
      ),
    );
  }
}

class _AutomationCard extends StatefulWidget {
  const _AutomationCard();

  @override
  State<_AutomationCard> createState() => _AutomationCardState();
}

class _AutomationCardState extends State<_AutomationCard> {
  var _shippingMessage = true;
  var _stockAlert = true;
  var _dailyReport = false;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardHeader(
            title: 'أتمتة جاهزة',
            subtitle: 'إجراءات تتنفذ حسب حالة الطلب أو المخزون',
            icon: Icons.auto_mode_rounded,
          ),
          const SizedBox(height: 14),
          _AutomationSwitch(
            value: _shippingMessage,
            icon: Icons.mark_email_read_outlined,
            title: 'رسالة عند الشحن',
            subtitle: 'إشعار العميل برقم التتبع تلقائياً',
            color: _Brand.teal,
            onChanged: (value) => setState(() => _shippingMessage = value),
          ),
          const SizedBox(height: 8),
          _AutomationSwitch(
            value: _stockAlert,
            icon: Icons.inventory_outlined,
            title: 'تنبيه انخفاض المخزون',
            subtitle: 'إرسال تنبيه عند الوصول للحد الأدنى',
            color: _Brand.gold,
            onChanged: (value) => setState(() => _stockAlert = value),
          ),
          const SizedBox(height: 8),
          _AutomationSwitch(
            value: _dailyReport,
            icon: Icons.summarize_outlined,
            title: 'ملخص نهاية اليوم',
            subtitle: 'تقرير مبيعات وطلبات يصل للإدارة',
            color: const Color(0xFF0EA5E9),
            onChanged: (value) => setState(() => _dailyReport = value),
          ),
        ],
      ),
    );
  }
}

class _AutomationSwitch extends StatelessWidget {
  const _AutomationSwitch({
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onChanged,
  });

  final bool value;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: value ? color.withValues(alpha: .08) : const Color(0xFFF8FAFA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Switch.adaptive(value: value, onChanged: onChanged),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: _Brand.ink, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: _Brand.muted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.title, required this.items});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(title,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: _Brand.muted, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 4),
          for (final item in items)
            ListTile(
              onTap: item.onTap,
              leading: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
              trailing: Icon(item.icon,
                  color: item.danger ? AppTheme.danger : _Brand.teal),
              title: Text(item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: item.danger ? AppTheme.danger : _Brand.ink)),
              subtitle: item.subtitle == null
                  ? null
                  : Text(item.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right),
            ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.title,
      {this.subtitle, this.danger = false, this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool danger;
  final VoidCallback? onTap;
}

class _SimplePage extends StatelessWidget {
  const _SimplePage(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.child});

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                        color: _Brand.navy,
                        borderRadius: BorderRadius.circular(18)),
                    child: Icon(icon, color: _Brand.gold)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                  color: _Brand.ink,
                                  fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text(subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: _Brand.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader(
      {required this.title, required this.subtitle, required this.icon});

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth.isFinite
            ? (constraints.maxWidth - 46).clamp(120.0, 230.0)
            : 230.0;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: _Brand.mint,
                    borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, color: _Brand.teal, size: 20)),
            const SizedBox(width: 10),
            SizedBox(
              width: available,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: _Brand.ink, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: _Brand.muted)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          if (action != null)
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed:
                      onAction ?? () => _showComingSoon(context, action!),
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: Text(action!, overflow: TextOverflow.ellipsis),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: _Brand.ink, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onChanged});

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
      _NavItem(
          Icons.shopping_bag_outlined, Icons.shopping_bag_rounded, 'الطلبات'),
      _NavItem(
          Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'المنتجات'),
      _NavItem(Icons.widgets_outlined, Icons.widgets_rounded, 'الأدوات'),
    ];

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _Brand.border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .09),
                blurRadius: 24,
                offset: const Offset(0, 10))
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                  child: _NavButton(
                      item: items[i],
                      selected: i == currentIndex,
                      onTap: () => onChanged(i))),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton(
      {required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? _Brand.teal : _Brand.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
            color: selected ? _Brand.mint : Colors.transparent,
            borderRadius: BorderRadius.circular(22)),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(selected ? item.selectedIcon : item.icon, color: color),
              const SizedBox(height: 3),
              Text(item.label,
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w900, color: color))
            ]),
            if (selected)
              Positioned(
                  top: 5,
                  child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                          color: _Brand.gold, shape: BoxShape.circle))),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_Brand.teal, _Brand.navy]),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: _Brand.teal.withValues(alpha: .28),
                  blurRadius: 18,
                  offset: const Offset(0, 8))
            ],
          ),
          child: const Icon(Icons.support_agent_rounded, color: Colors.white),
        ),
        Positioned(
          right: -3,
          top: -3,
          child: Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration:
                const BoxDecoration(color: _Brand.gold, shape: BoxShape.circle),
            child: const Text('AI',
                style: TextStyle(
                    color: _Brand.navy,
                    fontSize: 9,
                    fontWeight: FontWeight.w900)),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: .08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: _Brand.border),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class _TinyChip extends StatelessWidget {
  const _TinyChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Text(text,
          style: const TextStyle(
              color: _Brand.ink, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}

void _openOrderDetails(BuildContext context, String orderId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => sl<OrderDetailsCubit>()..loadOrder(orderId),
        child: OrderDetailsPage(orderId: orderId),
      ),
    ),
  );
}

void _showComingSoon(BuildContext context, String label) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
          '$label جاهز داخل الواجهة، وسيتم ربطه بالـ API عند توفر المسار.'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: _Brand.navy,
    ),
  );
}

String _cleanStoreName(String value) {
  if (value.trim().isEmpty) return 'متجري';
  return value.replaceAll('متجر ', '').trim();
}
