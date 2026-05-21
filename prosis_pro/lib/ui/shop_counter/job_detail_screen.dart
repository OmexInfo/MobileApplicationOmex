import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/shop_counter/estimate_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/routes/route_args.dart';
import 'package:url_launcher/url_launcher.dart';

class JobDetailScreen extends StatefulWidget {
  final JobDetailArgs args;

  const JobDetailScreen({super.key, required this.args});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  // --- Design System ---
  static const Color _primaryColor = Color(0xFF0063a5); // Vibrant Blue
  static const Color _backgroundColor = Color(
    0xFFF8F9FA,
  ); // Off-white for a clean look
  static const Color _textColor = Color(0xFF333333);
  static const Color _labelColor = Color(0xFF757575);

  late final Future<EstimateItem?> _estimateFuture;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    _estimateFuture = AppServices.customersRepository.fetchEstimate(
      widget.args.workOrderId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.2),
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${appText(context, 'Work Order')} #${widget.args.workOrderId}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            Row(
              children: [
                const FaIcon(
                  FontAwesomeIcons.clock,
                  color: Color(0xFFBBDEFB),
                  size: 14,
                ),
                const SizedBox(width: 4),
                FutureBuilder<EstimateItem?>(
                  future: _estimateFuture,
                  builder: (context, snapshot) {
                    String label =
                        '${appText(context, 'Status')}: ${appText(context, 'Loading')}';
                    if (snapshot.connectionState == ConnectionState.done) {
                      final status = snapshot.data?.status?.trim();
                      final localizedStatus = status?.isNotEmpty == true
                          ? appText(context, status!)
                          : '—';
                      label = status?.isNotEmpty == true
                          ? '${appText(context, 'Status')}: $localizedStatus'
                          : '${appText(context, 'Status')}: —';
                    }
                    return Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFFBBDEFB),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.print_outlined),
          //   tooltip: 'Print/Export',
          //   onPressed: _isPrinting ? null : _handlePrint,
          // ),
        ],
      ),
      body: FutureBuilder<EstimateItem?>(
        future: _estimateFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  appText(context, 'Unable to load work order.'),
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            );
          }
          final estimate = snapshot.data;
          if (estimate == null) {
            return Center(
              child: Text(appText(context, 'Work order not found.')),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionCard(
                  title: appText(context, 'Customer Information'),
                  icon: FaIcon(
                    FontAwesomeIcons.solidUser,
                    color: Colors.black,
                    size: 18,
                  ),
                  //                FaIcon(, color: Colors.black, size: 18),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        icon: FaIcon(
                          FontAwesomeIcons.solidCircleUser,
                          color: _primaryColor,
                          size: 18,
                        ),
                        //          child: Icon(icon, size: 18, color: _primaryColor),
                        label: appText(context, 'CUSTOMER ID'),
                        value: estimate.customerId?.toString() ?? '—',
                        isImportant: true,
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoRow(
                              icon: FaIcon(
                                FontAwesomeIcons.solidBuilding,
                                color: _primaryColor,
                                size: 18,
                              ),
                              label: appText(context, 'COMPANY'),
                              value: '—',
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildInfoRow(
                              icon: FaIcon(
                                FontAwesomeIcons.hashtag,
                                color: _primaryColor,
                                size: 18,
                              ),
                              label: appText(context, 'ACCOUNT #'),
                              value: '—',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      _buildInfoRow(
                        icon: FaIcon(
                          FontAwesomeIcons.phone,
                          color: _primaryColor,
                          size: 18,
                        ),
                        label: appText(context, 'PHONE CONTACT'),
                        value: '—',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: appText(context, 'Vehicle Information'),
                  icon: FaIcon(
                    FontAwesomeIcons.car,
                    color: Colors.black,
                    size: 18,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'MAKE'),
                              estimate.make ?? '—',
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'MODEL'),
                              estimate.model ?? '—',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 25, color: Color(0xFFEEEEEE)),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'VIN'),
                              estimate.vin ?? '—',
                              isImportant: true,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'LITER'),
                              estimate.liter ?? '—',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 25, color: Color(0xFFEEEEEE)),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'CID'),
                              estimate.cid ?? '—',
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'ENGINE CODE'),
                              estimate.engineCode ?? '—',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 25, color: Color(0xFFEEEEEE)),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'CYL'),
                              estimate.cyl ?? '—',
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'TYPE'),
                              estimate.type ?? '—',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: appText(context, 'Cost Summary'),
                  icon: FaIcon(
                    FontAwesomeIcons.dollarSign,
                    color: Colors.black,
                    size: 18,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'TOTAL'),
                              _formatMoney(estimate.amount),
                              isImportant: true,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'ESTIMATED TAX'),
                              _formatMoney(
                                _sumTaxes(estimate.tax1, estimate.tax2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 25, color: Color(0xFFEEEEEE)),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'OTHER'),
                              _formatMoney(estimate.other),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'GRAND TOTAL'),
                              _formatMoney(_grandTotal(estimate)),
                              isImportant: true,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 25, color: Color(0xFFEEEEEE)),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'DUE DATE'),
                              _formatDate(estimate.dueDate),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildDetailColumn(
                              appText(context, 'CREATED'),
                              _formatDate(estimate.createDate),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: appText(context, 'Additional Notes'),
                  icon: FaIcon(
                    FontAwesomeIcons.solidNoteSticky,
                    color: Colors.black,
                    size: 18,
                  ),
                  child: Text(
                    estimate.note?.trim().isNotEmpty == true
                        ? estimate.note!.trim()
                        : appText(context, 'No additional notes provided.'),
                    style: TextStyle(color: _labelColor, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: appText(context, 'Description'),
                  icon: FaIcon(
                    FontAwesomeIcons.solidFileLines,
                    color: Colors.black,
                    size: 18,
                  ),
                  child: Text(
                    estimate.description?.trim().isNotEmpty == true
                        ? estimate.description!.trim()
                        : appText(context, 'No description provided.'),
                    style: TextStyle(color: _labelColor, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatMoney(num? value) {
    if (value == null) return '0.00';
    return value.toStringAsFixed(2);
  }

  num _sumTaxes(int? tax1, int? tax2) {
    return (tax1 ?? 0) + (tax2 ?? 0);
  }

  num _grandTotal(EstimateItem estimate) {
    final base = estimate.amount ?? 0;
    final taxes = _sumTaxes(estimate.tax1, estimate.tax2);
    final other = estimate.other ?? 0;
    return base + taxes + other;
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    return raw.split('T').first;
  }

  Future<void> _handlePrint() async {
    setState(() {
      _isPrinting = true;
    });
    try {
      final estimate = await _estimateFuture;
      if (estimate == null) {
        _showSnackBar(appText(context, 'Unable to load work order details.'));
        return;
      }
      final customerId = estimate.customerId;
      final estimateId = estimate.id ?? int.tryParse(widget.args.workOrderId);
      if (customerId == null || estimateId == null) {
        _showSnackBar(appText(context, 'Missing print data.'));
        return;
      }
      final documentType = estimate.type?.trim().isNotEmpty == true
          ? estimate.type!.trim()
          : appText(context, 'Estimate');
      final uri = await AppServices.customersRepository
          .fetchShopCounterPrintUrl(
            customerId: customerId,
            estimateId: estimateId,
            documentType: documentType,
          );
      if (uri == null) {
        _showSnackBar(appText(context, 'Unable to generate print URL.'));
        return;
      }
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _showSnackBar(appText(context, 'Unable to open print URL.'));
      }
    } catch (_) {
      _showSnackBar(appText(context, 'Unable to generate print URL.'));
    } finally {
      if (mounted) {
        setState(() {
          _isPrinting = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildSectionCard({
    required String title,
    required Widget icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFDBEEF6),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(5),
                topRight: Radius.circular(5),
              ),
            ),
            child: Row(
              children: [
                icon,
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  // --- Customer Info Row (Re-styled) ---
  Widget _buildInfoRow({
    required Widget icon,
    required String label,
    required String value,
    bool isImportant = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(5),
          ),
          child: icon,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _labelColor,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  fontSize: isImportant ? 16 : 15,
                  fontWeight: isImportant ? FontWeight.w800 : FontWeight.w600,
                  color: _textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Vehicle Detail Column (Simplified) ---
  Widget _buildDetailColumn(
    String label,
    String value, {
    bool isImportant = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _labelColor,
            letterSpacing: 0.8,
          ),
        ),
        SizedBox(height: value != '' ? 4 : 0),
        value != ''
            ? Text(
                value,
                style: TextStyle(
                  fontSize: isImportant ? 14 : 14,
                  fontWeight: isImportant ? FontWeight.w900 : FontWeight.w900,
                  color: isImportant
                      ? Colors.red.shade700
                      : _textColor, // Highlight VIN
                ),
              )
            : Container(),
      ],
    );
  }
}
