import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/shop_counter/customers_details_models.dart';
import 'package:prosis_pro/data/shop_counter/orders_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/routes/route_args.dart';

class CustomersDetailsScreen extends StatefulWidget {
  final CustomersDetailsArgs args;

  const CustomersDetailsScreen({super.key, required this.args});

  @override
  State<CustomersDetailsScreen> createState() => _CustomersDetailsScreenState();
}

class _CustomersDetailsScreenState extends State<CustomersDetailsScreen> {
  late final Future<CustomerDetailsItem?> _detailsFuture;
  late final Future<List<OrderItem>> _pastInvoicesFuture;

  @override
  void initState() {
    super.initState();
    _detailsFuture = AppServices.customersRepository.fetchCustomerDetails(
      widget.args.customerId,
    );
    _pastInvoicesFuture = AppServices.customersRepository
        .fetchCustomerDocuments(widget.args.customerId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0063a5),
        elevation: 0,
        title: Text(
          '${appText(context, 'Customer')} ${widget.args.customerId}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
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
      ),
      body: FutureBuilder<CustomerDetailsItem?>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  appText(context, 'Unable to load customer details.'),
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            );
          }
          final details = snapshot.data;
          if (details == null) {
            return Center(child: Text(appText(context, 'Customer not found.')));
          }
          final name = _buildCustomerName(details);
          final initials = _initialsFor(name);
          final phone = details.phone?.trim().isNotEmpty == true
              ? details.phone!
              : (details.cell ?? '');
          final email = details.email?.trim() ?? '';
          final address = _buildAddress(details);
          final account = details.acct?.trim() ?? '';
          final company = details.company ?? '';
          final createdBy = _createdByLabel(details);
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        appText(context, "Customer's Details"),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(color: Color(0xFFFFFFFF)),
                      child: Material(
                        color: Colors.transparent,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Avatar with Initials
                                  Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF1976D2),
                                          Color(0xFF0063a5),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF0063a5,
                                          ).withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      initials,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                name,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF212121),
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (account.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFE3F2FD,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFBBDEFB,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(
                                                  account,
                                                  style: const TextStyle(
                                                    color: Color(0xFF0063a5),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        Text(
                                          company,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                            height: 1.3,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              //Container(
                              //           padding: const EdgeInsets.all(5),
                              //           decoration: BoxDecoration(
                              //             color: const Color(
                              //               0xFF0063a5,
                              //             ).withOpacity(0.05), // Very subtle blue bg
                              //             borderRadius: BorderRadius.circular(5),
                              //           ),
                              //           child: Icon(icon, size: 12, color: const Color(0xFF0063a5)),
                              //         ),
                              Divider(color: Colors.grey[200]),
                              if (phone.isNotEmpty)
                                _buildContactRow(
                                  FaIcon(
                                    FontAwesomeIcons.phone,
                                    size: 12,
                                    color: const Color(0xFF0063a5),
                                  ),
                                  phone,
                                ),
                              if (email.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                _buildContactRow(
                                  FaIcon(
                                    FontAwesomeIcons.solidEnvelope,
                                    size: 12,
                                    color: const Color(0xFF0063a5),
                                  ),
                                  email,
                                ),
                              ],
                              if (address.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                _buildContactRow(
                                  FaIcon(
                                    FontAwesomeIcons.locationDot,
                                    size: 12,
                                    color: const Color(0xFF0063a5),
                                  ),
                                  address,
                                ),
                              ],

                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      appText(context, 'Created by:'),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        createdBy,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF0063a5),
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        appText(context, 'Estimates / Work Order / Invoices'),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 10,
                      ),
                      child: FutureBuilder<List<OrderItem>>(
                        future: _pastInvoicesFuture,
                        builder: (context, invoicesSnapshot) {
                          if (invoicesSnapshot.connectionState !=
                              ConnectionState.done) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (invoicesSnapshot.hasError) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                appText(
                                  context,
                                  'Unable to load past invoices.',
                                ),
                                style: TextStyle(color: Colors.red.shade700),
                              ),
                            );
                          }
                          final invoices = invoicesSnapshot.data ?? const [];
                          if (invoices.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                16,
                              ),
                              child: Center(
                                child: Column(
                                  children: [
                                    Image.asset(
                                      "assets/images/engine_not_found.png",
                                      height: 300,
                                    ),
                                    Text(
                                      appText(
                                        context,
                                        'No past invoices found',
                                      ),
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
                          return Column(
                            children: invoices.map((item) {
                              final type = (item.type ?? '').trim();
                              final status = (item.status ?? '').trim();
                              final numberText = item.number?.toString() ?? '';
                              final workOrderId = (item.id ?? item.number ?? 0)
                                  .toString();
                              final customer =
                                  (item.customerName ?? '').trim().isNotEmpty
                                  ? item.customerName!.trim()
                                  : _buildCustomerName(details);
                              return _buildOrderCard(
                                jobNumber: numberText,
                                workOrderId: workOrderId,
                                type: type.isEmpty ? 'Invoice' : type,
                                date: _formatInvoiceDate(item.createDate),
                                customer: customer,
                                company: (item.company ?? '').trim(),
                                status: status.isEmpty ? 'Pending' : status,
                                statusColor: _statusColorFor(status),
                                amount: _formatAmount(item.amount),
                                createdBy:
                                    (item.creatorName ?? '').trim().isEmpty
                                    ? '—'
                                    : item.creatorName!.trim(),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _createdByLabel(CustomerDetailsItem details) {
    final name = details.creatorName?.trim();
    if (name != null && name.isNotEmpty) return name;
    if (details.createdBy != null) return details.createdBy.toString();
    return '—';
  }

  String _buildCustomerName(CustomerDetailsItem details) {
    final first = details.firstName?.trim() ?? '';
    final last = details.lastName?.trim() ?? '';
    final full = [first, last].where((part) => part.isNotEmpty).join(' ');
    return full.isNotEmpty ? full : (details.company ?? 'Customer');
  }

  String _buildAddress(CustomerDetailsItem details) {
    final parts = [details.address1, details.city, details.state, details.zip]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.join(', ');
  }

  String _initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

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
    required String createdBy,
  }) {
    List<Color> typeGradient;

    switch (type) {
      case 'Work Order':
        typeGradient = [const Color(0xFF1976D2), const Color(0xFF1565C0)];
        break;
      case 'Invoice':
        typeGradient = [const Color(0xFF388E3C), const Color(0xFF2E7D32)];
        break;
      case 'Estimate':
        typeGradient = [const Color(0xFFF57C00), const Color(0xFFEF6C00)];
        break;
      default:
        typeGradient = [Colors.grey, Colors.grey[700]!];
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        child: InkWell(
          borderRadius: BorderRadius.circular(5),
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.jobdetail,
              arguments: JobDetailArgs(workOrderId: workOrderId),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1976D2), Color(0xFF0063a5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0063a5).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        type.isNotEmpty ? type[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                appText(context, type),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: typeGradient[0],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  '#$jobNumber',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF424242),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              FaIcon(
                                FontAwesomeIcons.calendar,
                                size: 12,
                                color: Colors.grey[500],
                              ),
                              const SizedBox(width: 5),
                              Text(
                                date,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Divider(color: Colors.grey[200]),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: FaIcon(
                        FontAwesomeIcons.user,
                        size: 18,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          if (company.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              company,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: statusColor.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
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
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: Row(
                    children: [
                      Text(
                        appText(context, 'Created by:'),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          createdBy,
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF0063a5),
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _statusColorFor(String status) {
    final value = status.trim().toLowerCase();
    if (value == 'paid' || value == 'completed') return const Color(0xFF4CAF50);
    if (value.contains('progress')) return const Color(0xFF1976D2);
    if (value == 'pending') return const Color(0xFFFF9800);
    if (value == 'cancelled' || value == 'canceled') {
      return const Color(0xFFE53935);
    }
    return const Color(0xFF757575);
  }

  String _formatInvoiceDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    return raw.split('T').first;
  }

  String _formatAmount(double? amount) {
    if (amount == null) return '0.00';
    return amount.toStringAsFixed(2);
  }
}
