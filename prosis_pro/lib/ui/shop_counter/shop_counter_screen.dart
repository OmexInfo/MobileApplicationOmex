import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/shop_counter/customers_models.dart';
import 'package:prosis_pro/data/shop_counter/orders_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/routes/route_args.dart';

class ShopCounterScreen extends StatefulWidget {
  const ShopCounterScreen({super.key});

  @override
  State<ShopCounterScreen> createState() => _ShopCounterScreenState();
}

class _ShopCounterScreenState extends State<ShopCounterScreen>
    with TickerProviderStateMixin {
  final TextEditingController _customersSearchController =
      TextEditingController();
  final TextEditingController _ordersSearchController = TextEditingController();
  late TabController _tabController;
  List<CustomerItem> _customers = const [];
  bool _customersLoading = true;
  String? _customersError;
  List<OrderItem> _orders = const [];
  bool _ordersLoading = true;
  String? _ordersError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCustomers();
    _loadOrders();
  }

  @override
  void dispose() {
    _customersSearchController.dispose();
    _ordersSearchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0063a5),
        elevation: 0,
        title: Text(
          appText(context, 'Shop Counter'),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: FaIcon(
            FontAwesomeIcons.arrowLeft,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            tabs: [
              Tab(text: appText(context, 'Customers')),
              Tab(
                child: DefaultTextStyle.merge(
                  style: const TextStyle(fontSize: 12, height: 1.2),
                  child: Text(
                    appText(context, 'Estimates / Work Order / Invoices'),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    softWrap: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildCustomersTab(), _buildEstimatesTab()],
      ),
    );
  }

  Widget _buildCustomersTab() {
    final query = _customersSearchController.text.trim().toLowerCase();
    final filteredCustomers = query.isEmpty
        ? _customers
        : _customers.where((customer) {
            final name = _buildCustomerName(customer).toLowerCase();
            final company = (customer.company ?? '').toLowerCase();
            final email = (customer.email ?? '').toLowerCase();
            return name.contains(query) ||
                company.contains(query) ||
                email.contains(query);
          }).toList();
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 12),
          color: Colors.white,
          child: TextField(
            controller: _customersSearchController,
            decoration: InputDecoration(
              hintText: appText(context, 'Search customers...'),
              hintStyle: TextStyle(color: Colors.grey[400]),
              prefixIcon: Center(
                widthFactor: 1.0,
                child: FaIcon(
                  FontAwesomeIcons.magnifyingGlass,
                  color: Colors.grey[600],
                  size: 18,
                ),
              ),
              suffixIcon: _customersSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: FaIcon(
                        FontAwesomeIcons.xmark,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _customersSearchController.clear();
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Color(0xFF0063a5), width: 1),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: (value) => setState(() {}),
          ),
        ),
        Expanded(child: _buildCustomersList(filteredCustomers)),
      ],
    );
  }

  Widget _buildCustomersList(List<CustomerItem> customers) {
    if (_customersLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_customersError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _customersError ?? appText(context, 'Unable to load customers.'),
            style: TextStyle(color: Colors.red.shade700),
          ),
        ),
      );
    }
    if (customers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 75, 0, 0),
          child: Column(
            children: [
              Image.asset("assets/images/engine_not_found.png", height: 350),
              Text(
                appText(context, 'No customers found'),
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final customer = customers[index];
        final name = _buildCustomerName(customer);
        final phone = customer.phone?.trim().isNotEmpty == true
            ? customer.phone!
            : (customer.cell ?? '');
        final createdByLine = (customer.creatorName?.trim().isNotEmpty == true)
            ? customer.creatorName!.trim()
            : (customer.createdBy != null
                  ? customer.createdBy.toString()
                  : '—');
        return _buildCustomerCard(
          name: name,
          company: customer.company ?? '',
          phone: phone,
          email: customer.email,
          accountNumber: customer.acct,
          customerId: customer.id?.toString(),
          createdByLine: createdByLine,
        );
      },
    );
  }

  String _buildCustomerName(CustomerItem customer) {
    final first = customer.firstName?.trim() ?? '';
    final last = customer.lastName?.trim() ?? '';
    final full = [first, last].where((part) => part.isNotEmpty).join(' ');
    return full.isNotEmpty ? full : (customer.company ?? 'Customer');
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _customersLoading = true;
      _customersError = null;
    });
    try {
      final items = await AppServices.customersRepository.fetchCustomers();
      if (!mounted) return;
      setState(() {
        _customers = items;
        _customersLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _customers = const [];
        _customersError = e.toString();
        _customersLoading = false;
      });
    }
  }

  Future<void> _loadOrders() async {
    setState(() {
      _ordersLoading = true;
      _ordersError = null;
    });
    try {
      final items = await AppServices.customersRepository.fetchOrders();
      if (!mounted) return;
      setState(() {
        _orders = items;
        _ordersLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _orders = const [];
        _ordersError = e.toString();
        _ordersLoading = false;
      });
    }
  }

  Widget _buildOrdersList(List<OrderItem> orders) {
    if (_ordersLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_ordersError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _ordersError ?? appText(context, 'Unable to load orders.'),
            style: TextStyle(color: Colors.red.shade700),
          ),
        ),
      );
    }

    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 75, 0, 0),
          child: Column(
            children: [
              Image.asset("assets/images/engine_not_found.png", height: 350),
              Text(
                appText(context, 'No orders found'),
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final orderCreatedBy = (order.creatorName?.trim().isNotEmpty == true)
            ? order.creatorName!.trim()
            : '—';
        return _buildOrderCard(
          jobNumber: order.number?.toString() ?? '—',
          workOrderId: order.id?.toString() ?? order.number?.toString() ?? '—',
          type: order.type ?? 'Work Order',
          date: _formatOrderDate(order.createDate),
          customer: order.customerName ?? 'Customer',
          company: order.company ?? '',
          status: order.status ?? '',
          statusColor: _statusColor(order.status),
          amount: _formatAmount(order.amount),
          createdByLine: orderCreatedBy,
        );
      },
    );
  }

  String _formatOrderDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    return raw.split('T').first;
  }

  String _formatAmount(double? amount) {
    if (amount == null) return '0.00';
    return amount.toStringAsFixed(2);
  }

  Color _statusColor(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'paid':
      case 'completed':
        return const Color(0xFF4CAF50);
      case 'in progress':
        return const Color(0xFF1976D2);
      case 'need approval':
        return const Color(0xFFD32F2F);
      case 'waiting for pickup':
        return const Color(0xFF9E9E9E);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  Widget _buildCustomerCard({
    required String name,
    required String company,
    required String phone,
    String? email,
    String? accountNumber,
    String? customerId,
    required String createdByLine,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          left: BorderSide(color: const Color(0xFF0063a5), width: 3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final id = customerId ?? name;
            Navigator.pushNamed(
              context,
              AppRoutes.customersdetails,
              arguments: CustomersDetailsArgs(customerId: id),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + account number
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (accountNumber != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '#$accountNumber',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0063a5),
                        ),
                      ),
                    ],
                  ],
                ),

                if (company.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    company,
                    style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 10),

                // Phone
                Row(
                  children: [
                    FaIcon(
                      FontAwesomeIcons.phone,
                      size: 11,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(width: 7),
                    Text(
                      phone,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),

                if (email != null && email.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.solidEnvelope,
                        size: 11,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          email,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 10),

                Row(
                  children: [
                    Text(
                      '${appText(context, 'Created by:')} ',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      createdByLine,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF0063a5),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper widget to keep code clean
  Widget _buildContactRow(Widget icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFF0063a5).withOpacity(0.05),
            borderRadius: BorderRadius.circular(5),
          ),
          child: icon,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF424242),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEstimatesTab() {
    final query = _ordersSearchController.text.trim().toLowerCase();
    final filteredOrders = query.isEmpty
        ? _orders
        : _orders.where((order) {
            final number = order.number?.toString() ?? '';
            final type = order.type ?? '';
            final customer = order.customerName ?? '';
            final company = order.company ?? '';
            final status = order.status ?? '';
            final haystack = '$number $type $customer $company $status'
                .toLowerCase();
            return haystack.contains(query);
          }).toList();
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 12),
          color: Colors.white,
          child: TextField(
            controller: _ordersSearchController,
            decoration: InputDecoration(
              hintText: appText(context, 'Search orders & invoices...'),
              hintStyle: TextStyle(color: Colors.grey[400]),
              prefixIcon: Center(
                widthFactor: 1.0,
                child: FaIcon(
                  FontAwesomeIcons.magnifyingGlass,
                  color: Colors.grey[600],
                  size: 18,
                ),
              ),
              suffixIcon: _ordersSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: FaIcon(
                        FontAwesomeIcons.xmark,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _ordersSearchController.clear();
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Color(0xFF0063a5), width: 1),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: (value) => setState(() {}),
          ),
        ),
        Expanded(child: _buildOrdersList(filteredOrders)),
      ],
    );
  }

  Widget _buildOrderCard({
    required String jobNumber,
    required String workOrderId,
    required String type,
    required String date,
    required String customer,
    required String company,
    required String status,
    required Color statusColor,
    required String amount,
    required String createdByLine,
  }) {
    Color typeColor;
    switch (type) {
      case 'Work Order':
        typeColor = const Color(0xFF1976D2);
        break;
      case 'Invoice':
        typeColor = const Color(0xFF388E3C);
        break;
      case 'Estimate':
        typeColor = const Color(0xFFF57C00);
        break;
      default:
        typeColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: typeColor, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.jobdetail,
              arguments: JobDetailArgs(workOrderId: workOrderId),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: type + job number + amount
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          appText(context, type),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: typeColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '#$jobNumber',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      amount,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A1A),
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Customer name
                Text(
                  customer,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),

                if (company.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    company,
                    style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                  ),
                ],

                const SizedBox(height: 10),

                // Bottom row: date + status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        FaIcon(
                          FontAwesomeIcons.calendar,
                          size: 11,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 5),
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Text(
                      '${appText(context, 'Created by:')} ',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      createdByLine,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF0063a5),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
