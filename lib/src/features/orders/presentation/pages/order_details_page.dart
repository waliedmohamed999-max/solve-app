import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/merchant_order.dart';
import '../bloc/order_details_cubit.dart';
import '../bloc/order_details_state.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({
    required this.orderId,
    super.key,
  });

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderDetailsCubit, OrderDetailsState>(
      listenWhen: (previous, current) {
        return previous.errorMessage != current.errorMessage ||
            previous.successMessage != current.successMessage;
      },
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);

        if (state.successMessage != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppTheme.success,
            ),
          );
        }

        if (state.errorMessage != null &&
            state.status != OrderDetailsStatus.failure) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppTheme.danger,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('تفاصيل الطلب'),
                Text(
                  state.order?.orderNumber ?? orderId,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            actions: [
              IconButton.filledTonal(
                tooltip: 'تحديث',
                onPressed: state.isLoading
                    ? null
                    : () => context.read<OrderDetailsCubit>().loadOrder(
                          state.order?.id ?? orderId,
                        ),
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: _Body(orderId: orderId, state: state),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.orderId,
    required this.state,
  });

  final String orderId;
  final OrderDetailsState state;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && state.order == null) {
      return const _LoadingView();
    }

    if (state.status == OrderDetailsStatus.failure && state.order == null) {
      return _FailureView(
        message: state.errorMessage ?? 'تعذر تحميل الطلب.',
        onRetry: () => context.read<OrderDetailsCubit>().loadOrder(orderId),
      );
    }

    final order = state.order;
    if (order == null) {
      return const _EmptyView();
    }

    return RefreshIndicator(
      onRefresh: () => context.read<OrderDetailsCubit>().loadOrder(order.id),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _OrderHeroCard(
                            order: order, isUpdating: state.isUpdating),
                        const SizedBox(height: 16),
                        _QuickActions(
                            order: order, isUpdating: state.isUpdating),
                        const SizedBox(height: 16),
                        _DetailsGrid(order: order),
                        const SizedBox(height: 16),
                        _OrderItemsCard(order: order),
                        const SizedBox(height: 16),
                        _TimelineCard(order: order),
                        const SizedBox(height: 16),
                        _NotesCard(order: order),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderHeroCard extends StatelessWidget {
  const _OrderHeroCard({
    required this.order,
    required this.isUpdating,
  });

  final MerchantOrder order;
  final bool isUpdating;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF111827),
            Color(0xFF302B63),
            Color(0xFF6D5DF6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.24),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 680;

            final info = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StatusChip(status: order.status, label: order.statusLabel),
                    if (isUpdating) ...[
                      const SizedBox(width: 10),
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  order.orderNumber,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'طلب من ${order.customerName} • ${order.createdAt}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.74),
                      ),
                ),
              ],
            );

            final total = Container(
              width: compact ? double.infinity : 250,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إجمالي الطلب',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.total,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _SoftBadge(
                    icon: Icons.payments_outlined,
                    label: order.paymentStatus,
                    foreground: Colors.white,
                    background: Colors.white.withValues(alpha: 0.12),
                  ),
                ],
              ),
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  const SizedBox(height: 18),
                  total,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: info),
                const SizedBox(width: 18),
                total,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.order,
    required this.isUpdating,
  });

  final MerchantOrder order;
  final bool isUpdating;

  @override
  Widget build(BuildContext context) {
    const statuses = [
      OrderStatus.processing,
      OrderStatus.ready,
      OrderStatus.delivery,
      OrderStatus.completed,
      OrderStatus.cancelled,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bolt_rounded, color: AppTheme.accent),
                const SizedBox(width: 8),
                Text(
                  'إجراءات سريعة',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final status in statuses)
                  _StatusActionButton(
                    status: status,
                    selected: order.status == status,
                    disabled: isUpdating,
                    onPressed: () {
                      context.read<OrderDetailsCubit>().changeStatus(status);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusActionButton extends StatelessWidget {
  const _StatusActionButton({
    required this.status,
    required this.selected,
    required this.disabled,
    required this.onPressed,
  });

  final OrderStatus status;
  final bool selected;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);

    return FilledButton.tonalIcon(
      onPressed: selected || disabled ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: selected ? color : color.withValues(alpha: 0.08),
        foregroundColor: selected ? Colors.white : color,
        disabledBackgroundColor: selected
            ? color.withValues(alpha: 0.75)
            : color.withValues(alpha: 0.05),
        disabledForegroundColor: selected ? Colors.white : color,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      icon: Icon(_statusIcon(status), size: 19),
      label: Text(status.arabicLabel),
    );
  }
}

class _DetailsGrid extends StatelessWidget {
  const _DetailsGrid({required this.order});

  final MerchantOrder order;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 620
                ? 2
                : 1;
        const gap = 14.0;
        final width = (constraints.maxWidth - (gap * (columns - 1))) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(
              width: width,
              child: _InfoCard(
                icon: Icons.person_outline_rounded,
                title: 'بيانات العميل',
                children: [
                  _MetaRow(label: 'الاسم', value: order.customerName),
                  _MetaRow(label: 'الجوال', value: order.customerPhone ?? '-'),
                  _MetaRow(label: 'البريد', value: order.customerEmail ?? '-'),
                ],
              ),
            ),
            SizedBox(
              width: width,
              child: _InfoCard(
                icon: Icons.local_shipping_outlined,
                title: 'الشحن والتسليم',
                children: [
                  _MetaRow(label: 'المدينة', value: order.city ?? '-'),
                  _MetaRow(label: 'العنوان', value: order.address ?? '-'),
                  _MetaRow(
                    label: 'طريقة الشحن',
                    value: order.shippingMethod ?? order.shippingStatus ?? '-',
                  ),
                ],
              ),
            ),
            SizedBox(
              width: width,
              child: _InfoCard(
                icon: Icons.account_balance_wallet_outlined,
                title: 'الدفع والفاتورة',
                children: [
                  _MetaRow(label: 'الحالة', value: order.paymentStatus),
                  _MetaRow(label: 'الطريقة', value: order.paymentMethod ?? '-'),
                  _MetaRow(label: 'المصدر', value: order.source ?? '-'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OrderItemsCard extends StatelessWidget {
  const _OrderItemsCard({required this.order});

  final MerchantOrder order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(
              icon: Icons.shopping_bag_outlined,
              title: 'منتجات الطلب',
              trailing: '${order.items.length} منتج',
            ),
            const SizedBox(height: 14),
            if (order.items.isEmpty)
              const _MutedText('لا توجد منتجات مسجلة لهذا الطلب.')
            else
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'SKU: ${item.sku ?? '-'} • الكمية: ${item.quantity}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.black54,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.lineTotal ?? item.price,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const Divider(height: 28),
            _PriceLine(
                label: 'المجموع الفرعي', value: order.subtotal ?? order.total),
            _PriceLine(label: 'الخصم', value: order.discount ?? '0 ر.س'),
            _PriceLine(label: 'الشحن', value: order.shippingFee ?? '0 ر.س'),
            _PriceLine(label: 'الضريبة', value: order.tax ?? '0 ر.س'),
            const SizedBox(height: 8),
            _PriceLine(
              label: 'الإجمالي',
              value: order.total,
              emphasized: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.order});

  final MerchantOrder order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle(
              icon: Icons.timeline_rounded,
              title: 'مسار الطلب',
            ),
            const SizedBox(height: 18),
            if (order.timeline.isEmpty)
              const _MutedText('لم يتم تسجيل أحداث بعد.')
            else
              for (var index = 0; index < order.timeline.length; index++)
                _TimelineTile(
                  step: order.timeline[index],
                  isLast: index == order.timeline.length - 1,
                ),
          ],
        ),
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.step,
    required this.isLast,
  });

  final OrderTimelineStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = step.isDone ? AppTheme.success : AppTheme.warning;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.28),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Icon(
                  step.isDone ? Icons.check_rounded : Icons.schedule_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    color: color.withValues(alpha: 0.18),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.time,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.black54,
                        ),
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

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.order});

  final MerchantOrder order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle(
              icon: Icons.sticky_note_2_outlined,
              title: 'ملاحظات داخلية',
            ),
            const SizedBox(height: 14),
            if (order.notes.isEmpty)
              const _MutedText('لا توجد ملاحظات داخلية على الطلب.')
            else
              ...order.notes.map(
                (note) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(note.body),
                      const SizedBox(height: 8),
                      Text(
                        '${note.actor} • ${note.createdAt}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.black54,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(icon: icon, title: title),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.accent, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (trailing != null)
          _SoftBadge(
            icon: Icons.layers_outlined,
            label: trailing!,
            foreground: AppTheme.brand,
            background: AppTheme.surface,
          ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.black54,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyLarge;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: style?.copyWith(
                color: emphasized ? AppTheme.brand : Colors.black54,
                fontWeight: emphasized ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: style?.copyWith(
              fontWeight: emphasized ? FontWeight.w900 : FontWeight.w800,
              color: emphasized ? AppTheme.brand : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
    required this.label,
  });

  final OrderStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon(status), color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _SoftBadge extends StatelessWidget {
  const _SoftBadge({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.black54,
          ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.accent),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded,
                    size: 46, color: AppTheme.danger),
                const SizedBox(height: 14),
                Text(
                  'لم نتمكن من تحميل الطلب',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('لا توجد بيانات للطلب.'));
  }
}

Color _statusColor(OrderStatus status) {
  return switch (status) {
    OrderStatus.completed => AppTheme.success,
    OrderStatus.cancelled => AppTheme.danger,
    OrderStatus.delivery || OrderStatus.ready => AppTheme.accent,
    OrderStatus.processing => AppTheme.warning,
    OrderStatus.returnRequested ||
    OrderStatus.returned =>
      const Color(0xFF0EA5E9),
    OrderStatus.newOrder => AppTheme.brand,
  };
}

IconData _statusIcon(OrderStatus status) {
  return switch (status) {
    OrderStatus.newOrder => Icons.fiber_new_rounded,
    OrderStatus.processing => Icons.inventory_2_outlined,
    OrderStatus.ready => Icons.task_alt_rounded,
    OrderStatus.delivery => Icons.local_shipping_outlined,
    OrderStatus.completed => Icons.verified_rounded,
    OrderStatus.cancelled => Icons.cancel_outlined,
    OrderStatus.returnRequested => Icons.assignment_return_outlined,
    OrderStatus.returned => Icons.undo_rounded,
  };
}
