import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/shop_tools/engine_calculator_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class EngineCalculatorTab extends StatefulWidget {
  const EngineCalculatorTab({super.key});

  @override
  State<EngineCalculatorTab> createState() => EngineCalculatorTabState();
}

class EngineCalculatorTabState extends State<EngineCalculatorTab> {
  final _formKey = GlobalKey<FormState>();

  // Input Controllers
  final _boreController = TextEditingController();
  final _strokeController = TextEditingController();
  final _cylinderController = TextEditingController();
  final _chamberCCsController = TextEditingController();
  final _pistonDomeCCsController = TextEditingController();
  final _gasketThicknessController = TextEditingController();
  final _gasketBoreDiameterController = TextEditingController();
  final _deckHeightController = TextEditingController();
  final _pistonRingDepthController = TextEditingController();
  final _pistonTopODController = TextEditingController();

  double _compressionRatioSlider = 0.0;
  double _pistonSpeedSlider = 0.0;
  bool _isCalculating = false;
  bool _isPrinting = false;
  EngineCalculatorValues? _resultValues;

  @override
  void dispose() {
    _boreController.dispose();
    _strokeController.dispose();
    _cylinderController.dispose();
    _chamberCCsController.dispose();
    _pistonDomeCCsController.dispose();
    _gasketThicknessController.dispose();
    _gasketBoreDiameterController.dispose();
    _deckHeightController.dispose();
    _pistonRingDepthController.dispose();
    _pistonTopODController.dispose();
    super.dispose();
  }

  Future<void> _calculate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isCalculating = true;
    });
    try {
      final data = await AppServices.shopToolsRepository.calculateEngine(
        bore: _parseInput(_boreController),
        stroke: _parseInput(_strokeController),
        cylinders: _parseInput(_cylinderController),
        chamberCc: _parseInput(_chamberCCsController),
        pistonDomeCc: _parseInput(_pistonDomeCCsController),
        gasketBore: _parseInput(_gasketBoreDiameterController),
        gasketThickness: _parseInput(_gasketThicknessController),
        pistonTop: _parseInput(_pistonTopODController),
        ringDepth: _parseInput(_pistonRingDepthController),
        deckHeight: _parseInput(_deckHeightController),
        mill: _compressionRatioSlider,
        rpm: _pistonSpeedSlider * 12000,
      );
      if (!mounted) return;
      setState(() {
        _resultValues = data?.values;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${appText(context, 'Calculation failed')}: $e'),
          backgroundColor: const Color(0xFFD32F2F),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isCalculating = false;
      });
    }
  }

  Future<void> handlePrint() async {
    if (_isPrinting) return;
    setState(() {
      _isPrinting = true;
    });
    try {
      final payload = {
        'bore': _parseInput(_boreController),
        'stroke': _parseInput(_strokeController),
        'cylinders': _parseInput(_cylinderController),
        'chamberCc': _parseInput(_chamberCCsController),
        'pistonDomeCc': _parseInput(_pistonDomeCCsController),
        'gasketBore': _parseInput(_gasketBoreDiameterController),
        'gasketThickness': _parseInput(_gasketThicknessController),
        'pistonTop': _parseInput(_pistonTopODController),
        'ringDepth': _parseInput(_pistonRingDepthController),
        'deckHeight': _parseInput(_deckHeightController),
        'mill': _compressionRatioSlider,
        'rpm': _pistonSpeedSlider * 12000,
        'title': appText(context, 'Engine Calculator'),
      };
      final data = await AppServices.shopToolsRepository
          .fetchEngineCalculatorPrint(payload: payload);
      if (!mounted) return;
      final html = data?.printHtml;
      final printUrl = data?.printUrl;
      if ((html == null || html.trim().isEmpty) &&
          (printUrl == null || printUrl.trim().isEmpty)) {
        _showSnackBar(appText(context, 'Unable to generate print data.'));
        return;
      }
      final uri = html != null && html.trim().isNotEmpty
          ? _resolvePrintHtml(html.trim())
          : _resolvePrintUrl(printUrl!.trim());
      if (uri == null) {
        _showSnackBar(appText(context, 'Unable to open print data.'));
        return;
      }
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _showSnackBar(appText(context, 'Unable to open print data.'));
      }
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(appText(context, 'Unable to generate print data.'));
    } finally {
      if (mounted) {
        setState(() {
          _isPrinting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Data Inputs Section
              _buildInputSection(),
              const SizedBox(height: 12),
              // Notes Section
              // _buildNotesSection(),
              // const SizedBox(height: 12),
              // Piston Speed Section
              _buildPistonSpeedSection(),
              const SizedBox(height: 16),
              // Results Section
              _buildResultSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appText(context, 'Data Inputs'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),

            // Input Fields - Two per row
            _buildInputRow(
              appText(context, 'Bore (in.)'),
              _boreController,
              appText(context, 'Stroke (in.)'),
              _strokeController,
            ),
            const SizedBox(height: 12),
            _buildInputRow(
              appText(context, 'Cylinder (how many)'),
              _cylinderController,
              appText(context, 'Chamber CCs'),
              _chamberCCsController,
            ),
            const SizedBox(height: 12),
            _buildInputRow(
              appText(context, 'Piston Dome CCs'),
              _pistonDomeCCsController,
              appText(context, 'Gasket Thickness'),
              _gasketThicknessController,
            ),
            const SizedBox(height: 12),
            _buildInputRow(
              appText(context, 'Gasket Bore Diameter'),
              _gasketBoreDiameterController,
              appText(context, 'Deck Hgt. Clearance (in.)'),
              _deckHeightController,
            ),
            const SizedBox(height: 12),
            _buildInputRow(
              appText(context, 'Piston Ring Depth (in.)'),
              _pistonRingDepthController,
              appText(context, 'Piston Top OD @ Ringland'),
              _pistonTopODController,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow(
    String label1,
    TextEditingController controller1,
    String label2,
    TextEditingController controller2,
  ) {
    return Row(
      children: [
        Expanded(child: _buildInputField(label1, controller1)),
        const SizedBox(width: 10),
        Expanded(child: _buildInputField(label2, controller2)),
      ],
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),



        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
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
            hintText: appText(context, 'Enter $label'),
            hintStyle: TextStyle(color: Colors.grey[500], fontSize: 12),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            isDense: true,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return appText(context, 'Required');
            }
            if (double.tryParse(value) == null) {
              return appText(context, 'Invalid');
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildResultSection() {
    final values = _resultValues;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText(context, 'Result'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),

          // Compression Ratio Display
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0063a5).withOpacity(0.1),
                  Color(0xFF1976D2).withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: const Color(0xFF0063a5).withOpacity(0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  appText(context, 'Compression Ratio:'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                Text(
                  _formatValue(values?.compRatio),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0063a5),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Results Table
          _buildResultTable(values),
          const SizedBox(height: 20),

          // Calculate Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isCalculating ? null : _calculate,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: AppTheme.primaryButton,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: _isCalculating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      appText(context, 'Calculate'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.2, // ✅ key fix
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultTable(EngineCalculatorValues? values) {
    final cylinderCount = _parseInput(_cylinderController);
    final displacementCi = _resolveDisplacementValue(
      values?.disCi,
      cylinderValue: values?.cylCi,
      cylinders: cylinderCount,
    );
    final displacementCc = _resolveDisplacementValue(
      values?.disCc,
      cylinderValue: values?.cylCc,
      cylinders: cylinderCount,
    );
    final displacementLtr = _resolveDisplacementValue(
      values?.disLtr,
      cylinderValue: values?.cylLtr,
      cylinders: cylinderCount,
    );
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          _buildResultTableHeader(),
          _buildResultTableRow(
            appText(context, 'Cylinder'),
            _formatValue(values?.cylCi),
            _formatValue(values?.cylCc),
            _formatValue(values?.cylLtr),
          ),
          _buildResultTableRow(
            appText(context, 'Displacement'),
            _formatValue(displacementCi),
            _formatValue(displacementCc),
            _formatValue(displacementLtr),
          ),
          _buildResultTableRow(
            appText(context, 'Chamber'),
            _formatValue(values?.chCi),
            _formatValue(values?.chCc),
            _formatValue(values?.chLtr),
          ),
          _buildResultTableRow(
            appText(context, 'Bore/Stroke'),
            _formatValue(values?.bsRatio),
            '',
            '',
          ),
          _buildResultTableRow(
            appText(context, 'Displ. Ratio'),
            _formatValue(values?.dispRatio),
            '',
            '',
          ),
        ],
      ),
    );
  }

  Widget _buildResultTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(5),
          topRight: Radius.circular(5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              '',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              appText(context, 'Cu.In.'),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              appText(context, 'CCs'),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              appText(context, 'Liters'),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultTableRow(
    String label,
    String value1,
    String value2,
    String value3,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value1,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value2,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value3,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompressionRatioChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        Text(
          appText(context, 'Amount to Mill Head to Increase Compression Ratio'),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),

        // Slider
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 6,
            activeTrackColor: const Color(0xFFD32F2F),
            inactiveTrackColor: Colors.grey.shade300,
            thumbColor: const Color(0xFFD32F2F),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayColor: const Color(0xFFD32F2F).withOpacity(0.2),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            valueIndicatorColor: const Color(0xFFD32F2F),
            valueIndicatorTextStyle: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            showValueIndicator: ShowValueIndicator.always,
          ),
          child: Slider(
            value: _compressionRatioSlider,
            min: -0.001,
            max: 0.05,
            label: _compressionRatioSlider.toStringAsFixed(3),
            onChanged: (value) {
              setState(() {
                _compressionRatioSlider = value;
              });
            },
          ),
        ),

        // Value Display
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFD32F2F).withOpacity(0.1),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: const Color(0xFFD32F2F).withOpacity(0.3),
              ),
            ),
            child: Text(
              '${appText(context, 'Value')}: ${_compressionRatioSlider.toStringAsFixed(3)}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD32F2F),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Scale labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '-0.001',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
            Text(
              '0.015',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
            Text(
              '0.05',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(
            appText(context, 'Notes'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          children: [
            TextField(
              maxLines: 4,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: appText(context, 'Add your notes here...'),
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPistonSpeedSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText(context, 'Piston Speed'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),

          Center(
            child: Text(
              '${(_pistonSpeedSlider * 12000).toStringAsFixed(1)} ${appText(context, 'fpm')}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0063a5),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Slider
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 6,
              activeTrackColor: const Color(0xFFD32F2F),
              inactiveTrackColor: Colors.grey.shade300,
              thumbColor: const Color(0xFFD32F2F),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayColor: const Color(0xFFD32F2F).withOpacity(0.2),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              valueIndicatorColor: const Color(0xFFD32F2F),
              valueIndicatorTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              showValueIndicator: ShowValueIndicator.always,
            ),
            child: Slider(
              value: _pistonSpeedSlider,
              min: 0,
              max: 1,
              label: (_pistonSpeedSlider * 12000).toInt().toString(),
              onChanged: (value) {
                setState(() {
                  _pistonSpeedSlider = value;
                });
              },
            ),
          ),

          // RPM Display
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0063a5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: const Color(0xFF0063a5).withOpacity(0.3),
                ),
              ),
              child: Text(
                '${appText(context, 'RPM')}: ${(_pistonSpeedSlider * 12000).toInt()}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0063a5),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Scale labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
              Text(
                '3,000',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
              Text(
                '6,000',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
              Text(
                '9,000',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
              Text(
                '12,000',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
            ],
          ),

          Divider(),

          // Compression Ratio Chart
          _buildCompressionRatioChart(),
        ],
      ),
    );
  }

  double _parseInput(TextEditingController controller) {
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  double? _resolveDisplacementValue(
    num? displacementValue, {
    required num? cylinderValue,
    required double cylinders,
  }) {
    if (displacementValue != null && displacementValue.abs() > 0.000001) {
      return displacementValue.toDouble();
    }
    if (cylinderValue == null || cylinders <= 0) return displacementValue?.toDouble();
    return cylinderValue.toDouble() * cylinders;
  }

  String _formatValue(num? value) {
    if (value == null) return '-';
    return value.toStringAsFixed(2);
  }

  Uri? _resolvePrintHtml(String html) {
    final parsed = Uri.tryParse(html);
    if (parsed != null && parsed.hasScheme) {
      return parsed;
    }
    return Uri.dataFromString(
      html,
      mimeType: 'text/html',
      encoding: Encoding.getByName('utf-8'),
    );
  }

  Uri? _resolvePrintUrl(String raw) {
    final parsed = Uri.tryParse(raw);
    if (parsed == null) return null;
    if (parsed.hasScheme) return parsed;
    final base = AppConfig.apiBaseUri;
    if (base == null) return parsed;
    return base.resolve(raw);
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
