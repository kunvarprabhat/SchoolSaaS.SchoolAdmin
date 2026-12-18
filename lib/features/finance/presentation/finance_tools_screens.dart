import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

// ---------------------------------------------------------------------------
// 1. Campus Wallet Screen (Top-Up & Canteen Purchase)
// ---------------------------------------------------------------------------
class CampusWalletScreen extends ConsumerStatefulWidget {
  final Color brandColor;

  const CampusWalletScreen({super.key, required this.brandColor});

  @override
  ConsumerState<CampusWalletScreen> createState() => _CampusWalletScreenState();
}

class _CampusWalletScreenState extends ConsumerState<CampusWalletScreen> {
  final _topupStudentCtrl = TextEditingController();
  final _topupAmtCtrl = TextEditingController();
  final _topupRefCtrl = TextEditingController();
  String _paymentMode = 'UPI';

  final _purchaseStudentCtrl = TextEditingController();
  final _purchaseAmtCtrl = TextEditingController();
  final _purchaseDescCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _topupStudentCtrl.dispose();
    _topupAmtCtrl.dispose();
    _topupRefCtrl.dispose();
    _purchaseStudentCtrl.dispose();
    _purchaseAmtCtrl.dispose();
    _purchaseDescCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitTopup() async {
    final studentId = int.tryParse(_topupStudentCtrl.text.trim()) ?? 0;
    final amount = double.tryParse(_topupAmtCtrl.text.trim()) ?? 0;
    if (studentId <= 0 || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Valid Student ID and positive Amount are required.')),
      );
      return;
    }

    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final api = ref.read(apiClientProvider);
      await api.dio.post<dynamic>(
        ApiEndpoints.campusWalletTopup,
        queryParameters: {
          'studentId': studentId,
          'amount': amount,
          if (_topupRefCtrl.text.trim().isNotEmpty) 'paymentRef': _topupRefCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      _topupAmtCtrl.clear();
      _topupRefCtrl.clear();
      messenger.showSnackBar(const SnackBar(content: Text('Wallet topped up successfully.')));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Top-up failed: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitPurchase() async {
    final studentId = int.tryParse(_purchaseStudentCtrl.text.trim()) ?? 0;
    final amount = double.tryParse(_purchaseAmtCtrl.text.trim()) ?? 0;
    if (studentId <= 0 || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Valid Student ID and positive Amount are required.')),
      );
      return;
    }

    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final api = ref.read(apiClientProvider);
      await api.dio.post<dynamic>(
        ApiEndpoints.campusWalletCanteen,
        queryParameters: {
          'studentId': studentId,
          'amount': amount,
          if (_purchaseDescCtrl.text.trim().isNotEmpty) 'itemDetails': _purchaseDescCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      _purchaseAmtCtrl.clear();
      _purchaseDescCtrl.clear();
      messenger.showSnackBar(const SnackBar(content: Text('Canteen purchase processed successfully.')));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Purchase failed: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Campus Wallet')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Wallet Top-Up', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _topupStudentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Student ID *', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _topupAmtCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount (₹) *', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _paymentMode,
                    decoration: const InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder()),
                    items: const ['Cash', 'UPI', 'Card', 'Online']
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _paymentMode = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _topupRefCtrl,
                    decoration: const InputDecoration(labelText: 'Reference Number', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _busy ? null : _submitTopup,
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF059669), minimumSize: const Size.fromHeight(46)),
                    icon: const Icon(Icons.add_card_rounded),
                    label: Text(_busy ? 'Processing...' : 'Top Up Wallet'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Canteen Purchase', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _purchaseStudentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Student ID *', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _purchaseAmtCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount (₹) *', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _purchaseDescCtrl,
                    decoration: const InputDecoration(labelText: 'Item Description', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _busy ? null : _submitPurchase,
                    style: FilledButton.styleFrom(backgroundColor: widget.brandColor, minimumSize: const Size.fromHeight(46)),
                    icon: const Icon(Icons.shopping_bag_rounded),
                    label: Text(_busy ? 'Processing...' : 'Process Purchase'),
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

// ---------------------------------------------------------------------------
// 2. Fee Recovery & Reminders Desk
// ---------------------------------------------------------------------------
class FeeRecoveryDeskScreen extends ConsumerStatefulWidget {
  final Color brandColor;

  const FeeRecoveryDeskScreen({super.key, required this.brandColor});

  @override
  ConsumerState<FeeRecoveryDeskScreen> createState() => _FeeRecoveryDeskScreenState();
}

class _FeeRecoveryDeskScreenState extends ConsumerState<FeeRecoveryDeskScreen> {
  final _planStudentCtrl = TextEditingController();
  final _installmentsCtrl = TextEditingController(text: '3');
  final _remarksCtrl = TextEditingController();

  final _remStudentCtrl = TextEditingController();
  final _remMsgCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _planStudentCtrl.dispose();
    _installmentsCtrl.dispose();
    _remarksCtrl.dispose();
    _remStudentCtrl.dispose();
    _remMsgCtrl.dispose();
    super.dispose();
  }

  Future<void> _post(String endpoint, Map<String, dynamic> body, String okMsg) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(apiClientProvider).dio.post<dynamic>(endpoint, data: body);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(okMsg)));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Action failed: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fee Recovery & Reminders')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Generate Installment Plan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _planStudentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Student ID *', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _installmentsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Installments *', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _remarksCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Remarks', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : () {
                            final sid = int.tryParse(_planStudentCtrl.text.trim()) ?? 0;
                            final inst = int.tryParse(_installmentsCtrl.text.trim()) ?? 0;
                            if (sid <= 0 || inst <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Valid Student ID & Installments required.')),
                              );
                              return;
                            }
                            _post(
                              ApiEndpoints.feeRecoveryPlan,
                              {'studentId': sid, 'installments': inst, 'remarks': _remarksCtrl.text.trim()},
                              'Installment payment plan generated.',
                            );
                          },
                    style: FilledButton.styleFrom(backgroundColor: widget.brandColor, minimumSize: const Size.fromHeight(46)),
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: const Text('Generate Payment Plan'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send Overdue Reminders', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _remStudentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Student ID (for single reminder)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _remMsgCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Custom Message', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.8,
                    children: [
                      FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _post(
                                  ApiEndpoints.feeRecoveryEmail,
                                  {
                                    'studentId': int.tryParse(_remStudentCtrl.text.trim()) ?? 0,
                                    'message': _remMsgCtrl.text.trim(),
                                  },
                                  'Email reminder sent.',
                                ),
                        icon: const Icon(Icons.email_rounded, size: 16),
                        label: const Text('Send Email'),
                      ),
                      FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _post(
                                  ApiEndpoints.feeRecoveryWhatsApp,
                                  {
                                    'studentId': int.tryParse(_remStudentCtrl.text.trim()) ?? 0,
                                    'message': _remMsgCtrl.text.trim(),
                                  },
                                  'WhatsApp reminder sent.',
                                ),
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF059669)),
                        icon: const Icon(Icons.chat_rounded, size: 16),
                        label: const Text('WhatsApp'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _post(
                                  ApiEndpoints.feeRecoveryBulkEmail,
                                  {'message': _remMsgCtrl.text.trim()},
                                  'Bulk Email reminders queued.',
                                ),
                        icon: const Icon(Icons.mark_email_read_rounded, size: 16),
                        label: const Text('Bulk Email'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _post(
                                  ApiEndpoints.feeRecoveryBulkWhatsApp,
                                  {'message': _remMsgCtrl.text.trim()},
                                  'Bulk WhatsApp reminders queued.',
                                ),
                        icon: const Icon(Icons.forum_rounded, size: 16),
                        label: const Text('Bulk WhatsApp'),
                      ),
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

// ---------------------------------------------------------------------------
// 3. Payroll Automation & Statutory Tax Desk
// ---------------------------------------------------------------------------
class PayrollAutomationScreen extends ConsumerStatefulWidget {
  final Color brandColor;

  const PayrollAutomationScreen({super.key, required this.brandColor});

  @override
  ConsumerState<PayrollAutomationScreen> createState() => _PayrollAutomationScreenState();
}

class _PayrollAutomationScreenState extends ConsumerState<PayrollAutomationScreen> {
  final _grossCtrl = TextEditingController(text: '50000');
  Map<String, dynamic>? _taxResult;
  List<Map<String, dynamic>> _slips = const [];
  bool _loadingSlips = true;
  bool _computing = false;

  @override
  void initState() {
    super.initState();
    _loadSlips();
  }

  @override
  void dispose() {
    _grossCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSlips() async {
    setState(() => _loadingSlips = true);
    try {
      final res = await ref.read(apiClientProvider).dio.get<dynamic>(ApiEndpoints.payrollSalarySlips);
      final body = res.data;
      final list = (body is Map ? (body['data'] ?? body['Data']) : body);
      if (list is List && mounted) {
        setState(() {
          _slips = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    } catch (_) {
      // Keep empty list
    } finally {
      if (mounted) setState(() => _loadingSlips = false);
    }
  }

  Future<void> _computeTax() async {
    final gross = double.tryParse(_grossCtrl.text.trim()) ?? 0;
    if (gross <= 0) return;
    setState(() => _computing = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final res = await ref.read(apiClientProvider).dio.get<dynamic>(
        ApiEndpoints.statutoryTaxCompute,
        queryParameters: {'basicSalary': gross * 0.5, 'grossSalary': gross},
      );
      final body = res.data;
      final data = body is Map ? (body['data'] ?? body['Data'] ?? body) : null;
      if (data is Map && mounted) {
        setState(() => _taxResult = Map<String, dynamic>.from(data));
      }
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('Compute failed: $e')));
    } finally {
      if (mounted) setState(() => _computing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payroll Automation'),
        actions: [
          IconButton(onPressed: _loadSlips, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Statutory PF & TDS Calculator', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _grossCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Gross Salary (₹)', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: _computing ? null : _computeTax,
                        style: FilledButton.styleFrom(backgroundColor: widget.brandColor, minimumSize: const Size(110, 52)),
                        child: Text(_computing ? '...' : 'Compute'),
                      ),
                    ],
                  ),
                  if (_taxResult != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'PF (Emp): ₹${_taxResult!['providentFundEmployee'] ?? 0}  •  '
                      'TDS: ₹${_taxResult!['taxDeductedAtSource'] ?? 0}  •  '
                      'Net Payable: ₹${_taxResult!['netPayableSalary'] ?? 0}',
                      style: TextStyle(fontWeight: FontWeight.w700, color: widget.brandColor),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Recent Salary Slips (${_slips.length})', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (_loadingSlips)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (_slips.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('No salary slips generated yet.'))))
          else
            ..._slips.take(20).map((s) {
              final emp = (s['employeeName'] ?? 'Employee #${s['employeeId'] ?? '-'}').toString();
              final gross = s['grossEarnings'] ?? 0;
              final net = s['netPayable'] ?? 0;
              final status = (s['status'] ?? 'Generated').toString();
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(emp, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Gross: ₹$gross • Net: ₹$net'),
                  trailing: Chip(label: Text(status, style: const TextStyle(fontSize: 11))),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Trial Balance & Ledger Statement Screen
// ---------------------------------------------------------------------------
class TrialBalanceLedgerScreen extends ConsumerStatefulWidget {
  final Color brandColor;

  const TrialBalanceLedgerScreen({super.key, required this.brandColor});

  @override
  ConsumerState<TrialBalanceLedgerScreen> createState() => _TrialBalanceLedgerScreenState();
}

class _TrialBalanceLedgerScreenState extends ConsumerState<TrialBalanceLedgerScreen> {
  DateTime _asOfDate = DateTime.now();
  bool _loading = true;
  List<Map<String, dynamic>> _rows = const [];

  @override
  void initState() {
    super.initState();
    _loadTrialBalance();
  }

  Future<void> _loadTrialBalance() async {
    setState(() => _loading = true);
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_asOfDate);
      final res = await ref.read(apiClientProvider).dio.get<dynamic>(
        ApiEndpoints.trialBalance,
        queryParameters: {'date': dateStr},
      );
      final body = res.data;
      final data = body is Map ? (body['data'] ?? body['Data'] ?? body) : body;
      List<Map<String, dynamic>> parsed = const [];
      if (data is List) {
        parsed = data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      } else if (data is Map && data['items'] is List) {
        parsed = (data['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
      if (mounted) setState(() => _rows = parsed);
    } catch (_) {
      if (mounted) setState(() => _rows = const []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('dd MMM yyyy').format(_asOfDate);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trial Balance & Ledger'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _asOfDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setState(() => _asOfDate = picked);
                _loadTrialBalance();
              }
            },
            icon: const Icon(Icons.calendar_today_rounded, size: 16),
            label: Text(dateLabel),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rows.isEmpty
              ? const Center(child: Text('No trial balance entries found for selected date.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _rows.length,
                  itemBuilder: (context, index) {
                    final row = _rows[index];
                    final name = (row['accountName'] ?? row['name'] ?? 'Account').toString();
                    final debit = row['debit'] ?? row['totalDebit'] ?? 0;
                    final credit = row['credit'] ?? row['totalCredit'] ?? 0;
                    final bal = row['balance'] ?? 0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('Dr: ₹$debit  •  Cr: ₹$credit'),
                        trailing: Text('₹$bal', style: TextStyle(fontWeight: FontWeight.w700, color: widget.brandColor)),
                      ),
                    );
                  },
                ),
    );
  }
}
